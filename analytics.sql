USE DATABASE FINAL_PROJECT;
USE SCHEMA ANALYTICS;
-- create dimentions 
CREATE OR REPLACE TABLE analytics.dim_industries AS
SELECT
    industry_id,
    industry_name,
    risk_category
FROM staging.stg_industries;
------------------------------------------------------
CREATE OR REPLACE TABLE analytics.dim_plans AS
SELECT
    plan_id,
    plan_name,
    tier,
    monthly_price,
    annual_price,
    max_users,
    storage_gb
FROM staging.stg_plans;
-------------------------------------------------------

CREATE OR REPLACE TABLE analytics.dim_customers AS
SELECT
    c.customer_id,
    c.company_name,
    c.company_size,
    c.country,
    c.region,
    c.signup_date,
    c.account_manager,
    c.lead_source,

    i.industry_id,
    i.industry_name,
    i.risk_category AS industry_risk,

    DATEDIFF(month, c.signup_date, CURRENT_DATE) AS tenure_months,
    CASE
        WHEN DATEDIFF(month, c.signup_date, CURRENT_DATE) <= 3 THEN 'EARLY'
        WHEN DATEDIFF(month, c.signup_date, CURRENT_DATE) <= 12 THEN 'MID'
        ELSE 'LONG'
    END AS tenure_bucket

FROM staging.stg_customers c
LEFT JOIN staging.stg_industries i
    ON c.industry_id = i.industry_id;
    
----------------------------------------------------------------------------
CREATE OR REPLACE TABLE analytics.dim_support_agents AS
SELECT
    agent_id,
    agent_name,
    team,
    hire_date,
    skill_level
FROM staging.stg_support_agents;


-------------------------------------------------------
CREATE OR REPLACE TABLE analytics.dim_region AS
SELECT DISTINCT
    region,
    country
FROM staging.stg_customers;
----------------------------------------------------------
CREATE OR REPLACE TABLE analytics.dim_date AS
SELECT
    d::DATE      AS date_key,
    YEAR(d)      AS year,
    MONTH(d)     AS month,
    MONTHNAME(d) AS month_name
FROM (
    SELECT DATEADD(day, seq4(), '2022-01-01') AS d
    FROM TABLE(GENERATOR(ROWCOUNT => 1000))
);


-- validate staging 
SELECT COUNT(*) as cnt_analytics FROM analytics.dim_customers; -- 167
SELECT COUNT(*) as cnt_staging FROM staging.stg_customers; -- 167

--------------------------------------------------------------------
-- create facts
-- fact_mrr_monthly : MRR, growth, expansion, contraction, churn, revenue, concentration
-- fact_churn : Churn rates, cohort churn, churn by plan / industry / tenure
-- fact_customer_value : RFM, high-value vs high-cost, at-risk scoring
-- fact_support_performance : Support KPIs & revenue impact


-- fact_mrr 

-- Track Monthly Recurring Revenue (MRR) and growth trends:
-- • Monthly Recurring Revenue (MRR) by plan, segment, and cohort
-- • MRR movement breakdown: New, Expansion, Contraction, Churned
-- • Revenue concentration risk (top 1%, 5%, 10% of customers)

-- MRR :  predictable revenue you expect every month from subscriptions
-- Business process : Subscription revenue per customer per month 
--including changes due to new subscriptions, upgrades, downgrades, and cancellations.
-- Grain : One row = one customer × one month × one subscription state
-- Dimensions linked : dim_customers, dim_plans, dim_date, dim_industries, dim_region

CREATE OR REPLACE TABLE analytics.fact_mrr_monthly AS

WITH monthly_mrr AS (
    -- Step 1: Monthly MRR per customer per plan 
    SELECT
        s.customer_id,
        s.plan_id,
      --  p.plan_name,
        DATE_TRUNC('month', s.start_date) AS month_key,
        SUM(s.mrr) AS mrr_amount
    FROM staging.stg_subscriptions s
    LEFT JOIN analytics.dim_plans p
        ON s.plan_id = p.plan_id
    WHERE s.status IN ('ACTIVE', 'UPGRADED', 'DOWNGRADED')
    GROUP BY
        s.customer_id,
        s.plan_id,
       -- p.plan_name,
        DATE_TRUNC('month', s.start_date)
),

