# SaaS Revenue & Customer Analytics Data Warehouse

## Overview

This project implements an end-to-end analytics data warehouse for a SaaS business using a layered architecture (Staging → Dimensions → Facts → Analytics).

The goal is to enable business insights around:

- Monthly Recurring Revenue (MRR)
- Revenue movements (New, Expansion, Contraction, Churn)
- Revenue concentration risk
- Customer lifetime and tenure analysis
- Usage behavior segmentation
- Support performance and revenue impact

The solution is built using SQL and follows data warehousing best practices.

---

## Architecture

The project follows a structured transformation flow:

1. **Staging Layer**
   - Raw cleaned tables
   - Minimal transformation
   - Standardized date columns (monthly keys)

2. **Dimension Layer**
   - `dim_customers`
   - `dim_support_agents`
   - `dim_region`
   - `dim_date`
   - `dim_plans`
   - Enriched descriptive attributes

3. **Fact Layer**
   - `fact_mrr_monthly`
   - `fact_churn`
   - `fact_customer_value`
   - `fact_support_performance`

4. **Analytics Views**
   - `vw_feature_roi_simple`
   - `vw_support_revenue_impact_simple`

---

## Data Model

### Dimensions

#### dim_customers
Grain: One row per customer

Includes:
- Company details
- Industry and risk classification
- Region
- Signup date
- Tenure in months
- Tenure bucket (EARLY / MID / LONG)

---

#### dim_support_agents
Grain: One row per support agent

Includes:
- Agent name
- Team
- Hire date
- Skill level

---

#### dim_region
Grain: Unique region-country combinations

---

#### dim_date
Grain: One row per day

Includes:
- Date key
- Year
- Month
- Month name

---

### Facts

#### fact_mrr_monthly
Grain: Customer × Plan × Month

Provides:
- Monthly MRR
- Previous month MRR
- MRR change amount
- Revenue movement type:
  - NEW
  - EXPANSION
  - CONTRACTION
  - CHURNED
  - NO_CHANGE
- Revenue concentration risk:
  - TOP 1%
  - TOP 5%
  - TOP 10%
  - OTHER

Business value:
- Revenue trend analysis
- Growth tracking
- Revenue dependency risk

---

#### fact_churn
Grain: Customer × Month

Tracks:
- Active status
- Churn indicators
- Churn classification

---

#### fact_customer_value
Grain: Customer

Includes:
- Lifetime revenue
- Payment behavior
- Tenure-based segmentation

---

#### fact_support_performance
Grain: Agent × Month

Includes:
- Ticket volume
- Resolution performance
- Revenue impact linkage

---

## Key Business Logic

### Monthly Standardization
All transactional tables include derived month columns using:
- `DATE_TRUNC('MONTH', date_column)`

This ensures consistent monthly aggregation across all facts.

---

### Revenue Movement Logic

MRR comparison uses:

- `LAG()` to retrieve previous month MRR
- Delta calculation:
  
  mrr_change = current_mrr - previous_mrr

Movement classification:

- NEW → No previous MRR
- EXPANSION → Current > Previous
- CONTRACTION → Current < Previous
- CHURNED → Previous > 0 and Current = 0
- NO_CHANGE → No difference

---

### Revenue Concentration Risk

Customers are ranked monthly using:

- `NTILE(100)` over monthly revenue contribution

Risk categories:
- TOP 1%
- TOP 5%
- TOP 10%
- OTHER

This helps identify over-dependence on high-value customers.

---

## Validation Strategy

Basic validation is performed by:

- Comparing staging and dimension counts
- Verifying grain consistency
- Ensuring no duplication after aggregation
- Checking null handling using `COALESCE`

---

## Business Questions Answered

- What is the monthly recurring revenue trend?
- How many customers are expanding vs contracting?
- What percentage of revenue comes from top customers?
- How does customer tenure impact churn?
- Does support performance influence revenue retention?
- Which industries have higher churn risk?

---

## Technologies Used

- SQL (Snowflake-compatible syntax)
- Window functions (LAG, NTILE)
- CTE-based transformation logic
- Dimensional modeling (Star schema approach)

---

## Future Enhancements

- Add cohort analysis
- Implement automated data quality checks
- Build BI dashboards (Power BI / Tableau)

---

## Author

Data Warehouse & Analytics Project  
Built for SaaS revenue intelligence and business performance tracking.
