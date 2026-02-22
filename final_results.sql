USE DATABASE FINAL_PROJECT;
-- ============================================
-- Validate Monthly Recurring Revenue metrics
-- Shows MRR per customer per month to analyze
-- revenue trends, growth, and churn impact
-- ============================================
SELECT * FROM analytics.fact_mrr_monthly;
-- ============================================
-- Validate churn fact table
-- Identifies churned customers and enables
-- churn analysis by plan, tenure, and segment
-- ============================================
SELECT * FROM analytics.fact_churn;
-- ============================================
-- Validate customer value metrics
-- Provides aggregated customer lifetime value
-- used for segmentation and revenue prioritization
-- ============================================
SELECT * FROM analytics.fact_customer_value;
-- ============================================
-- Validate support performance metrics
-- Tracks resolution time and satisfaction scores
-- to measure support quality impact on retention
-- ============================================
SELECT * FROM analytics.fact_support_performance;
-- ============================================
-- Feature ROI Analysis
-- Compares churn rates between high and low
-- feature adoption groups to measure retention lift
-- ============================================

SELECT * FROM analytics.vw_feature_roi;
-- Support Performance Impact on Revenue Retention
-- Analyzes how support quality (resolution speed)
-- influences churn behavior and revenue retention
-- ============================================
SELECT * FROM analytics.vw_support_revenue_impact;