customer_monthly_mrr AS (
    -- Step 2: Total MRR per customer per month (across plans)
    SELECT
        month_key,
        customer_id,
        SUM(mrr_amount) AS customer_mrr
    FROM monthly_mrr
    GROUP BY month_key, customer_id
),

ranked_customers AS (
    -- Step 3: Rank customers by MRR contribution per month
    SELECT
        cm.*,
        NTILE(100) OVER (
            PARTITION BY month_key
            ORDER BY customer_mrr DESC
        ) AS revenue_percentile
    FROM customer_monthly_mrr cm
),

mrr_with_concentration AS (
    -- Step 4: Assign revenue concentration risk bucket
    SELECT
        m.*,
        rc.revenue_percentile,
        CASE
            WHEN rc.revenue_percentile <= 1 THEN 'TOP 1%'
            WHEN rc.revenue_percentile <= 5 THEN 'TOP 5%'
            WHEN rc.revenue_percentile <= 10 THEN 'TOP 10%'
            ELSE 'OTHER'
        END AS revenue_concentration_risk
    FROM monthly_mrr m
    LEFT JOIN ranked_customers rc
        ON m.customer_id = rc.customer_id
       AND m.month_key   = rc.month_key
),

mrr_with_prev AS (
    -- Step 5: Previous month MRR
    SELECT
        *,
        LAG(mrr_amount) OVER (
            PARTITION BY customer_id
            ORDER BY month_key
        ) AS prev_mrr_amount
    FROM mrr_with_concentration
)

-- Step 6: Final fact
SELECT
    customer_id,
    plan_id,
   -- plan_name,
    month_key,

    mrr_amount,
    COALESCE(prev_mrr_amount, 0) AS prev_mrr_amount,
    mrr_amount - COALESCE(prev_mrr_amount, 0) AS mrr_change_amount,

    CASE
        WHEN prev_mrr_amount IS NULL AND mrr_amount > 0 THEN 'NEW'
        WHEN mrr_amount = 0 AND prev_mrr_amount > 0 THEN 'CHURNED'
        WHEN mrr_amount > prev_mrr_amount THEN 'EXPANSION'
        WHEN mrr_amount < prev_mrr_amount THEN 'CONTRACTION'
        ELSE 'NO_CHANGE'
    END AS mrr_movement_type,

    revenue_concentration_risk  

FROM mrr_with_prev;

SELECT * FROM fact_mrr_monthly; 
---------------------------------------------
-- fact_churn
-- Churn : The loss of recurring customers when they cancel or stop paying for the service.
-- business process : Tracking customer subscription lifecycle to measure when customers churn, how long they stay, and which customer segments are more likely to leave.
-- grain :
-- row = one customer × one churn event (or churn evaluation month)
-- Dimensions linked : dim_customers, dim_plans, dim_date, dim_industries, dim_region, taging.stg_usage_monthly
-- suppose A customer is churned when:Subscription status = 'CANCELLED' OR end_date IS NOT NULL
CREATE OR REPLACE TABLE analytics.fact_churn AS
SELECT
    s.customer_id,
    s.plan_id,

    -- Month being evaluated
    DATE_TRUNC('month', COALESCE(s.end_date, s.start_date)) AS month_key,

    -- Active customer indicator
    CASE
        WHEN s.status IN ('ACTIVE', 'UPGRADED', 'DOWNGRADED') THEN 1
        ELSE 0
    END AS is_active,

    -- Churn indicator
    CASE
        WHEN s.status = 'CANCELLED' THEN 1
        ELSE 0
    END AS is_churned,

    -- Segmentation attributes
    dc.tenure_bucket,
    dc.industry_id,
    um.usage_level

FROM staging.stg_subscriptions s
LEFT JOIN analytics.dim_customers dc
    ON s.customer_id = dc.customer_id
LEFT JOIN staging.stg_usage_monthly um
    ON s.customer_id = um.customer_id
   AND DATE_TRUNC('month', COALESCE(s.end_date, s.start_date)) = um.month_key;

SELECT * from fact_churn;


