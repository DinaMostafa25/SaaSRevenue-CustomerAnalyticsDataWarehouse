USE DATABASE FINAL_PROJECT;
USE SCHEMA STAGING;

-- start with dimentions first 

-- parent tables
-- industries table doesn't depend on any other table 
CREATE OR REPLACE TABLE stg_industries AS
SELECT *
FROM INSERT_DATA.industries;
SELECT COUNT(*) FROM stg_industries;

-- plans table doesn't depend on any other table 
CREATE OR REPLACE TABLE stg_plans AS
SELECT *
FROM INSERT_DATA.plans;
SELECT COUNT(*) FROM stg_plans;

-- support_agents table doesn't depend on any other table 
CREATE OR REPLACE TABLE stg_support_agents AS
SELECT *
FROM INSERT_DATA.support_agents;
SELECT COUNT(*) FROM stg_support_agents;

-- child tables
-- customers table depends on industries table 
CREATE OR REPLACE TABLE stg_customers AS
SELECT *
FROM INSERT_DATA.customers;
SELECT COUNT(*) FROM stg_customers;

-- subscriptions table depends on customers &plans
CREATE OR REPLACE TABLE stg_subscriptions AS
SELECT *
FROM INSERT_DATA.subscriptions;

SELECT COUNT(*) FROM stg_subscriptions;

-- payments table depends on customers &SUBSCRIPTIONS
CREATE OR REPLACE TABLE stg_payments AS
SELECT *
FROM INSERT_DATA.payments;
SELECT COUNT(*) FROM stg_payments;


-- usage_logs table depends on customers 
CREATE OR REPLACE TABLE stg_usage_logs AS
SELECT *
FROM INSERT_DATA.usage_logs;
SELECT COUNT(*) FROM stg_usage_logs;

-- support_tickts table depends on customers &support_agents
CREATE OR REPLACE TABLE stg_support_tickets AS
SELECT *
FROM INSERT_DATA.support_tickets;
SELECT COUNT(*) FROM stg_support_tickets;
-------------------------------------------------------
-- we need to get monthly usage aggregation to be at the same grain of churn_fact
-- Grain:
-- One row = one customer × one month
--
-- Columns:Average active users, Total API calls, Total logins,
--  Usage level classification (LOW / MEDIUM / HIGH)
CREATE OR REPLACE TABLE staging.stg_usage_monthly AS
SELECT
    customer_id,
    DATE_TRUNC('month', log_date) AS month_key,

    AVG(active_users) AS avg_active_users,
    SUM(api_calls) AS total_api_calls,
    SUM(login_count) AS total_logins,

    CASE
        WHEN AVG(active_users) = 0 THEN 'NO_USAGE'
        WHEN AVG(active_users) < 5 THEN 'LOW'
        WHEN AVG(active_users) < 20 THEN 'MEDIUM'
        ELSE 'HIGH'
    END AS usage_level

FROM staging.stg_usage_logs
GROUP BY
    customer_id,
    DATE_TRUNC('month', log_date);


-- ====================================================================== --
-- add months column to subscriptions table
ALTER TABLE stg_subscriptions
ADD COLUMN start_month DATE, end_month DATE;

UPDATE stg_subscriptions
SET
  start_month = DATE_TRUNC('MONTH', start_date),
  end_month   = DATE_TRUNC('MONTH', end_date);

-- add months column to payments table 
ALTER TABLE stg_payments
ADD COLUMN payment_month DATE;

UPDATE stg_payments
SET payment_month = DATE_TRUNC('MONTH', payment_date);

-- add months column to payments table 
ALTER TABLE stg_usage_logs
ADD COLUMN usage_month  DATE;

UPDATE stg_usage_logs
SET usage_month  = DATE_TRUNC('MONTH', log_date);

-- add months column to support_tickets table 
ALTER TABLE stg_support_tickets
ADD COLUMN ticket_month DATE;

UPDATE stg_support_tickets
SET ticket_month = DATE_TRUNC('MONTH', created_date);

-- add signup_month  column to customers table 
ALTER TABLE stg_customers
ADD COLUMN signup_month DATE;

UPDATE stg_customers
SET signup_month = DATE_TRUNC('MONTH', signup_date);