------------------------------------------------------------------------
-- fact_customer_value 
-- Identify top-performing customers and at-risk accounts
-- Grain : One row = one customer
-- metrics : RFM(Recency, Frequency, Monetary), High-value vs high-cost customers, At-risk customer scoring 
-- dimensions linked : dim_customers, dim_industries, dim_plans
CREATE OR REPLACE TABLE analytics.fact_customer_value AS
WITH payment_metrics AS (
    SELECT
        customer_id,
        MAX(payment_date) AS last_payment_date,
        COUNT(*) AS frequency_payments,
        SUM(amount) AS monetary_total_revenue
    FROM staging.stg_payments
    WHERE status = 'COMPLETED'
    GROUP BY customer_id
),
support_metrics AS (
    SELECT
        customer_id,
        COUNT(*) AS ticket_count,
        AVG(resolution_hours) AS avg_resolution_hours
    FROM staging.stg_support_tickets
    GROUP BY customer_id
),

rfm_scores AS (
    SELECT
        c.customer_id,

        -- Raw RFM
        DATEDIFF(day, pm.last_payment_date, CURRENT_DATE) AS recency_days,
        pm.frequency_payments,
        pm.monetary_total_revenue,

        -- Scores
        CASE
            WHEN DATEDIFF(day, pm.last_payment_date, CURRENT_DATE) <= 30 THEN 5
            WHEN DATEDIFF(day, pm.last_payment_date, CURRENT_DATE) <= 90 THEN 4
            WHEN DATEDIFF(day, pm.last_payment_date, CURRENT_DATE) <= 180 THEN 3
            WHEN DATEDIFF(day, pm.last_payment_date, CURRENT_DATE) <= 365 THEN 2
            ELSE 1
        END AS recency_score,

        CASE
            WHEN pm.frequency_payments >= 20 THEN 5
            WHEN pm.frequency_payments >= 10 THEN 4
            WHEN pm.frequency_payments >= 5 THEN 3
            WHEN pm.frequency_payments >= 2 THEN 2
            ELSE 1
        END AS frequency_score,

        CASE
            WHEN pm.monetary_total_revenue >= 50000 THEN 5
            WHEN pm.monetary_total_revenue >= 20000 THEN 4
            WHEN pm.monetary_total_revenue >= 10000 THEN 3
            WHEN pm.monetary_total_revenue >= 3000 THEN 2
            ELSE 1
        END AS monetary_score,

        sm.ticket_count,
        sm.avg_resolution_hours

    FROM analytics.dim_customers c
    LEFT JOIN payment_metrics pm
        ON c.customer_id = pm.customer_id
    LEFT JOIN support_metrics sm
        ON c.customer_id = sm.customer_id
)

SELECT
    customer_id,
    recency_days,
    frequency_payments,
    monetary_total_revenue,
    recency_score,
    frequency_score,
    monetary_score,

    -- RFM segment
    CASE
        WHEN recency_score >= 4 AND frequency_score >= 4 AND monetary_score >= 4
            THEN 'CHAMPIONS'
        WHEN frequency_score >= 4 AND monetary_score >= 3
            THEN 'LOYAL'
        WHEN recency_score <= 2 AND frequency_score <= 2
            THEN 'AT_RISK'
        ELSE 'NEEDS_ATTENTION'
    END AS rfm_segment,

    -- Value
    CASE
        WHEN monetary_score >= 4 THEN 'HIGH_VALUE'
        ELSE 'LOW_VALUE'
    END AS value_segment,

    -- Cost
    CASE
        WHEN ticket_count >= 20 OR avg_resolution_hours > 24 THEN 'HIGH'
        WHEN ticket_count >= 10 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS support_cost_score,

    -- Risk
    (6 - recency_score) + (6 - frequency_score) AS at_risk_score,

    CASE
        WHEN (6 - recency_score) + (6 - frequency_score) >= 6 THEN 'YES'
        ELSE 'NO'
    END AS at_risk_flag

FROM rfm_scores;

SELECT * FROM fact_customer_value;
-------------------------------------------------------------------------
-- fact_support_performance
-- How well the support team performs and how customers experience support
-- grain : One row = one customer × one plan × one month
-- business : measure speed, volume, quality of resolution 
            -- First response time and resolution time trends
            -- Ticket volume per customer and per plan
            -- Repeat-ticket rate analysis
CREATE OR REPLACE TABLE analytics.fact_support_performance AS
WITH monthly_tickets AS (
    SELECT
        t.customer_id,
        s.plan_id,

        DATE_TRUNC('month', t.created_date) AS month_key,

        COUNT(t.ticket_id) AS ticket_count,
        ROUND(AVG(t.resolution_hours), 2) AS avg_resolution_hours,
        ROUND(AVG(t.satisfaction_score), 2) AS avg_satisfaction_score

    FROM staging.stg_support_tickets t
    LEFT JOIN staging.stg_subscriptions s
        ON t.customer_id = s.customer_id
       AND t.created_date BETWEEN s.start_date 
                              AND COALESCE(s.end_date, CURRENT_DATE)

    GROUP BY
        t.customer_id,
        s.plan_id,
        DATE_TRUNC('month', t.created_date)
)

SELECT
    customer_id,
    plan_id,
    month_key,

    -- Ticket volume
    ticket_count,

    -- Resolution performance
    avg_resolution_hours,

    -- Customer satisfaction
    avg_satisfaction_score,

    -- Repeat-ticket indicator
    CASE
        WHEN ticket_count > 1 THEN 1
        ELSE 0
    END AS has_repeat_tickets

FROM monthly_tickets;


            
SELECT * FROM fact_support_performance;

-------------------------------------------------------------------
-- Business Impact & Decision Intelligence:

-- Revenue impact of churn reduction scenarios

CREATE OR REPLACE VIEW analytics.vw_churn_revenue_impact AS
SELECT
    DATE_TRUNC('month', s.end_date) AS churn_month,

    SUM(s.mrr) AS total_churned_mrr,

    ROUND(SUM(s.mrr) * 0.05, 2) AS revenue_saved_5_percent,
    ROUND(SUM(s.mrr) * 0.10, 2) AS revenue_saved_10_percent,
    ROUND(SUM(s.mrr) * 0.20, 2) AS revenue_saved_20_percent

FROM staging.stg_subscriptions s
WHERE s.status = 'CANCELLED'
GROUP BY DATE_TRUNC('month', s.end_date);


SELECT * FROM vw_churn_revenue_impact;
---------------------------------------------------------------

-- Feature ROI analysis (adoption vs retention lift)
--Customers with higher usage are considered adopters
-- SO  their churn rate is compared  to low-usage customers.
CREATE OR REPLACE VIEW analytics.vw_feature_roi AS
WITH customer_month_usage AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', log_date) AS month_key,
        AVG(login_count) AS avg_logins
    FROM staging.stg_usage_logs
    GROUP BY customer_id, DATE_TRUNC('month', log_date)
)

SELECT
    CASE
        WHEN u.avg_logins >= 10 THEN 'HIGH_ADOPTION'
        ELSE 'LOW_ADOPTION'
    END AS adoption_level,

    COUNT(DISTINCT fc.customer_id) AS total_customers,
    SUM(fc.is_churned) AS churned_customers,

    ROUND(
        SUM(fc.is_churned) * 1.0 / COUNT(DISTINCT fc.customer_id),
        2
    ) AS churn_rate

FROM analytics.fact_churn fc
JOIN customer_month_usage u
  ON fc.customer_id = u.customer_id
 AND fc.month_key = u.month_key

GROUP BY
    CASE
        WHEN u.avg_logins >= 10 THEN 'HIGH_ADOPTION'
        ELSE 'LOW_ADOPTION'
    END;
    
SELECT * FROM vw_feature_roi;

-- Support performance impact on revenue retention
-- Do customers who receive better support keep more revenue than customers who receive poor support
CREATE OR REPLACE VIEW analytics.vw_support_revenue_impact AS
WITH customer_support AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', created_date) AS month_key,
        AVG(resolution_hours) AS avg_resolution_hours
    FROM staging.stg_support_tickets
    GROUP BY customer_id, DATE_TRUNC('month', created_date)
)

SELECT
    CASE
        WHEN cs.avg_resolution_hours < 8 THEN 'GOOD_SUPPORT'
        ELSE 'POOR_SUPPORT'
    END AS support_quality,

    COUNT(DISTINCT fc.customer_id) AS total_customers,
    SUM(fc.is_churned) AS churned_customers,

    ROUND(
        1 - (SUM(fc.is_churned) * 1.0 / COUNT(DISTINCT fc.customer_id)),
        2
    ) AS revenue_retention_rate

FROM analytics.fact_churn fc
JOIN customer_support cs
  ON fc.customer_id = cs.customer_id
 AND fc.month_key = cs.month_key

GROUP BY
    CASE
        WHEN cs.avg_resolution_hours < 8 THEN 'GOOD_SUPPORT'
        ELSE 'POOR_SUPPORT'
    END;

SELECT * FROM vw_support_revenue_impact;


