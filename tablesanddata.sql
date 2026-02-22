USE DATABASE FINAL_PROJECT;

-- ============================================================================
-- PART 1: SCHEMA CREATION
-- ============================================================================

-- Create a new schema (recommended)

USE SCHEMA INSERT_DATA;

-- Industry categories for B2B customers
CREATE TABLE industries (
    industry_id     INTEGER PRIMARY KEY,
    industry_name   VARCHAR(50) NOT NULL,
    risk_category   VARCHAR(20)  -- HIGH, MEDIUM, LOW churn risk
);

-- Subscription Plans
CREATE TABLE plans (
    plan_id         INTEGER PRIMARY KEY,
    plan_name       VARCHAR(50) NOT NULL,
    monthly_price   DECIMAL(10,2) NOT NULL,
    annual_price    DECIMAL(10,2),
    max_users       INTEGER,
    storage_gb      INTEGER,
    tier            VARCHAR(20)  -- STARTER, PROFESSIONAL, ENTERPRISE
);

-- Support Agents
CREATE TABLE support_agents (
    agent_id        INTEGER PRIMARY KEY,
    agent_name      VARCHAR(100) NOT NULL,
    team            VARCHAR(50),
    hire_date       DATE,
    skill_level     VARCHAR(20)  -- JUNIOR, MID, SENIOR
);

-- Customer Accounts
CREATE TABLE customers (
    customer_id     INTEGER PRIMARY KEY,
    company_name    VARCHAR(100) NOT NULL,
    industry_id     INTEGER REFERENCES industries(industry_id),
    company_size    VARCHAR(20),  -- SMALL, MEDIUM, LARGE, ENTERPRISE
    country         VARCHAR(50),
    region          VARCHAR(30),
    signup_date     DATE NOT NULL,
    account_manager VARCHAR(100),
    lead_source     VARCHAR(50)
);

-- Subscription History (tracks plan changes, upgrades, downgrades, cancellations)
CREATE TABLE subscriptions (
    subscription_id INTEGER PRIMARY KEY,
    customer_id     INTEGER REFERENCES customers(customer_id),
    plan_id         INTEGER REFERENCES plans(plan_id),
    start_date      DATE NOT NULL,
    end_date        DATE,
    mrr             DECIMAL(10,2) NOT NULL,  -- Monthly Recurring Revenue
    status          VARCHAR(20),  -- ACTIVE, CANCELLED, UPGRADED, DOWNGRADED
    users_count     INTEGER,
    billing_cycle   VARCHAR(20)   -- MONTHLY, ANNUAL
);

-- Monthly Payments
CREATE TABLE payments (
    payment_id      INTEGER PRIMARY KEY,
    customer_id     INTEGER REFERENCES customers(customer_id),
    subscription_id INTEGER REFERENCES subscriptions(subscription_id),
    payment_date    DATE NOT NULL,
    amount          DECIMAL(10,2) NOT NULL,
    payment_method  VARCHAR(30),
    status          VARCHAR(20)   -- COMPLETED, FAILED, REFUNDED
);

-- Daily Usage Logs (aggregated)
CREATE TABLE usage_logs (
    log_id          INTEGER PRIMARY KEY,
    customer_id     INTEGER REFERENCES customers(customer_id),
    log_date        DATE NOT NULL,
    active_users    INTEGER,
    api_calls       INTEGER,
    reports_generated INTEGER,
    storage_used_gb DECIMAL(10,2),
    login_count     INTEGER
);

-- Support Tickets
CREATE TABLE support_tickets (
    ticket_id       INTEGER PRIMARY KEY,
    customer_id     INTEGER REFERENCES customers(customer_id),
    agent_id        INTEGER REFERENCES support_agents(agent_id),
    created_date    DATE NOT NULL,
    resolved_date   DATE,
    priority        VARCHAR(20),  -- LOW, MEDIUM, HIGH, CRITICAL
    category        VARCHAR(50),
    satisfaction_score INTEGER,   -- 1-5 rating
    resolution_hours DECIMAL(10,2)
);


-- ============================================================================
-- PART 2: SAMPLE DATA INSERTION
-- ============================================================================

-- INDUSTRIES (8 rows)
INSERT INTO industries VALUES (1, 'Technology', 'LOW');
INSERT INTO industries VALUES (2, 'Healthcare', 'LOW');
INSERT INTO industries VALUES (3, 'Finance', 'LOW');
INSERT INTO industries VALUES (4, 'Retail', 'MEDIUM');
INSERT INTO industries VALUES (5, 'Manufacturing', 'MEDIUM');
INSERT INTO industries VALUES (6, 'Education', 'MEDIUM');
INSERT INTO industries VALUES (7, 'Hospitality', 'HIGH');
INSERT INTO industries VALUES (8, 'Media', 'HIGH');

-- PLANS (5 rows)
INSERT INTO plans VALUES (1, 'Starter', 49.00, 490.00, 5, 10, 'STARTER');
INSERT INTO plans VALUES (2, 'Professional', 149.00, 1490.00, 20, 50, 'PROFESSIONAL');
INSERT INTO plans VALUES (3, 'Business', 299.00, 2990.00, 50, 200, 'PROFESSIONAL');
INSERT INTO plans VALUES (4, 'Enterprise', 599.00, 5990.00, 200, 1000, 'ENTERPRISE');
INSERT INTO plans VALUES (5, 'Enterprise Plus', 999.00, 9990.00, 500, 5000, 'ENTERPRISE');

-- SUPPORT AGENTS (10 rows)
INSERT INTO support_agents VALUES (1, 'Alice Chen', 'Tier 1', '2022-03-15', 'SENIOR');
INSERT INTO support_agents VALUES (2, 'Bob Martinez', 'Tier 1', '2022-08-20', 'MID');
INSERT INTO support_agents VALUES (3, 'Carol Williams', 'Tier 1', '2023-01-10', 'JUNIOR');
INSERT INTO support_agents VALUES (4, 'David Kim', 'Tier 2', '2021-06-01', 'SENIOR');
INSERT INTO support_agents VALUES (5, 'Eva Thompson', 'Tier 2', '2022-11-15', 'MID');
INSERT INTO support_agents VALUES (6, 'Frank Brown', 'Tier 2', '2023-04-22', 'JUNIOR');
INSERT INTO support_agents VALUES (7, 'Grace Lee', 'Tier 3', '2020-09-01', 'SENIOR');
INSERT INTO support_agents VALUES (8, 'Henry Davis', 'Tier 3', '2021-12-10', 'SENIOR');
INSERT INTO support_agents VALUES (9, 'Iris Wilson', 'Tier 1', '2023-07-05', 'JUNIOR');
INSERT INTO support_agents VALUES (10, 'Jack Taylor', 'Tier 2', '2023-02-28', 'MID');

-- CUSTOMERS (150 rows) - Diverse set across industries, sizes, and regions
INSERT INTO customers VALUES (1, 'TechFlow Solutions', 1, 'MEDIUM', 'USA', 'North America', '2022-01-15', 'Sarah Miller', 'Organic Search');
INSERT INTO customers VALUES (2, 'HealthFirst Medical', 2, 'LARGE', 'USA', 'North America', '2022-02-20', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (3, 'Capital Finance Group', 3, 'ENTERPRISE', 'USA', 'North America', '2022-01-08', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (4, 'RetailMax Inc', 4, 'LARGE', 'USA', 'North America', '2022-03-12', 'John Davis', 'Trade Show');
INSERT INTO customers VALUES (5, 'AutoParts Manufacturing', 5, 'MEDIUM', 'USA', 'North America', '2022-04-05', 'Sarah Miller', 'Paid Ads');
INSERT INTO customers VALUES (6, 'EduLearn Academy', 6, 'SMALL', 'USA', 'North America', '2022-05-18', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (7, 'Grand Hotels Chain', 7, 'LARGE', 'USA', 'North America', '2022-03-25', 'John Davis', 'Referral');
INSERT INTO customers VALUES (8, 'MediaStream Digital', 8, 'MEDIUM', 'USA', 'North America', '2022-06-10', 'Emily Brown', 'Content Marketing');
INSERT INTO customers VALUES (9, 'Innovate Software', 1, 'SMALL', 'USA', 'North America', '2022-10-15', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (10, 'MedTech Innovations', 2, 'SMALL', 'USA', 'North America', '2022-11-20', 'Sarah Miller', 'Content Marketing');
INSERT INTO customers VALUES (11, 'Secure Banking Corp', 3, 'MEDIUM', 'USA', 'North America', '2022-12-05', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (12, 'Fashion Forward Retail', 4, 'MEDIUM', 'USA', 'North America', '2023-01-10', 'Emily Brown', 'Paid Ads');
INSERT INTO customers VALUES (13, 'Industrial Systems Inc', 5, 'LARGE', 'USA', 'North America', '2023-01-25', 'John Davis', 'Trade Show');
INSERT INTO customers VALUES (14, 'Online University', 6, 'LARGE', 'USA', 'North America', '2023-02-08', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (15, 'Resort Management Co', 7, 'MEDIUM', 'USA', 'North America', '2023-02-22', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (16, 'StreamMedia Inc', 8, 'LARGE', 'USA', 'North America', '2023-03-05', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (17, 'DataDriven Analytics', 1, 'SMALL', 'USA', 'North America', '2023-03-18', 'Emily Brown', 'Content Marketing');
------------------------------------------------------------------------------------------------------------------------



INSERT INTO customers VALUES (18, 'Community Health Center', 2, 'SMALL', 'USA', 'North America', '2023-04-02', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (19, 'Investment Partners LLC', 3, 'MEDIUM', 'USA', 'North America', '2023-04-15', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (20, 'HomeGoods Marketplace', 4, 'SMALL', 'USA', 'North America', '2023-05-01', 'Emily Brown', 'Paid Ads');
INSERT INTO customers VALUES (21, 'Precision Manufacturing', 5, 'MEDIUM', 'USA', 'North America', '2023-05-12', 'Sarah Miller', 'Trade Show');
INSERT INTO customers VALUES (22, 'LearnTech Platform', 6, 'SMALL', 'USA', 'North America', '2023-05-28', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (23, 'Boutique Hotels Inc', 7, 'SMALL', 'USA', 'North America', '2023-06-10', 'Emily Brown', 'Content Marketing');
INSERT INTO customers VALUES (24, 'Video Productions Co', 8, 'MEDIUM', 'USA', 'North America', '2023-06-22', 'John Davis', 'Referral');
INSERT INTO customers VALUES (25, 'CloudFirst Technologies', 1, 'MEDIUM', 'USA', 'North America', '2023-07-05', 'Sarah Miller', 'Enterprise Sales');
INSERT INTO customers VALUES (26, 'QuickStart Software', 1, 'SMALL', 'USA', 'North America', '2023-07-20', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (27, 'Regional Medical Group', 2, 'MEDIUM', 'USA', 'North America', '2023-08-05', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (28, 'Metro Finance LLC', 3, 'SMALL', 'USA', 'North America', '2023-08-18', 'John Davis', 'Paid Ads');
INSERT INTO customers VALUES (29, 'Discount Retail Chain', 4, 'LARGE', 'USA', 'North America', '2023-09-02', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (30, 'Assembly Line Corp', 5, 'MEDIUM', 'USA', 'North America', '2023-09-15', 'Sarah Miller', 'Trade Show');
INSERT INTO customers VALUES (31, 'Virtual Learning Inc', 6, 'MEDIUM', 'USA', 'North America', '2023-10-01', 'Emily Brown', 'Content Marketing');
INSERT INTO customers VALUES (32, 'Beach Resort Properties', 7, 'SMALL', 'USA', 'North America', '2023-10-15', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (33, 'Podcast Network', 8, 'SMALL', 'USA', 'North America', '2023-11-01', 'John Davis', 'Referral');
INSERT INTO customers VALUES (34, 'AI Innovations Lab', 1, 'SMALL', 'USA', 'North America', '2023-11-15', 'Sarah Miller', 'Enterprise Sales');
INSERT INTO customers VALUES (35, 'Wellness Clinics Group', 2, 'SMALL', 'USA', 'North America', '2023-12-01', 'Sarah Miller', 'Organic Search');
INSERT INTO customers VALUES (36, 'Credit Union Network', 3, 'MEDIUM', 'USA', 'North America', '2023-12-12', 'John Davis', 'Referral');
INSERT INTO customers VALUES (37, 'Organic Foods Market', 4, 'SMALL', 'USA', 'North America', '2024-01-05', 'Emily Brown', 'Paid Ads');
INSERT INTO customers VALUES (38, 'Steel Works Industries', 5, 'LARGE', 'USA', 'North America', '2024-01-18', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (39, 'Coding Bootcamp', 6, 'SMALL', 'USA', 'North America', '2024-02-01', 'Emily Brown', 'Content Marketing');
INSERT INTO customers VALUES (40, 'Mountain Lodge Chain', 7, 'MEDIUM', 'USA', 'North America', '2024-02-15', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (41, 'Gaming Studio', 8, 'MEDIUM', 'USA', 'North America', '2024-03-01', 'John Davis', 'Trade Show');
INSERT INTO customers VALUES (42, 'Blockchain Ventures', 1, 'SMALL', 'USA', 'North America', '2024-03-15', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (43, 'NextGen Healthcare', 2, 'MEDIUM', 'USA', 'North America', '2022-07-14', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (44, 'Apex Financial Services', 3, 'LARGE', 'USA', 'North America', '2022-08-22', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (45, 'Urban Retail Group', 4, 'MEDIUM', 'USA', 'North America', '2022-09-10', 'Emily Brown', 'Trade Show');
INSERT INTO customers VALUES (46, 'Midwest Manufacturing', 5, 'LARGE', 'USA', 'North America', '2022-10-05', 'John Davis', 'Referral');
--------------------------------------------------------------------------------------------------------------------------------------


INSERT INTO customers VALUES (47, 'State College System', 6, 'ENTERPRISE', 'USA', 'North America', '2022-11-18', 'Sarah Miller', 'Enterprise Sales');
INSERT INTO customers VALUES (48, 'Luxury Resorts International', 7, 'ENTERPRISE', 'USA', 'North America', '2022-12-20', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (49, 'Broadcasting Network USA', 8, 'LARGE', 'USA', 'North America', '2023-01-15', 'John Davis', 'Referral');
INSERT INTO customers VALUES (50, 'Quantum Computing Inc', 1, 'MEDIUM', 'USA', 'North America', '2023-02-28', 'Sarah Miller', 'Content Marketing');
INSERT INTO customers VALUES (51, 'Telemedicine Solutions', 2, 'MEDIUM', 'USA', 'North America', '2023-03-22', 'Sarah Miller', 'Organic Search');
INSERT INTO customers VALUES (52, 'Wealth Management Partners', 3, 'MEDIUM', 'USA', 'North America', '2023-04-30', 'John Davis', 'Referral');
INSERT INTO customers VALUES (53, 'E-Commerce Giants', 4, 'LARGE', 'USA', 'North America', '2023-05-20', 'Emily Brown', 'Enterprise Sales');
INSERT INTO customers VALUES (54, 'Green Energy Manufacturing', 5, 'MEDIUM', 'USA', 'North America', '2023-06-15', 'Sarah Miller', 'Trade Show');
INSERT INTO customers VALUES (55, 'Digital Academy Pro', 6, 'SMALL', 'USA', 'North America', '2023-07-28', 'Emily Brown', 'Paid Ads');
INSERT INTO customers VALUES (56, 'Casino Resort Group', 7, 'LARGE', 'USA', 'North America', '2023-08-12', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (57, 'Entertainment Studios', 8, 'MEDIUM', 'USA', 'North America', '2023-09-25', 'Emily Brown', 'Referral');
INSERT INTO customers VALUES (58, 'Cybersecurity Experts', 1, 'SMALL', 'USA', 'North America', '2023-10-30', 'Sarah Miller', 'Organic Search');
INSERT INTO customers VALUES (59, 'Rural Health Network', 2, 'SMALL', 'USA', 'North America', '2023-11-22', 'Sarah Miller', 'Content Marketing');
INSERT INTO customers VALUES (60, 'Hedge Fund Associates', 3, 'MEDIUM', 'USA', 'North America', '2023-12-28', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (61, 'CloudNine Systems', 1, 'SMALL', 'Canada', 'North America', '2022-07-22', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (62, 'Northern Health Services', 2, 'MEDIUM', 'Canada', 'North America', '2022-04-30', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (63, 'Maple Financial', 3, 'LARGE', 'Canada', 'North America', '2022-08-14', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (64, 'ShopSmart Retail', 4, 'SMALL', 'Canada', 'North America', '2022-09-03', 'Emily Brown', 'Paid Ads');
INSERT INTO customers VALUES (65, 'Toronto Tech Hub', 1, 'MEDIUM', 'Canada', 'North America', '2023-01-20', 'Sarah Miller', 'Trade Show');
INSERT INTO customers VALUES (66, 'Vancouver Medical Center', 2, 'LARGE', 'Canada', 'North America', '2023-03-15', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (67, 'Canadian Investment Bank', 3, 'ENTERPRISE', 'Canada', 'North America', '2023-05-08', 'John Davis', 'Enterprise Sales');
------------------------------------------------------------------------------------------------------------------------------------


INSERT INTO customers VALUES (68, 'Montreal Retail Corp', 4, 'MEDIUM', 'Canada', 'North America', '2023-07-12', 'Emily Brown', 'Content Marketing');
INSERT INTO customers VALUES (69, 'Alberta Manufacturing', 5, 'LARGE', 'Canada', 'North America', '2023-09-05', 'John Davis', 'Trade Show');
INSERT INTO customers VALUES (70, 'Ottawa EdTech', 6, 'SMALL', 'Canada', 'North America', '2023-11-18', 'Emily Brown', 'Organic Search');
INSERT INTO customers VALUES (71, 'Whistler Resorts', 7, 'MEDIUM', 'Canada', 'North America', '2024-01-10', 'Sarah Miller', 'Referral');
INSERT INTO customers VALUES (72, 'Canadian Broadcasting', 8, 'MEDIUM', 'Canada', 'North America', '2024-02-22', 'John Davis', 'Enterprise Sales');
INSERT INTO customers VALUES (73, 'Quebec Software Solutions', 1, 'SMALL', 'Canada', 'North America', '2022-11-05', 'Emily Brown', 'Paid Ads');
INSERT INTO customers VALUES (74, 'Maritime Health Group', 2, 'SMALL', 'Canada', 'North America', '2023-02-18', 'Sarah Miller', 'Organic Search');
INSERT INTO customers VALUES (75, 'Prairie Financial Services', 3, 'MEDIUM', 'Canada', 'North America', '2023-06-25', 'John Davis', 'Referral');
INSERT INTO customers VALUES (76, 'PrecisionWorks Ltd', 5, 'LARGE', 'UK', 'Europe', '2022-02-28', 'Michael Chen', 'Trade Show');
INSERT INTO customers VALUES (77, 'BritEd Online', 6, 'MEDIUM', 'UK', 'Europe', '2022-05-15', 'Michael Chen', 'Content Marketing');
INSERT INTO customers VALUES (78, 'London Hospitality Group', 7, 'ENTERPRISE', 'UK', 'Europe', '2022-01-20', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (79, 'Digital Media UK', 8, 'SMALL', 'UK', 'Europe', '2022-10-08', 'Michael Chen', 'Organic Search');
INSERT INTO customers VALUES (80, 'Thames Technology', 1, 'MEDIUM', 'UK', 'Europe', '2022-06-18', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (81, 'NHS Digital Partner', 2, 'LARGE', 'UK', 'Europe', '2022-09-25', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (82, 'City of London Finance', 3, 'ENTERPRISE', 'UK', 'Europe', '2022-11-30', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (83, 'British Retail Consortium', 4, 'LARGE', 'UK', 'Europe', '2023-02-14', 'Michael Chen', 'Trade Show');
INSERT INTO customers VALUES (84, 'Manchester Manufacturing', 5, 'MEDIUM', 'UK', 'Europe', '2023-04-22', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (85, 'Oxford Learning Institute', 6, 'MEDIUM', 'UK', 'Europe', '2023-06-30', 'Michael Chen', 'Content Marketing');
INSERT INTO customers VALUES (86, 'Edinburgh Hotels', 7, 'SMALL', 'UK', 'Europe', '2023-08-15', 'Michael Chen', 'Organic Search');
INSERT INTO customers VALUES (87, 'BBC Digital Services', 8, 'LARGE', 'UK', 'Europe', '2023-10-20', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (88, 'Cambridge AI Labs', 1, 'SMALL', 'UK', 'Europe', '2023-12-05', 'Michael Chen', 'Paid Ads');
INSERT INTO customers VALUES (89, 'Liverpool Healthcare', 2, 'SMALL', 'UK', 'Europe', '2024-01-25', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (90, 'Birmingham Bank', 3, 'MEDIUM', 'UK', 'Europe', '2024-03-08', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (91, 'Leeds Retail Group', 4, 'SMALL', 'UK', 'Europe', '2022-08-12', 'Michael Chen', 'Paid Ads');
INSERT INTO customers VALUES (92, 'Bristol Engineering', 5, 'MEDIUM', 'UK', 'Europe', '2023-01-08', 'Michael Chen', 'Trade Show');
INSERT INTO customers VALUES (93, 'Glasgow University Online', 6, 'SMALL', 'UK', 'Europe', '2023-05-18', 'Michael Chen', 'Organic Search');

----------------------------------------------------------------------------------------------------------------------------------
INSERT INTO customers VALUES (94, 'Cornwall Resorts', 7, 'SMALL', 'UK', 'Europe', '2023-09-28', 'Michael Chen', 'Content Marketing');
INSERT INTO customers VALUES (95, 'Welsh Media Group', 8, 'SMALL', 'UK', 'Europe', '2024-02-12', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (96, 'TechVentures GmbH', 1, 'MEDIUM', 'Germany', 'Europe', '2022-03-18', 'Michael Chen', 'Trade Show');
INSERT INTO customers VALUES (97, 'HealthCare Deutschland', 2, 'LARGE', 'Germany', 'Europe', '2022-06-25', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (98, 'Frankfurt Bank AG', 3, 'ENTERPRISE', 'Germany', 'Europe', '2022-04-12', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (99, 'EuroRetail GmbH', 4, 'MEDIUM', 'Germany', 'Europe', '2022-08-30', 'Michael Chen', 'Paid Ads');
INSERT INTO customers VALUES (100, 'Berlin Software House', 1, 'SMALL', 'Germany', 'Europe', '2022-12-15', 'Michael Chen', 'Organic Search');
INSERT INTO customers VALUES (101, 'Munich Medical Tech', 2, 'MEDIUM', 'Germany', 'Europe', '2023-03-28', 'Michael Chen', 'Content Marketing');
INSERT INTO customers VALUES (102, 'Deutsche Investment', 3, 'LARGE', 'Germany', 'Europe', '2023-06-10', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (103, 'Hamburg Retail Chain', 4, 'LARGE', 'Germany', 'Europe', '2023-08-22', 'Michael Chen', 'Trade Show');
INSERT INTO customers VALUES (104, 'Stuttgart Manufacturing', 5, 'ENTERPRISE', 'Germany', 'Europe', '2023-11-05', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (105, 'Cologne EdTech', 6, 'SMALL', 'Germany', 'Europe', '2024-01-15', 'Michael Chen', 'Paid Ads');
INSERT INTO customers VALUES (106, 'Alpine Resorts GmbH', 7, 'MEDIUM', 'Germany', 'Europe', '2024-03-20', 'Michael Chen', 'Organic Search');
INSERT INTO customers VALUES (107, 'German Media Conglomerate', 8, 'LARGE', 'Germany', 'Europe', '2022-10-22', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (108, 'Dresden Tech Startup', 1, 'SMALL', 'Germany', 'Europe', '2023-02-08', 'Michael Chen', 'Content Marketing');
INSERT INTO customers VALUES (109, 'Hannover Health Systems', 2, 'MEDIUM', 'Germany', 'Europe', '2023-07-18', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (110, 'Dusseldorf Finance', 3, 'MEDIUM', 'Germany', 'Europe', '2023-12-30', 'Michael Chen', 'Trade Show');
INSERT INTO customers VALUES (111, 'Paris Tech Startup', 1, 'SMALL', 'France', 'Europe', '2023-01-15', 'Michael Chen', 'Organic Search');
INSERT INTO customers VALUES (112, 'French Healthcare SA', 2, 'MEDIUM', 'France', 'Europe', '2023-02-20', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (113, 'Lyon Financial Services', 3, 'LARGE', 'France', 'Europe', '2023-03-10', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (114, 'Marseille Retail', 4, 'SMALL', 'France', 'Europe', '2023-05-25', 'Michael Chen', 'Paid Ads');
INSERT INTO customers VALUES (115, 'Toulouse Manufacturing', 5, 'MEDIUM', 'France', 'Europe', '2023-08-08', 'Michael Chen', 'Trade Show');
INSERT INTO customers VALUES (116, 'Bordeaux University Online', 6, 'SMALL', 'France', 'Europe', '2023-10-15', 'Michael Chen', 'Content Marketing');
----------------------------------------------------------------------------------------------------------------------


INSERT INTO customers VALUES (117, 'Nice Hotels Group', 7, 'MEDIUM', 'France', 'Europe', '2024-01-05', 'Michael Chen', 'Organic Search');
INSERT INTO customers VALUES (118, 'French Media Network', 8, 'MEDIUM', 'France', 'Europe', '2024-02-28', 'Michael Chen', 'Referral');
INSERT INTO customers VALUES (119, 'Strasbourg Tech', 1, 'SMALL', 'France', 'Europe', '2022-09-12', 'Michael Chen', 'Enterprise Sales');
INSERT INTO customers VALUES (120, 'Nantes Health Clinic', 2, 'SMALL', 'France', 'Europe', '2023-04-18', 'Michael Chen', 'Paid Ads');
INSERT INTO customers VALUES (121, 'Tokyo Tech Corp', 1, 'LARGE', 'Japan', 'Asia Pacific', '2022-02-10', 'Lisa Wang', 'Enterprise Sales');
INSERT INTO customers VALUES (122, 'Osaka Medical Center', 2, 'MEDIUM', 'Japan', 'Asia Pacific', '2022-07-05', 'Lisa Wang', 'Referral');
INSERT INTO customers VALUES (123, 'Nippon Finance', 3, 'LARGE', 'Japan', 'Asia Pacific', '2022-05-22', 'Lisa Wang', 'Enterprise Sales');
INSERT INTO customers VALUES (124, 'AsiaShop Online', 4, 'SMALL', 'Japan', 'Asia Pacific', '2022-09-15', 'Lisa Wang', 'Organic Search');
INSERT INTO customers VALUES (125, 'Kyoto Manufacturing', 5, 'MEDIUM', 'Japan', 'Asia Pacific', '2023-01-28', 'Lisa Wang', 'Trade Show');
INSERT INTO customers VALUES (126, 'Japanese EdTech', 6, 'SMALL', 'Japan', 'Asia Pacific', '2023-05-12', 'Lisa Wang', 'Content Marketing');
INSERT INTO customers VALUES (127, 'Hokkaido Resorts', 7, 'MEDIUM', 'Japan', 'Asia Pacific', '2023-08-25', 'Lisa Wang', 'Referral');
INSERT INTO customers VALUES (128, 'Nagoya Media Corp', 8, 'SMALL', 'Japan', 'Asia Pacific', '2023-11-30', 'Lisa Wang', 'Paid Ads');
INSERT INTO customers VALUES (129, 'Fukuoka Software', 1, 'SMALL', 'Japan', 'Asia Pacific', '2024-02-08', 'Lisa Wang', 'Organic Search');
INSERT INTO customers VALUES (130, 'Sapporo Health Systems', 2, 'SMALL', 'Japan', 'Asia Pacific', '2024-03-22', 'Lisa Wang', 'Enterprise Sales');
INSERT INTO customers VALUES (131, 'Sydney Software House', 1, 'MEDIUM', 'Australia', 'Asia Pacific', '2022-03-08', 'Lisa Wang', 'Trade Show');
INSERT INTO customers VALUES (132, 'AusHealth Network', 2, 'LARGE', 'Australia', 'Asia Pacific', '2022-06-18', 'Lisa Wang', 'Referral');
INSERT INTO customers VALUES (133, 'Pacific Finance Ltd', 3, 'MEDIUM', 'Australia', 'Asia Pacific', '2022-08-25', 'Lisa Wang', 'Content Marketing');
INSERT INTO customers VALUES (134, 'DownUnder Retail', 4, 'SMALL', 'Australia', 'Asia Pacific', '2022-11-02', 'Lisa Wang', 'Paid Ads');
INSERT INTO customers VALUES (135, 'Melbourne Tech Ventures', 1, 'MEDIUM', 'Australia', 'Asia Pacific', '2023-02-15', 'Lisa Wang', 'Enterprise Sales');
------------------------------------------------------------------------------------------------------------------------------------


INSERT INTO customers VALUES (136, 'Brisbane Medical Group', 2, 'MEDIUM', 'Australia', 'Asia Pacific', '2023-05-28', 'Lisa Wang', 'Organic Search');
INSERT INTO customers VALUES (137, 'Perth Mining Finance', 3, 'LARGE', 'Australia', 'Asia Pacific', '2023-08-10', 'Lisa Wang', 'Trade Show');
INSERT INTO customers VALUES (138, 'Adelaide Retail', 4, 'SMALL', 'Australia', 'Asia Pacific', '2023-11-22', 'Lisa Wang', 'Referral');
INSERT INTO customers VALUES (139, 'Canberra EdTech', 6, 'SMALL', 'Australia', 'Asia Pacific', '2024-01-30', 'Lisa Wang', 'Content Marketing');
INSERT INTO customers VALUES (140, 'Gold Coast Resorts', 7, 'MEDIUM', 'Australia', 'Asia Pacific', '2024-03-12', 'Lisa Wang', 'Paid Ads');
INSERT INTO customers VALUES (141, 'Singapore Tech Hub', 1, 'MEDIUM', 'Singapore', 'Asia Pacific', '2023-02-28', 'Lisa Wang', 'Trade Show');
INSERT INTO customers VALUES (142, 'Hong Kong Finance', 3, 'LARGE', 'Hong Kong', 'Asia Pacific', '2023-03-22', 'Lisa Wang', 'Enterprise Sales');
INSERT INTO customers VALUES (143, 'Seoul Software', 1, 'SMALL', 'South Korea', 'Asia Pacific', '2023-04-18', 'Lisa Wang', 'Organic Search');
INSERT INTO customers VALUES (144, 'Mumbai Medical Tech', 2, 'MEDIUM', 'India', 'Asia Pacific', '2023-05-08', 'Lisa Wang', 'Referral');
INSERT INTO customers VALUES (145, 'Delhi Retail Solutions', 4, 'SMALL', 'India', 'Asia Pacific', '2023-06-12', 'Lisa Wang', 'Paid Ads');
INSERT INTO customers VALUES (146, 'Bangkok Tech Startup', 1, 'SMALL', 'Thailand', 'Asia Pacific', '2023-08-05', 'Lisa Wang', 'Content Marketing');
INSERT INTO customers VALUES (147, 'Kuala Lumpur Finance', 3, 'MEDIUM', 'Malaysia', 'Asia Pacific', '2023-10-18', 'Lisa Wang', 'Trade Show');
INSERT INTO customers VALUES (148, 'Jakarta Retail Group', 4, 'MEDIUM', 'Indonesia', 'Asia Pacific', '2023-12-08', 'Lisa Wang', 'Referral');
INSERT INTO customers VALUES (149, 'Manila Health Services', 2, 'SMALL', 'Philippines', 'Asia Pacific', '2024-02-20', 'Lisa Wang', 'Organic Search');
INSERT INTO customers VALUES (150, 'Vietnam Manufacturing', 5, 'MEDIUM', 'Vietnam', 'Asia Pacific', '2024-03-28', 'Lisa Wang', 'Enterprise Sales');

-- SUBSCRIPTIONS (163 rows) - Including plan changes, upgrades, cancellations
-- Initial subscriptions for all customers plus upgrades/changes
INSERT INTO subscriptions VALUES (1, 1, 2, '2022-01-15', NULL, 149.00, 'ACTIVE', 12, 'MONTHLY');
INSERT INTO subscriptions VALUES (2, 2, 3, '2022-02-20', NULL, 299.00, 'ACTIVE', 35, 'MONTHLY');
INSERT INTO subscriptions VALUES (3, 3, 5, '2022-01-08', NULL, 999.00, 'ACTIVE', 150, 'ANNUAL');
INSERT INTO subscriptions VALUES (4, 4, 3, '2022-03-12', '2023-08-15', 299.00, 'CANCELLED', 40, 'MONTHLY');
INSERT INTO subscriptions VALUES (5, 5, 2, '2022-04-05', '2023-01-10', 149.00, 'UPGRADED', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (6, 5, 3, '2023-01-10', NULL, 299.00, 'ACTIVE', 28, 'MONTHLY');
INSERT INTO subscriptions VALUES (7, 6, 1, '2022-05-18', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (8, 7, 4, '2022-03-25', '2023-06-01', 599.00, 'DOWNGRADED', 80, 'ANNUAL');
INSERT INTO subscriptions VALUES (9, 7, 3, '2023-06-01', NULL, 299.00, 'ACTIVE', 45, 'MONTHLY');
INSERT INTO subscriptions VALUES (10, 8, 2, '2022-06-10', '2023-09-20', 149.00, 'CANCELLED', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (11, 9, 1, '2022-10-15', '2023-07-15', 49.00, 'UPGRADED', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (12, 9, 2, '2023-07-15', NULL, 149.00, 'ACTIVE', 12, 'MONTHLY');
INSERT INTO subscriptions VALUES (13, 10, 1, '2022-11-20', NULL, 49.00, 'ACTIVE', 5, 'MONTHLY');
INSERT INTO subscriptions VALUES (14, 11, 2, '2022-12-05', '2024-01-05', 149.00, 'UPGRADED', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (15, 11, 3, '2024-01-05', NULL, 299.00, 'ACTIVE', 28, 'MONTHLY');
INSERT INTO subscriptions VALUES (16, 12, 2, '2023-01-10', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (17, 13, 3, '2023-01-25', NULL, 299.00, 'ACTIVE', 42, 'ANNUAL');
INSERT INTO subscriptions VALUES (18, 14, 3, '2023-02-08', NULL, 299.00, 'ACTIVE', 55, 'ANNUAL');
INSERT INTO subscriptions VALUES (19, 15, 2, '2023-02-22', '2024-02-22', 149.00, 'CANCELLED', 12, 'MONTHLY');
INSERT INTO subscriptions VALUES (20, 16, 4, '2023-03-05', NULL, 599.00, 'ACTIVE', 88, 'ANNUAL');
INSERT INTO subscriptions VALUES (21, 17, 1, '2023-03-18', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (22, 18, 1, '2023-04-02', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (23, 19, 2, '2023-04-15', NULL, 149.00, 'ACTIVE', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (24, 20, 1, '2023-05-01', '2023-11-01', 49.00, 'CANCELLED', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (25, 21, 2, '2023-05-12', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (26, 22, 1, '2023-05-28', NULL, 49.00, 'ACTIVE', 5, 'MONTHLY');
INSERT INTO subscriptions VALUES (27, 23, 1, '2023-06-10', '2024-01-10', 49.00, 'CANCELLED', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (28, 24, 2, '2023-06-22', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (29, 25, 2, '2023-07-05', '2024-01-05', 149.00, 'UPGRADED', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (30, 25, 3, '2024-01-05', NULL, 299.00, 'ACTIVE', 28, 'MONTHLY');
INSERT INTO subscriptions VALUES (31, 26, 1, '2023-07-20', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (32, 27, 2, '2023-08-05', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (33, 28, 1, '2023-08-18', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (34, 29, 3, '2023-09-02', NULL, 299.00, 'ACTIVE', 52, 'ANNUAL');
INSERT INTO subscriptions VALUES (35, 30, 2, '2023-09-15', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (36, 31, 2, '2023-10-01', NULL, 149.00, 'ACTIVE', 20, 'MONTHLY');
INSERT INTO subscriptions VALUES (37, 32, 1, '2023-10-15', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (38, 33, 1, '2023-11-01', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (39, 34, 1, '2023-11-15', '2024-02-15', 49.00, 'UPGRADED', 5, 'MONTHLY');
INSERT INTO subscriptions VALUES (40, 34, 2, '2024-02-15', NULL, 149.00, 'ACTIVE', 10, 'MONTHLY');
INSERT INTO subscriptions VALUES (41, 35, 1, '2023-12-01', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (42, 36, 2, '2023-12-12', NULL, 149.00, 'ACTIVE', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (43, 37, 1, '2024-01-05', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (44, 38, 3, '2024-01-18', NULL, 299.00, 'ACTIVE', 48, 'ANNUAL');
INSERT INTO subscriptions VALUES (45, 39, 1, '2024-02-01', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (46, 40, 2, '2024-02-15', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (47, 41, 2, '2024-03-01', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (48, 42, 1, '2024-03-15', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (49, 43, 2, '2022-07-14', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (50, 44, 4, '2022-08-22', NULL, 599.00, 'ACTIVE', 75, 'ANNUAL');
INSERT INTO subscriptions VALUES (51, 45, 2, '2022-09-10', '2023-12-10', 149.00, 'UPGRADED', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (52, 45, 3, '2023-12-10', NULL, 299.00, 'ACTIVE', 32, 'MONTHLY');
INSERT INTO subscriptions VALUES (53, 46, 3, '2022-10-05', NULL, 299.00, 'ACTIVE', 55, 'ANNUAL');
INSERT INTO subscriptions VALUES (54, 47, 5, '2022-11-18', NULL, 999.00, 'ACTIVE', 180, 'ANNUAL');
INSERT INTO subscriptions VALUES (55, 48, 5, '2022-12-20', NULL, 999.00, 'ACTIVE', 220, 'ANNUAL');
INSERT INTO subscriptions VALUES (56, 49, 4, '2023-01-15', NULL, 599.00, 'ACTIVE', 85, 'ANNUAL');
INSERT INTO subscriptions VALUES (57, 50, 2, '2023-02-28', '2023-11-28', 149.00, 'UPGRADED', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (58, 50, 3, '2023-11-28', NULL, 299.00, 'ACTIVE', 25, 'MONTHLY');
INSERT INTO subscriptions VALUES (59, 51, 2, '2023-03-22', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (60, 52, 2, '2023-04-30', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (61, 53, 4, '2023-05-20', NULL, 599.00, 'ACTIVE', 92, 'ANNUAL');
INSERT INTO subscriptions VALUES (62, 54, 2, '2023-06-15', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (63, 55, 1, '2023-07-28', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (64, 56, 4, '2023-08-12', NULL, 599.00, 'ACTIVE', 95, 'ANNUAL');
INSERT INTO subscriptions VALUES (65, 57, 2, '2023-09-25', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (66, 58, 1, '2023-10-30', NULL, 49.00, 'ACTIVE', 5, 'MONTHLY');
INSERT INTO subscriptions VALUES (67, 59, 1, '2023-11-22', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (68, 60, 2, '2023-12-28', NULL, 149.00, 'ACTIVE', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (69, 61, 1, '2022-07-22', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (70, 62, 2, '2022-04-30', '2023-04-30', 149.00, 'UPGRADED', 14, 'ANNUAL');
INSERT INTO subscriptions VALUES (71, 62, 3, '2023-04-30', NULL, 299.00, 'ACTIVE', 25, 'ANNUAL');
INSERT INTO subscriptions VALUES (72, 63, 4, '2022-08-14', NULL, 599.00, 'ACTIVE', 95, 'ANNUAL');
INSERT INTO subscriptions VALUES (73, 64, 1, '2022-09-03', '2023-03-15', 49.00, 'CANCELLED', 5, 'MONTHLY');
INSERT INTO subscriptions VALUES (74, 65, 2, '2023-01-20', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (75, 66, 3, '2023-03-15', NULL, 299.00, 'ACTIVE', 42, 'ANNUAL');
INSERT INTO subscriptions VALUES (76, 67, 5, '2023-05-08', NULL, 999.00, 'ACTIVE', 165, 'ANNUAL');
INSERT INTO subscriptions VALUES (77, 68, 2, '2023-07-12', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (78, 69, 3, '2023-09-05', NULL, 299.00, 'ACTIVE', 48, 'ANNUAL');
INSERT INTO subscriptions VALUES (79, 70, 1, '2023-11-18', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (80, 71, 2, '2024-01-10', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (81, 72, 2, '2024-02-22', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (82, 73, 1, '2022-11-05', '2023-08-05', 49.00, 'CANCELLED', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (83, 74, 1, '2023-02-18', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (84, 75, 2, '2023-06-25', NULL, 149.00, 'ACTIVE', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (85, 76, 3, '2022-02-28', NULL, 299.00, 'ACTIVE', 48, 'MONTHLY');
INSERT INTO subscriptions VALUES (86, 77, 2, '2022-05-15', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (87, 78, 5, '2022-01-20', NULL, 999.00, 'ACTIVE', 200, 'ANNUAL');
INSERT INTO subscriptions VALUES (88, 79, 1, '2022-10-08', '2023-04-08', 49.00, 'CANCELLED', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (89, 80, 2, '2022-06-18', '2023-06-18', 149.00, 'UPGRADED', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (90, 80, 3, '2023-06-18', NULL, 299.00, 'ACTIVE', 22, 'MONTHLY');
INSERT INTO subscriptions VALUES (91, 81, 3, '2022-09-25', NULL, 299.00, 'ACTIVE', 45, 'ANNUAL');
INSERT INTO subscriptions VALUES (92, 82, 5, '2022-11-30', NULL, 999.00, 'ACTIVE', 175, 'ANNUAL');
INSERT INTO subscriptions VALUES (93, 83, 4, '2023-02-14', NULL, 599.00, 'ACTIVE', 88, 'ANNUAL');
INSERT INTO subscriptions VALUES (94, 84, 2, '2023-04-22', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (95, 85, 2, '2023-06-30', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (96, 86, 1, '2023-08-15', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (97, 87, 4, '2023-10-20', NULL, 599.00, 'ACTIVE', 78, 'ANNUAL');
INSERT INTO subscriptions VALUES (98, 88, 1, '2023-12-05', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (99, 89, 1, '2024-01-25', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (100, 90, 2, '2024-03-08', NULL, 149.00, 'ACTIVE', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (101, 91, 1, '2022-08-12', '2023-05-12', 49.00, 'CANCELLED', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (102, 92, 2, '2023-01-08', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (103, 93, 1, '2023-05-18', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (104, 94, 1, '2023-09-28', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (105, 95, 1, '2024-02-12', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (106, 96, 2, '2022-03-18', '2023-09-18', 149.00, 'UPGRADED', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (107, 96, 3, '2023-09-18', NULL, 299.00, 'ACTIVE', 30, 'MONTHLY');
INSERT INTO subscriptions VALUES (108, 97, 3, '2022-06-25', NULL, 299.00, 'ACTIVE', 42, 'ANNUAL');
INSERT INTO subscriptions VALUES (109, 98, 5, '2022-04-12', NULL, 999.00, 'ACTIVE', 180, 'ANNUAL');
INSERT INTO subscriptions VALUES (110, 99, 2, '2022-08-30', NULL, 149.00, 'ACTIVE', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (111, 100, 1, '2022-12-15', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (112, 101, 2, '2023-03-28', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (113, 102, 4, '2023-06-10', NULL, 599.00, 'ACTIVE', 72, 'ANNUAL');
INSERT INTO subscriptions VALUES (114, 103, 3, '2023-08-22', NULL, 299.00, 'ACTIVE', 48, 'ANNUAL');
INSERT INTO subscriptions VALUES (115, 104, 5, '2023-11-05', NULL, 999.00, 'ACTIVE', 195, 'ANNUAL');
INSERT INTO subscriptions VALUES (116, 105, 1, '2024-01-15', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (117, 106, 2, '2024-03-20', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (118, 107, 4, '2022-10-22', NULL, 599.00, 'ACTIVE', 82, 'ANNUAL');
INSERT INTO subscriptions VALUES (119, 108, 1, '2023-02-08', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (120, 109, 2, '2023-07-18', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (121, 110, 2, '2023-12-30', NULL, 149.00, 'ACTIVE', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (122, 111, 1, '2023-01-15', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (123, 112, 2, '2023-02-20', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (124, 113, 4, '2023-03-10', NULL, 599.00, 'ACTIVE', 65, 'ANNUAL');
INSERT INTO subscriptions VALUES (125, 114, 1, '2023-05-25', '2024-01-25', 49.00, 'CANCELLED', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (126, 115, 2, '2023-08-08', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (127, 116, 1, '2023-10-15', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (128, 117, 2, '2024-01-05', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (129, 118, 2, '2024-02-28', NULL, 149.00, 'ACTIVE', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (130, 119, 1, '2022-09-12', '2023-06-12', 49.00, 'CANCELLED', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (131, 120, 1, '2023-04-18', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (132, 121, 4, '2022-02-10', NULL, 599.00, 'ACTIVE', 85, 'ANNUAL');
INSERT INTO subscriptions VALUES (133, 122, 2, '2022-07-05', NULL, 149.00, 'ACTIVE', 12, 'MONTHLY');
INSERT INTO subscriptions VALUES (134, 123, 4, '2022-05-22', NULL, 599.00, 'ACTIVE', 75, 'ANNUAL');
INSERT INTO subscriptions VALUES (135, 124, 1, '2022-09-15', '2023-06-15', 49.00, 'CANCELLED', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (136, 125, 2, '2023-01-28', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (137, 126, 1, '2023-05-12', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (138, 127, 2, '2023-08-25', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (139, 128, 1, '2023-11-30', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (140, 129, 1, '2024-02-08', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (141, 130, 1, '2024-03-22', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (142, 131, 2, '2022-03-08', '2023-03-08', 149.00, 'UPGRADED', 16, 'ANNUAL');
INSERT INTO subscriptions VALUES (143, 131, 3, '2023-03-08', NULL, 299.00, 'ACTIVE', 32, 'ANNUAL');
INSERT INTO subscriptions VALUES (144, 132, 3, '2022-06-18', NULL, 299.00, 'ACTIVE', 38, 'MONTHLY');
INSERT INTO subscriptions VALUES (145, 133, 2, '2022-08-25', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (146, 134, 1, '2022-11-02', '2023-05-02', 49.00, 'CANCELLED', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (147, 135, 2, '2023-02-15', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');
INSERT INTO subscriptions VALUES (148, 136, 2, '2023-05-28', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (149, 137, 4, '2023-08-10', NULL, 599.00, 'ACTIVE', 68, 'ANNUAL');
INSERT INTO subscriptions VALUES (150, 138, 1, '2023-11-22', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (151, 139, 1, '2024-01-30', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (152, 140, 2, '2024-03-12', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (153, 141, 2, '2023-02-28', '2023-11-28', 149.00, 'UPGRADED', 15, 'MONTHLY');
INSERT INTO subscriptions VALUES (154, 141, 3, '2023-11-28', NULL, 299.00, 'ACTIVE', 25, 'MONTHLY');
INSERT INTO subscriptions VALUES (155, 142, 4, '2023-03-22', NULL, 599.00, 'ACTIVE', 72, 'ANNUAL');
INSERT INTO subscriptions VALUES (156, 143, 1, '2023-04-18', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (157, 144, 2, '2023-05-08', NULL, 149.00, 'ACTIVE', 12, 'MONTHLY');
INSERT INTO subscriptions VALUES (158, 145, 1, '2023-06-12', '2024-03-12', 49.00, 'CANCELLED', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (159, 146, 1, '2023-08-05', NULL, 49.00, 'ACTIVE', 4, 'MONTHLY');
INSERT INTO subscriptions VALUES (160, 147, 2, '2023-10-18', NULL, 149.00, 'ACTIVE', 14, 'MONTHLY');
INSERT INTO subscriptions VALUES (161, 148, 2, '2023-12-08', NULL, 149.00, 'ACTIVE', 16, 'MONTHLY');
INSERT INTO subscriptions VALUES (162, 149, 1, '2024-02-20', NULL, 49.00, 'ACTIVE', 3, 'MONTHLY');
INSERT INTO subscriptions VALUES (163, 150, 2, '2024-03-28', NULL, 149.00, 'ACTIVE', 18, 'MONTHLY');

-- PAYMENTS (350 rows) - Monthly payments for active subscriptions
-- Generating payments for 2023-2024 period
INSERT INTO payments VALUES (1, 1, 1, '2023-01-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (2, 1, 1, '2023-02-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (3, 1, 1, '2023-03-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (4, 1, 1, '2023-04-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (5, 1, 1, '2023-05-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (6, 1, 1, '2023-06-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (7, 1, 1, '2023-07-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (8, 1, 1, '2023-08-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (9, 1, 1, '2023-09-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (10, 1, 1, '2023-10-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (11, 1, 1, '2023-11-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (12, 1, 1, '2023-12-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (13, 2, 2, '2023-01-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (14, 2, 2, '2023-02-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (15, 2, 2, '2023-03-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (16, 2, 2, '2023-04-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (17, 2, 2, '2023-05-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (18, 2, 2, '2023-06-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (19, 2, 2, '2023-07-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (20, 2, 2, '2023-08-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (21, 2, 2, '2023-09-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (22, 2, 2, '2023-10-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (23, 2, 2, '2023-11-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (24, 2, 2, '2023-12-20', 299.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (25, 3, 3, '2023-01-08', 9990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (26, 5, 6, '2023-02-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (27, 5, 6, '2023-03-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (28, 5, 6, '2023-04-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (29, 5, 6, '2023-05-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (30, 5, 6, '2023-06-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (31, 5, 6, '2023-07-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (32, 5, 6, '2023-08-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (33, 5, 6, '2023-09-05', 299.00, 'Credit Card', 'FAILED');
INSERT INTO payments VALUES (34, 5, 6, '2023-09-08', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (35, 5, 6, '2023-10-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (36, 5, 6, '2023-11-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (37, 5, 6, '2023-12-05', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (38, 6, 7, '2023-01-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (39, 6, 7, '2023-02-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (40, 6, 7, '2023-03-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (41, 6, 7, '2023-04-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (42, 6, 7, '2023-05-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (43, 6, 7, '2023-06-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (44, 6, 7, '2023-07-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (45, 6, 7, '2023-08-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (46, 6, 7, '2023-09-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (47, 6, 7, '2023-10-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (48, 6, 7, '2023-11-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (49, 6, 7, '2023-12-18', 49.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (50, 7, 9, '2023-07-01', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (51, 7, 9, '2023-08-01', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (52, 7, 9, '2023-09-01', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (53, 7, 9, '2023-10-01', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (54, 7, 9, '2023-11-01', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (55, 7, 9, '2023-12-01', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (56, 47, 54, '2023-11-18', 9990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (57, 48, 55, '2023-12-20', 9990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (58, 78, 87, '2023-01-20', 9990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (59, 82, 92, '2023-11-30', 9990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (60, 98, 109, '2023-04-12', 9990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (61, 67, 76, '2023-05-08', 9990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (62, 104, 115, '2023-11-05', 9990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (63, 44, 50, '2023-08-22', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (64, 49, 56, '2023-01-15', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (65, 56, 64, '2023-08-12', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (66, 63, 72, '2023-08-14', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (67, 83, 93, '2023-02-14', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (68, 87, 97, '2023-10-20', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (69, 102, 113, '2023-06-10', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (70, 107, 118, '2023-10-22', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (71, 113, 124, '2023-03-10', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (72, 121, 132, '2023-02-10', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (73, 123, 134, '2023-05-22', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (74, 137, 149, '2023-08-10', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (75, 142, 155, '2023-03-22', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (76, 16, 20, '2023-03-05', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (77, 53, 61, '2023-05-20', 5990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (78, 13, 17, '2023-01-25', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (79, 14, 18, '2023-02-08', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (80, 29, 34, '2023-09-02', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (81, 38, 44, '2024-01-18', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (82, 46, 53, '2023-10-05', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (83, 66, 75, '2023-03-15', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (84, 69, 78, '2023-09-05', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (85, 81, 91, '2023-09-25', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (86, 97, 108, '2023-06-25', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (87, 103, 114, '2023-08-22', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (88, 131, 143, '2023-03-08', 2990.00, 'Bank Transfer', 'COMPLETED');
INSERT INTO payments VALUES (89, 9, 12, '2023-08-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (90, 9, 12, '2023-09-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (91, 9, 12, '2023-10-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (92, 9, 12, '2023-11-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (93, 9, 12, '2023-12-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (94, 12, 16, '2023-02-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (95, 12, 16, '2023-03-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (96, 12, 16, '2023-04-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (97, 12, 16, '2023-05-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (98, 12, 16, '2023-06-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (99, 12, 16, '2023-07-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (100, 12, 16, '2023-08-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (101, 12, 16, '2023-09-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (102, 12, 16, '2023-10-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (103, 12, 16, '2023-11-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (104, 12, 16, '2023-12-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (105, 19, 23, '2023-05-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (106, 19, 23, '2023-06-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (107, 19, 23, '2023-07-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (108, 19, 23, '2023-08-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (109, 19, 23, '2023-09-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (110, 19, 23, '2023-10-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (111, 19, 23, '2023-11-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (112, 19, 23, '2023-12-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (113, 21, 25, '2023-06-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (114, 21, 25, '2023-07-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (115, 21, 25, '2023-08-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (116, 21, 25, '2023-09-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (117, 21, 25, '2023-10-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (118, 21, 25, '2023-11-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (119, 21, 25, '2023-12-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (120, 24, 28, '2023-07-22', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (121, 24, 28, '2023-08-22', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (122, 24, 28, '2023-09-22', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (123, 24, 28, '2023-10-22', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (124, 24, 28, '2023-11-22', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (125, 24, 28, '2023-12-22', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (126, 27, 32, '2023-09-05', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (127, 27, 32, '2023-10-05', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (128, 27, 32, '2023-11-05', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (129, 27, 32, '2023-12-05', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (130, 30, 35, '2023-10-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (131, 30, 35, '2023-11-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (132, 30, 35, '2023-12-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (133, 31, 36, '2023-11-01', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (134, 31, 36, '2023-12-01', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (135, 36, 42, '2024-01-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (136, 36, 42, '2024-02-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (137, 36, 42, '2024-03-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (138, 40, 46, '2024-03-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (139, 43, 49, '2023-08-14', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (140, 43, 49, '2023-09-14', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (141, 43, 49, '2023-10-14', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (142, 43, 49, '2023-11-14', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (143, 43, 49, '2023-12-14', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (144, 50, 58, '2023-12-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (145, 50, 58, '2024-01-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (146, 50, 58, '2024-02-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (147, 51, 59, '2023-04-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (148, 51, 59, '2023-05-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (149, 51, 59, '2023-06-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (150, 51, 59, '2023-07-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (151, 51, 59, '2023-08-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (152, 51, 59, '2023-09-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (153, 51, 59, '2023-10-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (154, 51, 59, '2023-11-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (155, 51, 59, '2023-12-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (156, 52, 60, '2023-05-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (157, 52, 60, '2023-06-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (158, 52, 60, '2023-07-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (159, 52, 60, '2023-08-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (160, 52, 60, '2023-09-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (161, 52, 60, '2023-10-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (162, 52, 60, '2023-11-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (163, 52, 60, '2023-12-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (164, 54, 62, '2023-07-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (165, 54, 62, '2023-08-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (166, 54, 62, '2023-09-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (167, 54, 62, '2023-10-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (168, 54, 62, '2023-11-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (169, 54, 62, '2023-12-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (170, 57, 65, '2023-10-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (171, 57, 65, '2023-11-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (172, 57, 65, '2023-12-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (173, 60, 68, '2024-01-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (174, 60, 68, '2024-02-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (175, 65, 74, '2023-02-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (176, 65, 74, '2023-03-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (177, 65, 74, '2023-04-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (178, 65, 74, '2023-05-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (179, 65, 74, '2023-06-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (180, 65, 74, '2023-07-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (181, 65, 74, '2023-08-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (182, 65, 74, '2023-09-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (183, 65, 74, '2023-10-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (184, 65, 74, '2023-11-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (185, 65, 74, '2023-12-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (186, 68, 77, '2023-08-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (187, 68, 77, '2023-09-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (188, 68, 77, '2023-10-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (189, 68, 77, '2023-11-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (190, 68, 77, '2023-12-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (191, 71, 80, '2024-02-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (192, 71, 80, '2024-03-10', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (193, 72, 81, '2024-03-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (194, 75, 84, '2023-07-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (195, 75, 84, '2023-08-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (196, 75, 84, '2023-09-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (197, 75, 84, '2023-10-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (198, 75, 84, '2023-11-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (199, 75, 84, '2023-12-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (200, 76, 85, '2023-03-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (201, 76, 85, '2023-04-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (202, 76, 85, '2023-05-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (203, 76, 85, '2023-06-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (204, 76, 85, '2023-07-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (205, 76, 85, '2023-08-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (206, 76, 85, '2023-09-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (207, 76, 85, '2023-10-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (208, 76, 85, '2023-11-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (209, 76, 85, '2023-12-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (210, 77, 86, '2023-06-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (211, 77, 86, '2023-07-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (212, 77, 86, '2023-08-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (213, 77, 86, '2023-09-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (214, 77, 86, '2023-10-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (215, 77, 86, '2023-11-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (216, 77, 86, '2023-12-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (217, 80, 90, '2023-07-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (218, 80, 90, '2023-08-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (219, 80, 90, '2023-09-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (220, 80, 90, '2023-10-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (221, 80, 90, '2023-11-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (222, 80, 90, '2023-12-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (223, 84, 94, '2023-05-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (224, 84, 94, '2023-06-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (225, 84, 94, '2023-07-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (226, 84, 94, '2023-08-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (227, 84, 94, '2023-09-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (228, 84, 94, '2023-10-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (229, 84, 94, '2023-11-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (230, 84, 94, '2023-12-22', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (231, 85, 95, '2023-07-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (232, 85, 95, '2023-08-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (233, 85, 95, '2023-09-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (234, 85, 95, '2023-10-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (235, 85, 95, '2023-11-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (236, 85, 95, '2023-12-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (237, 92, 102, '2023-02-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (238, 92, 102, '2023-03-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (239, 92, 102, '2023-04-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (240, 92, 102, '2023-05-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (241, 92, 102, '2023-06-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (242, 92, 102, '2023-07-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (243, 92, 102, '2023-08-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (244, 92, 102, '2023-09-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (245, 92, 102, '2023-10-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (246, 92, 102, '2023-11-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (247, 92, 102, '2023-12-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (248, 96, 107, '2023-10-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (249, 96, 107, '2023-11-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (250, 96, 107, '2023-12-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (251, 99, 110, '2023-09-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (252, 99, 110, '2023-10-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (253, 99, 110, '2023-11-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (254, 99, 110, '2023-12-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (255, 101, 112, '2023-04-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (256, 101, 112, '2023-05-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (257, 101, 112, '2023-06-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (258, 101, 112, '2023-07-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (259, 101, 112, '2023-08-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (260, 101, 112, '2023-09-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (261, 101, 112, '2023-10-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (262, 101, 112, '2023-11-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (263, 101, 112, '2023-12-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (264, 109, 120, '2023-08-18', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (265, 109, 120, '2023-09-18', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (266, 109, 120, '2023-10-18', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (267, 109, 120, '2023-11-18', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (268, 109, 120, '2023-12-18', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (269, 110, 121, '2024-01-30', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (270, 110, 121, '2024-02-29', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (271, 112, 123, '2023-03-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (272, 112, 123, '2023-04-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (273, 112, 123, '2023-05-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (274, 112, 123, '2023-06-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (275, 112, 123, '2023-07-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (276, 112, 123, '2023-08-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (277, 112, 123, '2023-09-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (278, 112, 123, '2023-10-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (279, 112, 123, '2023-11-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (280, 112, 123, '2023-12-20', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (281, 115, 126, '2023-09-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (282, 115, 126, '2023-10-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (283, 115, 126, '2023-11-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (284, 115, 126, '2023-12-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (285, 117, 128, '2024-02-05', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (286, 117, 128, '2024-03-05', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (287, 118, 129, '2024-03-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (288, 122, 133, '2023-08-05', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (289, 122, 133, '2023-09-05', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (290, 122, 133, '2023-10-05', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (291, 122, 133, '2023-11-05', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (292, 122, 133, '2023-12-05', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (293, 125, 136, '2023-02-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (294, 125, 136, '2023-03-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (295, 125, 136, '2023-04-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (296, 125, 136, '2023-05-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (297, 125, 136, '2023-06-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (298, 125, 136, '2023-07-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (299, 125, 136, '2023-08-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (300, 125, 136, '2023-09-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (301, 125, 136, '2023-10-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (302, 125, 136, '2023-11-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (303, 125, 136, '2023-12-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (304, 127, 138, '2023-09-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (305, 127, 138, '2023-10-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (306, 127, 138, '2023-11-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (307, 127, 138, '2023-12-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (308, 132, 144, '2023-07-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (309, 132, 144, '2023-08-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (310, 132, 144, '2023-09-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (311, 132, 144, '2023-10-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (312, 132, 144, '2023-11-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (313, 132, 144, '2023-12-18', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (314, 133, 145, '2023-09-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (315, 133, 145, '2023-10-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (316, 133, 145, '2023-11-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (317, 133, 145, '2023-12-25', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (318, 135, 147, '2023-03-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (319, 135, 147, '2023-04-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (320, 135, 147, '2023-05-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (321, 135, 147, '2023-06-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (322, 135, 147, '2023-07-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (323, 135, 147, '2023-08-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (324, 135, 147, '2023-09-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (325, 135, 147, '2023-10-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (326, 135, 147, '2023-11-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (327, 135, 147, '2023-12-15', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (328, 136, 148, '2023-06-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (329, 136, 148, '2023-07-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (330, 136, 148, '2023-08-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (331, 136, 148, '2023-09-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (332, 136, 148, '2023-10-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (333, 136, 148, '2023-11-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (334, 136, 148, '2023-12-28', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (335, 140, 152, '2024-04-12', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (336, 141, 154, '2023-12-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (337, 141, 154, '2024-01-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (338, 141, 154, '2024-02-28', 299.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (339, 144, 157, '2023-06-08', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (340, 144, 157, '2023-07-08', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (341, 144, 157, '2023-08-08', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (342, 144, 157, '2023-09-08', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (343, 144, 157, '2023-10-08', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (344, 144, 157, '2023-11-08', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (345, 144, 157, '2023-12-08', 149.00, 'PayPal', 'COMPLETED');
INSERT INTO payments VALUES (346, 147, 160, '2023-11-18', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (347, 147, 160, '2023-12-18', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (348, 148, 161, '2024-01-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (349, 148, 161, '2024-02-08', 149.00, 'Credit Card', 'COMPLETED');
INSERT INTO payments VALUES (350, 148, 161, '2024-03-08', 149.00, 'Credit Card', 'COMPLETED');

-- USAGE_LOGS (250 rows) - Daily aggregated usage for selected customers
INSERT INTO usage_logs VALUES (1, 1, '2024-01-01', 8, 1250, 15, 4.2, 12);
INSERT INTO usage_logs VALUES (2, 1, '2024-01-02', 10, 1480, 18, 4.5, 15);
INSERT INTO usage_logs VALUES (3, 1, '2024-01-03', 9, 1320, 12, 4.3, 14);
INSERT INTO usage_logs VALUES (4, 1, '2024-01-04', 11, 1650, 22, 4.8, 18);
INSERT INTO usage_logs VALUES (5, 1, '2024-01-05', 8, 1180, 14, 4.2, 11);
INSERT INTO usage_logs VALUES (6, 1, '2024-01-08', 12, 1820, 25, 5.1, 20);
INSERT INTO usage_logs VALUES (7, 1, '2024-01-09', 10, 1540, 19, 4.9, 16);
INSERT INTO usage_logs VALUES (8, 1, '2024-01-10', 11, 1690, 21, 5.2, 18);
INSERT INTO usage_logs VALUES (9, 1, '2024-01-11', 9, 1380, 16, 4.6, 14);
INSERT INTO usage_logs VALUES (10, 1, '2024-01-12', 10, 1450, 18, 4.8, 15);
INSERT INTO usage_logs VALUES (11, 2, '2024-01-01', 28, 4500, 45, 18.5, 42);
INSERT INTO usage_logs VALUES (12, 2, '2024-01-02', 32, 5200, 52, 19.2, 48);
INSERT INTO usage_logs VALUES (13, 2, '2024-01-03', 30, 4800, 48, 18.8, 45);
INSERT INTO usage_logs VALUES (14, 2, '2024-01-04', 35, 5800, 58, 20.1, 52);
INSERT INTO usage_logs VALUES (15, 2, '2024-01-05', 25, 4100, 40, 17.9, 38);
INSERT INTO usage_logs VALUES (16, 2, '2024-01-08', 33, 5400, 55, 19.8, 50);
INSERT INTO usage_logs VALUES (17, 2, '2024-01-09', 31, 5100, 50, 19.5, 47);
INSERT INTO usage_logs VALUES (18, 2, '2024-01-10', 34, 5600, 56, 20.3, 51);
INSERT INTO usage_logs VALUES (19, 2, '2024-01-11', 29, 4700, 46, 18.6, 43);
INSERT INTO usage_logs VALUES (20, 2, '2024-01-12', 30, 4900, 49, 19.0, 45);
INSERT INTO usage_logs VALUES (21, 3, '2024-01-01', 120, 25000, 180, 85.2, 180);
INSERT INTO usage_logs VALUES (22, 3, '2024-01-02', 135, 28500, 195, 88.5, 195);
INSERT INTO usage_logs VALUES (23, 3, '2024-01-03', 128, 26800, 188, 86.8, 188);
INSERT INTO usage_logs VALUES (24, 3, '2024-01-04', 142, 30200, 210, 92.1, 210);
INSERT INTO usage_logs VALUES (25, 3, '2024-01-05', 115, 24200, 172, 82.5, 172);
INSERT INTO usage_logs VALUES (26, 3, '2024-01-08', 138, 29100, 200, 90.2, 200);
INSERT INTO usage_logs VALUES (27, 3, '2024-01-09', 132, 27800, 192, 88.0, 192);
INSERT INTO usage_logs VALUES (28, 3, '2024-01-10', 145, 31500, 218, 95.5, 218);
INSERT INTO usage_logs VALUES (29, 3, '2024-01-11', 125, 26200, 182, 85.8, 182);
INSERT INTO usage_logs VALUES (30, 3, '2024-01-12', 130, 27500, 190, 87.5, 190);
INSERT INTO usage_logs VALUES (31, 5, '2024-01-01', 22, 3200, 28, 12.5, 32);
INSERT INTO usage_logs VALUES (32, 5, '2024-01-02', 25, 3800, 32, 13.8, 38);
INSERT INTO usage_logs VALUES (33, 5, '2024-01-03', 23, 3500, 30, 13.2, 35);
INSERT INTO usage_logs VALUES (34, 5, '2024-01-04', 28, 4200, 38, 15.1, 42);
INSERT INTO usage_logs VALUES (35, 5, '2024-01-05', 20, 2900, 25, 11.8, 28);
INSERT INTO usage_logs VALUES (36, 5, '2024-01-08', 26, 4000, 35, 14.5, 40);
INSERT INTO usage_logs VALUES (37, 5, '2024-01-09', 24, 3650, 32, 13.9, 36);
INSERT INTO usage_logs VALUES (38, 5, '2024-01-10', 27, 4100, 36, 14.8, 41);
INSERT INTO usage_logs VALUES (39, 5, '2024-01-11', 21, 3100, 27, 12.2, 30);
INSERT INTO usage_logs VALUES (40, 5, '2024-01-12', 23, 3400, 29, 13.0, 34);
INSERT INTO usage_logs VALUES (41, 6, '2024-01-01', 3, 450, 8, 2.1, 5);
INSERT INTO usage_logs VALUES (42, 6, '2024-01-02', 4, 580, 10, 2.4, 6);
INSERT INTO usage_logs VALUES (43, 6, '2024-01-03', 3, 520, 9, 2.2, 5);
INSERT INTO usage_logs VALUES (44, 6, '2024-01-04', 4, 650, 12, 2.6, 7);
INSERT INTO usage_logs VALUES (45, 6, '2024-01-05', 2, 380, 6, 1.9, 4);
INSERT INTO usage_logs VALUES (46, 6, '2024-01-08', 4, 620, 11, 2.5, 6);
INSERT INTO usage_logs VALUES (47, 6, '2024-01-09', 3, 550, 9, 2.3, 5);
INSERT INTO usage_logs VALUES (48, 6, '2024-01-10', 4, 680, 13, 2.7, 7);
INSERT INTO usage_logs VALUES (49, 6, '2024-01-11', 3, 480, 8, 2.2, 5);
INSERT INTO usage_logs VALUES (50, 6, '2024-01-12', 3, 520, 9, 2.3, 5);
INSERT INTO usage_logs VALUES (51, 16, '2024-01-01', 72, 16500, 98, 55.2, 108);
INSERT INTO usage_logs VALUES (52, 16, '2024-01-02', 78, 18200, 110, 58.5, 118);
INSERT INTO usage_logs VALUES (53, 16, '2024-01-03', 75, 17500, 105, 56.8, 112);
INSERT INTO usage_logs VALUES (54, 16, '2024-01-04', 85, 20500, 125, 62.5, 130);
INSERT INTO usage_logs VALUES (55, 16, '2024-01-05', 65, 15200, 90, 52.1, 98);
INSERT INTO usage_logs VALUES (56, 16, '2024-01-08', 82, 19800, 118, 60.8, 125);
INSERT INTO usage_logs VALUES (57, 16, '2024-01-09', 76, 17800, 108, 57.5, 115);
INSERT INTO usage_logs VALUES (58, 16, '2024-01-10', 88, 21200, 130, 65.2, 135);
INSERT INTO usage_logs VALUES (59, 16, '2024-01-11', 68, 16000, 95, 54.2, 102);
INSERT INTO usage_logs VALUES (60, 16, '2024-01-12', 74, 17200, 102, 56.5, 110);
INSERT INTO usage_logs VALUES (61, 47, '2024-01-01', 155, 36000, 210, 115.5, 235);
INSERT INTO usage_logs VALUES (62, 47, '2024-01-02', 168, 40000, 228, 122.8, 255);
INSERT INTO usage_logs VALUES (63, 47, '2024-01-03', 160, 38200, 218, 118.5, 245);
INSERT INTO usage_logs VALUES (64, 47, '2024-01-04', 178, 43500, 245, 130.2, 272);
INSERT INTO usage_logs VALUES (65, 47, '2024-01-05', 145, 34500, 195, 110.2, 218);
INSERT INTO usage_logs VALUES (66, 47, '2024-01-08', 172, 42000, 238, 126.5, 262);
INSERT INTO usage_logs VALUES (67, 47, '2024-01-09', 165, 39500, 225, 120.8, 250);
INSERT INTO usage_logs VALUES (68, 47, '2024-01-10', 182, 45000, 258, 135.5, 280);
INSERT INTO usage_logs VALUES (69, 47, '2024-01-11', 150, 36500, 205, 112.5, 228);
INSERT INTO usage_logs VALUES (70, 47, '2024-01-12', 162, 39000, 220, 118.0, 245);
INSERT INTO usage_logs VALUES (71, 48, '2024-01-01', 185, 42500, 255, 135.2, 280);
INSERT INTO usage_logs VALUES (72, 48, '2024-01-02', 198, 47000, 275, 142.5, 305);
INSERT INTO usage_logs VALUES (73, 48, '2024-01-03', 190, 44800, 265, 138.8, 292);
INSERT INTO usage_logs VALUES (74, 48, '2024-01-04', 215, 52000, 295, 152.1, 330);
INSERT INTO usage_logs VALUES (75, 48, '2024-01-05', 172, 40500, 240, 128.5, 262);
INSERT INTO usage_logs VALUES (76, 48, '2024-01-08', 205, 49500, 285, 148.5, 318);
INSERT INTO usage_logs VALUES (77, 48, '2024-01-09', 195, 46500, 270, 140.8, 298);
INSERT INTO usage_logs VALUES (78, 48, '2024-01-10', 220, 54000, 305, 158.2, 342);
INSERT INTO usage_logs VALUES (79, 48, '2024-01-11', 178, 42000, 250, 132.5, 272);
INSERT INTO usage_logs VALUES (80, 48, '2024-01-12', 188, 45000, 262, 136.5, 288);
INSERT INTO usage_logs VALUES (81, 78, '2024-01-01', 165, 38500, 220, 120.5, 250);
INSERT INTO usage_logs VALUES (82, 78, '2024-01-02', 180, 42500, 245, 128.2, 275);
INSERT INTO usage_logs VALUES (83, 78, '2024-01-03', 172, 40500, 235, 124.5, 262);
INSERT INTO usage_logs VALUES (84, 78, '2024-01-04', 192, 45800, 265, 135.8, 295);
INSERT INTO usage_logs VALUES (85, 78, '2024-01-05', 155, 36200, 205, 115.2, 235);
INSERT INTO usage_logs VALUES (86, 78, '2024-01-08', 185, 44000, 255, 132.5, 285);
INSERT INTO usage_logs VALUES (87, 78, '2024-01-09', 175, 41500, 240, 126.8, 268);
INSERT INTO usage_logs VALUES (88, 78, '2024-01-10', 198, 47500, 275, 140.2, 305);
INSERT INTO usage_logs VALUES (89, 78, '2024-01-11', 160, 38000, 215, 118.5, 245);
INSERT INTO usage_logs VALUES (90, 78, '2024-01-12', 170, 40000, 230, 122.5, 258);
INSERT INTO usage_logs VALUES (91, 98, '2024-01-01', 150, 35000, 200, 110.5, 228);
INSERT INTO usage_logs VALUES (92, 98, '2024-01-02', 162, 38500, 220, 118.2, 248);
INSERT INTO usage_logs VALUES (93, 98, '2024-01-03', 155, 36800, 210, 114.5, 238);
INSERT INTO usage_logs VALUES (94, 98, '2024-01-04', 175, 42500, 242, 125.8, 268);
INSERT INTO usage_logs VALUES (95, 98, '2024-01-05', 140, 32800, 185, 105.2, 212);
INSERT INTO usage_logs VALUES (96, 98, '2024-01-08', 168, 40200, 232, 122.5, 258);
INSERT INTO usage_logs VALUES (97, 98, '2024-01-09', 158, 37800, 215, 116.8, 242);
INSERT INTO usage_logs VALUES (98, 98, '2024-01-10', 180, 44000, 255, 130.2, 278);
INSERT INTO usage_logs VALUES (99, 98, '2024-01-11', 145, 34500, 195, 108.5, 222);
INSERT INTO usage_logs VALUES (100, 98, '2024-01-12', 152, 36200, 205, 112.5, 232);
INSERT INTO usage_logs VALUES (101, 121, '2024-01-01', 68, 15200, 95, 52.5, 102);
INSERT INTO usage_logs VALUES (102, 121, '2024-01-02', 75, 17500, 108, 56.8, 115);
INSERT INTO usage_logs VALUES (103, 121, '2024-01-03', 72, 16800, 102, 55.2, 110);
INSERT INTO usage_logs VALUES (104, 121, '2024-01-04', 80, 19200, 115, 60.5, 122);
INSERT INTO usage_logs VALUES (105, 121, '2024-01-05', 62, 14500, 88, 50.2, 95);
INSERT INTO usage_logs VALUES (106, 121, '2024-01-08', 78, 18500, 112, 58.8, 118);
INSERT INTO usage_logs VALUES (107, 121, '2024-01-09', 74, 17200, 105, 56.5, 112);
INSERT INTO usage_logs VALUES (108, 121, '2024-01-10', 82, 19800, 120, 62.1, 125);
INSERT INTO usage_logs VALUES (109, 121, '2024-01-11', 65, 15800, 92, 53.5, 98);
INSERT INTO usage_logs VALUES (110, 121, '2024-01-12', 70, 16500, 100, 55.0, 105);
INSERT INTO usage_logs VALUES (111, 29, '2024-01-01', 42, 7500, 58, 32.5, 62);
INSERT INTO usage_logs VALUES (112, 29, '2024-01-02', 48, 8500, 68, 36.2, 72);
INSERT INTO usage_logs VALUES (113, 29, '2024-01-03', 45, 8000, 62, 34.5, 68);
INSERT INTO usage_logs VALUES (114, 29, '2024-01-04', 52, 9500, 75, 40.1, 78);
INSERT INTO usage_logs VALUES (115, 29, '2024-01-05', 38, 6800, 52, 30.2, 55);
INSERT INTO usage_logs VALUES (116, 29, '2024-01-08', 50, 9000, 72, 38.5, 75);
INSERT INTO usage_logs VALUES (117, 29, '2024-01-09', 46, 8200, 65, 35.5, 70);
INSERT INTO usage_logs VALUES (118, 29, '2024-01-10', 55, 10000, 80, 42.2, 82);
INSERT INTO usage_logs VALUES (119, 29, '2024-01-11', 40, 7200, 55, 32.0, 60);
INSERT INTO usage_logs VALUES (120, 29, '2024-01-12', 44, 7800, 60, 34.0, 65);
INSERT INTO usage_logs VALUES (121, 38, '2024-01-18', 38, 6500, 48, 28.5, 55);
INSERT INTO usage_logs VALUES (122, 38, '2024-01-19', 42, 7200, 55, 31.2, 62);
INSERT INTO usage_logs VALUES (123, 38, '2024-01-22', 40, 6900, 52, 30.0, 58);
INSERT INTO usage_logs VALUES (124, 38, '2024-01-23', 45, 7800, 60, 33.5, 68);
INSERT INTO usage_logs VALUES (125, 38, '2024-01-24', 35, 6000, 45, 27.2, 52);
INSERT INTO usage_logs VALUES (126, 38, '2024-01-25', 43, 7500, 58, 32.5, 65);
INSERT INTO usage_logs VALUES (127, 38, '2024-01-26', 39, 6700, 50, 29.5, 58);
INSERT INTO usage_logs VALUES (128, 38, '2024-01-29', 46, 8000, 62, 34.8, 70);
INSERT INTO usage_logs VALUES (129, 38, '2024-01-30', 36, 6200, 46, 28.0, 53);
INSERT INTO usage_logs VALUES (130, 38, '2024-01-31', 40, 6800, 52, 30.5, 60);
INSERT INTO usage_logs VALUES (131, 17, '2024-01-01', 3, 420, 6, 1.8, 4);
INSERT INTO usage_logs VALUES (132, 17, '2024-01-02', 4, 550, 8, 2.1, 5);
INSERT INTO usage_logs VALUES (133, 17, '2024-01-03', 3, 480, 7, 1.9, 4);
INSERT INTO usage_logs VALUES (134, 17, '2024-01-04', 4, 620, 10, 2.4, 6);
INSERT INTO usage_logs VALUES (135, 17, '2024-01-05', 2, 350, 5, 1.5, 3);
INSERT INTO usage_logs VALUES (136, 17, '2024-01-08', 4, 580, 9, 2.2, 5);
INSERT INTO usage_logs VALUES (137, 17, '2024-01-09', 3, 500, 7, 2.0, 4);
INSERT INTO usage_logs VALUES (138, 17, '2024-01-10', 4, 650, 11, 2.5, 6);
INSERT INTO usage_logs VALUES (139, 17, '2024-01-11', 3, 420, 6, 1.8, 4);
INSERT INTO usage_logs VALUES (140, 17, '2024-01-12', 3, 480, 7, 2.0, 5);
INSERT INTO usage_logs VALUES (141, 25, '2024-01-01', 22, 3800, 28, 14.5, 32);
INSERT INTO usage_logs VALUES (142, 25, '2024-01-02', 25, 4200, 32, 16.2, 38);
INSERT INTO usage_logs VALUES (143, 25, '2024-01-03', 23, 4000, 30, 15.5, 35);
INSERT INTO usage_logs VALUES (144, 25, '2024-01-04', 28, 4800, 38, 18.1, 42);
INSERT INTO usage_logs VALUES (145, 25, '2024-01-05', 18, 3200, 24, 12.8, 28);
INSERT INTO usage_logs VALUES (146, 25, '2024-01-08', 26, 4500, 35, 17.5, 40);
INSERT INTO usage_logs VALUES (147, 25, '2024-01-09', 24, 4200, 32, 16.0, 36);
INSERT INTO usage_logs VALUES (148, 25, '2024-01-10', 28, 4900, 40, 18.8, 44);
INSERT INTO usage_logs VALUES (149, 25, '2024-01-11', 20, 3500, 26, 14.2, 30);
INSERT INTO usage_logs VALUES (150, 25, '2024-01-12', 22, 3800, 28, 15.0, 33);
INSERT INTO usage_logs VALUES (151, 44, '2024-01-01', 62, 14200, 88, 48.5, 92);
INSERT INTO usage_logs VALUES (152, 44, '2024-01-02', 68, 15800, 98, 52.2, 105);
INSERT INTO usage_logs VALUES (153, 44, '2024-01-03', 65, 15000, 92, 50.5, 98);
INSERT INTO usage_logs VALUES (154, 44, '2024-01-04', 72, 17200, 105, 55.8, 112);
INSERT INTO usage_logs VALUES (155, 44, '2024-01-05', 58, 13500, 82, 46.2, 88);
INSERT INTO usage_logs VALUES (156, 44, '2024-01-08', 70, 16500, 102, 54.5, 108);
INSERT INTO usage_logs VALUES (157, 44, '2024-01-09', 66, 15500, 95, 51.8, 102);
INSERT INTO usage_logs VALUES (158, 44, '2024-01-10', 75, 18000, 110, 58.2, 118);
INSERT INTO usage_logs VALUES (159, 44, '2024-01-11', 60, 14000, 85, 48.0, 92);
INSERT INTO usage_logs VALUES (160, 44, '2024-01-12', 64, 15200, 90, 50.0, 98);
INSERT INTO usage_logs VALUES (161, 53, '2024-01-01', 75, 17500, 108, 58.5, 115);
INSERT INTO usage_logs VALUES (162, 53, '2024-01-02', 82, 19200, 118, 62.8, 125);
INSERT INTO usage_logs VALUES (163, 53, '2024-01-03', 78, 18500, 112, 60.5, 120);
INSERT INTO usage_logs VALUES (164, 53, '2024-01-04', 88, 21000, 128, 68.2, 135);
INSERT INTO usage_logs VALUES (165, 53, '2024-01-05', 70, 16500, 100, 55.2, 108);
INSERT INTO usage_logs VALUES (166, 53, '2024-01-08', 85, 20200, 122, 65.5, 130);
INSERT INTO usage_logs VALUES (167, 53, '2024-01-09', 80, 19000, 115, 62.0, 122);
INSERT INTO usage_logs VALUES (168, 53, '2024-01-10', 92, 22000, 135, 72.2, 142);
INSERT INTO usage_logs VALUES (169, 53, '2024-01-11', 72, 17000, 105, 57.5, 112);
INSERT INTO usage_logs VALUES (170, 53, '2024-01-12', 78, 18500, 112, 60.0, 118);
INSERT INTO usage_logs VALUES (171, 67, '2024-01-01', 138, 32000, 188, 102.5, 210);
INSERT INTO usage_logs VALUES (172, 67, '2024-01-02', 150, 35500, 205, 110.2, 228);
INSERT INTO usage_logs VALUES (173, 67, '2024-01-03', 142, 33800, 195, 105.5, 218);
INSERT INTO usage_logs VALUES (174, 67, '2024-01-04', 158, 38500, 222, 118.8, 245);
INSERT INTO usage_logs VALUES (175, 67, '2024-01-05', 128, 30200, 175, 98.2, 195);
INSERT INTO usage_logs VALUES (176, 67, '2024-01-08', 155, 37000, 215, 115.5, 238);
INSERT INTO usage_logs VALUES (177, 67, '2024-01-09', 148, 35000, 202, 108.8, 225);
INSERT INTO usage_logs VALUES (178, 67, '2024-01-10', 165, 40000, 235, 125.2, 258);
INSERT INTO usage_logs VALUES (179, 67, '2024-01-11', 135, 32500, 185, 100.5, 205);
INSERT INTO usage_logs VALUES (180, 67, '2024-01-12', 145, 34500, 198, 106.0, 218);
INSERT INTO usage_logs VALUES (181, 82, '2024-01-01', 145, 34000, 195, 108.5, 222);
INSERT INTO usage_logs VALUES (182, 82, '2024-01-02', 158, 37500, 212, 116.2, 242);
INSERT INTO usage_logs VALUES (183, 82, '2024-01-03', 150, 35800, 202, 112.5, 232);
INSERT INTO usage_logs VALUES (184, 82, '2024-01-04', 168, 40500, 230, 122.8, 260);
INSERT INTO usage_logs VALUES (185, 82, '2024-01-05', 138, 32500, 182, 102.2, 208);
INSERT INTO usage_logs VALUES (186, 82, '2024-01-08', 162, 38800, 220, 118.5, 250);
INSERT INTO usage_logs VALUES (187, 82, '2024-01-09', 155, 37000, 210, 114.8, 238);
INSERT INTO usage_logs VALUES (188, 82, '2024-01-10', 172, 42000, 242, 128.2, 268);
INSERT INTO usage_logs VALUES (189, 82, '2024-01-11', 142, 34000, 192, 106.5, 218);
INSERT INTO usage_logs VALUES (190, 82, '2024-01-12', 152, 36500, 205, 112.0, 232);
INSERT INTO usage_logs VALUES (191, 104, '2024-01-01', 162, 38000, 218, 122.5, 248);
INSERT INTO usage_logs VALUES (192, 104, '2024-01-02', 175, 42000, 238, 132.2, 270);
INSERT INTO usage_logs VALUES (193, 104, '2024-01-03', 168, 40200, 228, 126.5, 258);
INSERT INTO usage_logs VALUES (194, 104, '2024-01-04', 188, 46000, 260, 142.8, 292);
INSERT INTO usage_logs VALUES (195, 104, '2024-01-05', 152, 36200, 205, 115.2, 232);
INSERT INTO usage_logs VALUES (196, 104, '2024-01-08', 182, 44000, 252, 138.5, 280);
INSERT INTO usage_logs VALUES (197, 104, '2024-01-09', 172, 41500, 240, 130.8, 265);
INSERT INTO usage_logs VALUES (198, 104, '2024-01-10', 195, 48000, 275, 150.2, 302);
INSERT INTO usage_logs VALUES (199, 104, '2024-01-11', 158, 38000, 215, 120.5, 242);
INSERT INTO usage_logs VALUES (200, 104, '2024-01-12', 168, 40500, 232, 128.0, 258);
INSERT INTO usage_logs VALUES (201, 15, '2024-01-01', 10, 1800, 15, 8.5, 14);
INSERT INTO usage_logs VALUES (202, 15, '2024-01-02', 9, 1650, 13, 8.2, 12);
INSERT INTO usage_logs VALUES (203, 15, '2024-01-03', 8, 1500, 12, 7.8, 11);
INSERT INTO usage_logs VALUES (204, 15, '2024-01-04', 7, 1350, 10, 7.5, 10);
INSERT INTO usage_logs VALUES (205, 15, '2024-01-05', 6, 1200, 9, 7.2, 8);
INSERT INTO usage_logs VALUES (206, 15, '2024-01-08', 5, 1050, 8, 6.8, 7);
INSERT INTO usage_logs VALUES (207, 15, '2024-01-09', 5, 980, 7, 6.5, 6);
INSERT INTO usage_logs VALUES (208, 15, '2024-01-10', 4, 850, 6, 6.2, 5);
INSERT INTO usage_logs VALUES (209, 15, '2024-01-11', 3, 720, 5, 5.8, 4);
INSERT INTO usage_logs VALUES (210, 15, '2024-01-12', 3, 650, 4, 5.5, 3);
INSERT INTO usage_logs VALUES (211, 23, '2024-01-01', 3, 480, 5, 1.5, 4);
INSERT INTO usage_logs VALUES (212, 23, '2024-01-02', 2, 420, 4, 1.4, 3);
INSERT INTO usage_logs VALUES (213, 23, '2024-01-03', 2, 380, 4, 1.3, 3);
INSERT INTO usage_logs VALUES (214, 23, '2024-01-04', 2, 350, 3, 1.2, 2);
INSERT INTO usage_logs VALUES (215, 23, '2024-01-05', 1, 280, 2, 1.1, 2);
INSERT INTO usage_logs VALUES (216, 23, '2024-01-08', 1, 250, 2, 1.0, 1);
INSERT INTO usage_logs VALUES (217, 23, '2024-01-09', 1, 220, 2, 0.9, 1);
INSERT INTO usage_logs VALUES (218, 23, '2024-01-10', 1, 180, 1, 0.8, 1);
INSERT INTO usage_logs VALUES (219, 23, '2024-01-11', 0, 120, 1, 0.7, 0);
INSERT INTO usage_logs VALUES (220, 23, '2024-01-12', 0, 80, 0, 0.6, 0);
INSERT INTO usage_logs VALUES (221, 34, '2024-01-01', 6, 950, 10, 4.5, 8);
INSERT INTO usage_logs VALUES (222, 34, '2024-01-02', 7, 1100, 12, 5.0, 9);
INSERT INTO usage_logs VALUES (223, 34, '2024-01-03', 8, 1280, 14, 5.5, 11);
INSERT INTO usage_logs VALUES (224, 34, '2024-01-04', 9, 1450, 16, 6.2, 12);
INSERT INTO usage_logs VALUES (225, 34, '2024-01-05', 9, 1520, 17, 6.5, 13);
INSERT INTO usage_logs VALUES (226, 34, '2024-01-08', 10, 1720, 19, 7.2, 15);
INSERT INTO usage_logs VALUES (227, 34, '2024-01-09', 11, 1880, 21, 7.8, 16);
INSERT INTO usage_logs VALUES (228, 34, '2024-01-10', 12, 2050, 24, 8.5, 18);
INSERT INTO usage_logs VALUES (229, 34, '2024-01-11', 12, 2150, 25, 9.0, 19);
INSERT INTO usage_logs VALUES (230, 34, '2024-01-12', 14, 2380, 28, 9.8, 21);
INSERT INTO usage_logs VALUES (231, 7, '2024-01-01', 35, 5800, 42, 22.5, 52);
INSERT INTO usage_logs VALUES (232, 7, '2024-01-02', 38, 6500, 48, 24.2, 58);
INSERT INTO usage_logs VALUES (233, 7, '2024-01-03', 36, 6200, 45, 23.5, 55);
INSERT INTO usage_logs VALUES (234, 7, '2024-01-04', 42, 7200, 55, 26.8, 65);
INSERT INTO usage_logs VALUES (235, 7, '2024-01-05', 30, 5200, 38, 20.5, 45);
INSERT INTO usage_logs VALUES (236, 7, '2024-01-08', 40, 6900, 52, 25.5, 62);
INSERT INTO usage_logs VALUES (237, 7, '2024-01-09', 37, 6400, 47, 24.0, 57);
INSERT INTO usage_logs VALUES (238, 7, '2024-01-10', 43, 7500, 58, 27.5, 68);
INSERT INTO usage_logs VALUES (239, 7, '2024-01-11', 32, 5500, 40, 21.8, 48);
INSERT INTO usage_logs VALUES (240, 7, '2024-01-12', 35, 6000, 44, 22.8, 53);
INSERT INTO usage_logs VALUES (241, 76, '2024-01-01', 38, 6200, 55, 28.5, 58);
INSERT INTO usage_logs VALUES (242, 76, '2024-01-02', 42, 7100, 62, 30.2, 65);
INSERT INTO usage_logs VALUES (243, 76, '2024-01-03', 40, 6800, 58, 29.5, 62);
INSERT INTO usage_logs VALUES (244, 76, '2024-01-04', 45, 7800, 68, 32.1, 70);
INSERT INTO usage_logs VALUES (245, 76, '2024-01-05', 35, 5800, 50, 27.2, 52);
INSERT INTO usage_logs VALUES (246, 76, '2024-01-08', 44, 7500, 65, 31.5, 68);
INSERT INTO usage_logs VALUES (247, 76, '2024-01-09', 41, 7000, 60, 30.0, 63);
INSERT INTO usage_logs VALUES (248, 76, '2024-01-10', 46, 8000, 70, 33.2, 72);
INSERT INTO usage_logs VALUES (249, 76, '2024-01-11', 37, 6400, 54, 28.8, 56);
INSERT INTO usage_logs VALUES (250, 76, '2024-01-12', 40, 6900, 59, 29.8, 61);

-- SUPPORT_TICKETS (150 rows) - Various support interactions
INSERT INTO support_tickets VALUES (1, 1, 1, '2023-01-10', '2023-01-10', 'MEDIUM', 'Technical', 5, 2.5);
INSERT INTO support_tickets VALUES (2, 2, 2, '2023-01-15', '2023-01-16', 'HIGH', 'Integration', 4, 18.0);
INSERT INTO support_tickets VALUES (3, 3, 4, '2023-01-18', '2023-01-18', 'CRITICAL', 'Performance', 5, 4.0);
INSERT INTO support_tickets VALUES (4, 1, 1, '2023-02-05', '2023-02-05', 'LOW', 'Billing', 5, 1.0);
INSERT INTO support_tickets VALUES (5, 5, 2, '2023-02-12', '2023-02-13', 'MEDIUM', 'Technical', 4, 12.5);
INSERT INTO support_tickets VALUES (6, 6, 3, '2023-02-20', '2023-02-20', 'LOW', 'General', 5, 0.5);
INSERT INTO support_tickets VALUES (7, 7, 4, '2023-02-25', '2023-02-26', 'HIGH', 'Integration', 3, 22.0);
INSERT INTO support_tickets VALUES (8, 3, 7, '2023-03-01', '2023-03-01', 'CRITICAL', 'Security', 5, 3.0);
INSERT INTO support_tickets VALUES (9, 9, 1, '2023-03-08', '2023-03-08', 'LOW', 'General', 4, 1.5);
INSERT INTO support_tickets VALUES (10, 10, 2, '2023-03-15', '2023-03-16', 'MEDIUM', 'Technical', 5, 8.0);
INSERT INTO support_tickets VALUES (11, 11, 4, '2023-03-22', '2023-03-22', 'HIGH', 'Performance', 4, 6.5);
INSERT INTO support_tickets VALUES (12, 13, 5, '2023-03-28', '2023-03-29', 'MEDIUM', 'Integration', 5, 15.0);
INSERT INTO support_tickets VALUES (13, 78, 7, '2023-04-02', '2023-04-02', 'CRITICAL', 'Security', 5, 2.0);
INSERT INTO support_tickets VALUES (14, 2, 1, '2023-04-10', '2023-04-10', 'LOW', 'Billing', 5, 0.5);
INSERT INTO support_tickets VALUES (15, 17, 2, '2023-04-15', '2023-04-16', 'MEDIUM', 'Technical', 4, 10.0);
INSERT INTO support_tickets VALUES (16, 18, 4, '2023-04-22', '2023-04-22', 'HIGH', 'Performance', 5, 5.0);
INSERT INTO support_tickets VALUES (17, 98, 7, '2023-04-28', '2023-04-28', 'CRITICAL', 'Security', 5, 1.5);
INSERT INTO support_tickets VALUES (18, 20, 3, '2023-05-05', '2023-05-06', 'LOW', 'General', 4, 14.0);
INSERT INTO support_tickets VALUES (19, 21, 4, '2023-05-12', '2023-05-12', 'HIGH', 'Integration', 5, 7.5);
INSERT INTO support_tickets VALUES (20, 22, 1, '2023-05-18', '2023-05-18', 'MEDIUM', 'Technical', 5, 3.0);
INSERT INTO support_tickets VALUES (21, 121, 5, '2023-05-25', '2023-05-26', 'HIGH', 'Performance', 4, 16.0);
INSERT INTO support_tickets VALUES (22, 25, 2, '2023-06-01', '2023-06-01', 'MEDIUM', 'Technical', 5, 4.5);
INSERT INTO support_tickets VALUES (23, 26, 4, '2023-06-08', '2023-06-08', 'LOW', 'General', 5, 1.0);
INSERT INTO support_tickets VALUES (24, 27, 1, '2023-06-15', '2023-06-15', 'LOW', 'Billing', 4, 2.0);
INSERT INTO support_tickets VALUES (25, 29, 3, '2023-06-22', '2023-06-23', 'MEDIUM', 'Technical', 5, 11.0);
INSERT INTO support_tickets VALUES (26, 30, 5, '2023-06-28', '2023-06-28', 'HIGH', 'Integration', 4, 8.0);
INSERT INTO support_tickets VALUES (27, 31, 7, '2023-07-05', '2023-07-05', 'CRITICAL', 'Security', 5, 2.5);
INSERT INTO support_tickets VALUES (28, 32, 2, '2023-07-12', '2023-07-13', 'MEDIUM', 'Technical', 5, 9.5);
INSERT INTO support_tickets VALUES (29, 33, 4, '2023-07-18', '2023-07-18', 'HIGH', 'Performance', 4, 6.0);
INSERT INTO support_tickets VALUES (30, 1, 1, '2023-07-25', '2023-07-25', 'LOW', 'General', 5, 1.0);
INSERT INTO support_tickets VALUES (31, 37, 3, '2023-08-01', '2023-08-02', 'MEDIUM', 'Technical', 4, 13.5);
INSERT INTO support_tickets VALUES (32, 38, 5, '2023-08-08', '2023-08-08', 'HIGH', 'Integration', 5, 5.5);
INSERT INTO support_tickets VALUES (33, 39, 4, '2023-08-15', '2023-08-15', 'HIGH', 'Performance', 5, 4.0);
INSERT INTO support_tickets VALUES (34, 16, 7, '2023-08-22', '2023-08-22', 'CRITICAL', 'Security', 5, 3.5);
INSERT INTO support_tickets VALUES (35, 42, 1, '2023-08-28', '2023-08-28', 'LOW', 'General', 4, 2.0);
INSERT INTO support_tickets VALUES (36, 43, 2, '2023-09-05', '2023-09-05', 'LOW', 'Billing', 5, 0.5);
INSERT INTO support_tickets VALUES (37, 44, 4, '2023-09-12', '2023-09-13', 'MEDIUM', 'Technical', 5, 10.5);
INSERT INTO support_tickets VALUES (38, 46, 5, '2023-09-18', '2023-09-18', 'HIGH', 'Integration', 4, 7.0);
INSERT INTO support_tickets VALUES (39, 47, 1, '2023-09-25', '2023-09-25', 'LOW', 'General', 5, 1.5);
INSERT INTO support_tickets VALUES (40, 49, 2, '2023-10-02', '2023-10-03', 'MEDIUM', 'Technical', 4, 12.0);
INSERT INTO support_tickets VALUES (41, 50, 4, '2023-10-08', '2023-10-08', 'HIGH', 'Performance', 5, 5.0);
INSERT INTO support_tickets VALUES (42, 3, 7, '2023-10-15', '2023-10-15', 'CRITICAL', 'Security', 5, 2.0);
INSERT INTO support_tickets VALUES (43, 51, 3, '2023-10-22', '2023-10-23', 'LOW', 'General', 4, 14.5);
INSERT INTO support_tickets VALUES (44, 52, 5, '2023-10-28', '2023-10-28', 'MEDIUM', 'Technical', 5, 4.5);
INSERT INTO support_tickets VALUES (45, 53, 4, '2023-11-05', '2023-11-05', 'HIGH', 'Integration', 5, 6.5);
INSERT INTO support_tickets VALUES (46, 54, 1, '2023-11-12', '2023-11-12', 'LOW', 'Billing', 5, 1.0);
INSERT INTO support_tickets VALUES (47, 55, 2, '2023-11-18', '2023-11-19', 'MEDIUM', 'Technical', 4, 11.5);
INSERT INTO support_tickets VALUES (48, 141, 4, '2023-11-25', '2023-11-25', 'HIGH', 'Performance', 5, 4.0);
INSERT INTO support_tickets VALUES (49, 142, 7, '2023-12-02', '2023-12-02', 'CRITICAL', 'Security', 5, 3.0);
INSERT INTO support_tickets VALUES (50, 58, 3, '2023-12-08', '2023-12-09', 'LOW', 'General', 4, 15.0);
INSERT INTO support_tickets VALUES (51, 59, 5, '2023-12-15', '2023-12-15', 'MEDIUM', 'Technical', 5, 3.5);
INSERT INTO support_tickets VALUES (52, 61, 1, '2023-12-22', '2023-12-22', 'LOW', 'General', 5, 1.0);
INSERT INTO support_tickets VALUES (53, 62, 2, '2023-12-28', '2023-12-29', 'MEDIUM', 'Integration', 4, 16.5);
INSERT INTO support_tickets VALUES (54, 64, 4, '2024-01-05', '2024-01-05', 'HIGH', 'Technical', 5, 5.5);
INSERT INTO support_tickets VALUES (55, 65, 5, '2024-01-12', '2024-01-12', 'MEDIUM', 'Performance', 5, 4.0);
INSERT INTO support_tickets VALUES (56, 66, 1, '2024-01-18', '2024-01-18', 'LOW', 'Billing', 4, 2.0);
INSERT INTO support_tickets VALUES (57, 67, 4, '2024-01-25', '2024-01-25', 'HIGH', 'Integration', 5, 7.5);
INSERT INTO support_tickets VALUES (58, 68, 2, '2024-02-01', '2024-02-02', 'MEDIUM', 'Technical', 4, 13.0);
INSERT INTO support_tickets VALUES (59, 69, 3, '2024-02-08', '2024-02-08', 'LOW', 'General', 5, 1.5);
INSERT INTO support_tickets VALUES (60, 70, 5, '2024-02-15', '2024-02-16', 'MEDIUM', 'Technical', 5, 10.0);
INSERT INTO support_tickets VALUES (61, 4, 1, '2023-05-10', '2023-05-11', 'HIGH', 'Technical', 2, 28.0);
INSERT INTO support_tickets VALUES (62, 4, 5, '2023-06-15', '2023-06-18', 'CRITICAL', 'Performance', 1, 72.0);
INSERT INTO support_tickets VALUES (63, 4, 7, '2023-07-20', '2023-07-22', 'HIGH', 'Integration', 2, 48.0);
INSERT INTO support_tickets VALUES (64, 8, 2, '2023-04-05', '2023-04-07', 'HIGH', 'Technical', 2, 42.0);
INSERT INTO support_tickets VALUES (65, 8, 4, '2023-06-10', '2023-06-13', 'CRITICAL', 'Performance', 1, 68.0);
INSERT INTO support_tickets VALUES (66, 8, 8, '2023-08-15', '2023-08-17', 'HIGH', 'Integration', 3, 36.0);
INSERT INTO support_tickets VALUES (67, 64, 3, '2023-01-20', '2023-01-22', 'MEDIUM', 'Technical', 2, 38.0);
INSERT INTO support_tickets VALUES (68, 64, 5, '2023-02-15', '2023-02-16', 'HIGH', 'Performance', 3, 24.0);
INSERT INTO support_tickets VALUES (69, 79, 1, '2023-01-10', '2023-01-11', 'MEDIUM', 'Technical', 3, 18.0);
INSERT INTO support_tickets VALUES (70, 79, 4, '2023-02-20', '2023-02-22', 'HIGH', 'Integration', 2, 45.0);
INSERT INTO support_tickets VALUES (71, 124, 2, '2023-02-10', '2023-02-12', 'HIGH', 'Technical', 2, 40.0);
INSERT INTO support_tickets VALUES (72, 124, 5, '2023-04-15', '2023-04-17', 'CRITICAL', 'Performance', 2, 52.0);
INSERT INTO support_tickets VALUES (73, 134, 3, '2023-01-15', '2023-01-17', 'MEDIUM', 'Technical', 3, 35.0);
INSERT INTO support_tickets VALUES (74, 134, 4, '2023-03-20', '2023-03-22', 'HIGH', 'Integration', 2, 42.0);
INSERT INTO support_tickets VALUES (75, 15, 1, '2023-08-05', '2023-08-08', 'HIGH', 'Technical', 2, 65.0);
INSERT INTO support_tickets VALUES (76, 15, 5, '2023-10-15', '2023-10-18', 'CRITICAL', 'Performance', 1, 70.0);
INSERT INTO support_tickets VALUES (77, 15, 8, '2023-12-20', '2023-12-23', 'HIGH', 'Integration', 2, 55.0);
INSERT INTO support_tickets VALUES (78, 20, 2, '2023-07-10', '2023-07-12', 'HIGH', 'Technical', 2, 38.0);
INSERT INTO support_tickets VALUES (79, 20, 4, '2023-09-15', '2023-09-17', 'HIGH', 'Performance', 3, 32.0);
INSERT INTO support_tickets VALUES (80, 23, 3, '2023-08-20', '2023-08-23', 'HIGH', 'Technical', 2, 58.0);
INSERT INTO support_tickets VALUES (81, 23, 5, '2023-10-25', '2023-10-28', 'CRITICAL', 'Integration', 1, 72.0);
INSERT INTO support_tickets VALUES (82, 145, 1, '2023-10-10', '2023-10-13', 'HIGH', 'Technical', 2, 62.0);
INSERT INTO support_tickets VALUES (83, 145, 4, '2023-12-15', '2023-12-18', 'CRITICAL', 'Performance', 2, 68.0);
INSERT INTO support_tickets VALUES (84, 71, 6, '2023-12-05', '2023-12-06', 'MEDIUM', 'Technical', 4, 16.0);
INSERT INTO support_tickets VALUES (85, 72, 9, '2024-01-10', '2024-01-10', 'LOW', 'General', 5, 2.0);
INSERT INTO support_tickets VALUES (86, 73, 10, '2024-01-15', '2024-01-16', 'MEDIUM', 'Technical', 4, 14.0);
INSERT INTO support_tickets VALUES (87, 74, 6, '2024-01-22', '2024-01-22', 'LOW', 'Billing', 5, 1.0);
INSERT INTO support_tickets VALUES (88, 75, 9, '2024-01-28', '2024-01-29', 'MEDIUM', 'Technical', 5, 12.0);
INSERT INTO support_tickets VALUES (89, 76, 10, '2024-02-05', '2024-02-05', 'HIGH', 'Integration', 4, 8.0);
INSERT INTO support_tickets VALUES (90, 77, 6, '2024-02-12', '2024-02-12', 'LOW', 'General', 5, 1.5);
INSERT INTO support_tickets VALUES (91, 80, 9, '2024-02-20', '2024-02-21', 'MEDIUM', 'Technical', 5, 11.0);
INSERT INTO support_tickets VALUES (92, 81, 10, '2024-02-28', '2024-02-28', 'HIGH', 'Performance', 4, 6.5);
INSERT INTO support_tickets VALUES (93, 82, 6, '2024-03-10', '2024-03-10', 'LOW', 'Billing', 5, 1.0);
INSERT INTO support_tickets VALUES (94, 121, 8, '2024-03-18', '2024-03-18', 'CRITICAL', 'Security', 5, 3.0);
INSERT INTO support_tickets VALUES (95, 16, 7, '2024-03-25', '2024-03-25', 'CRITICAL', 'Performance', 5, 4.5);
INSERT INTO support_tickets VALUES (96, 83, 12, '2023-03-15', '2023-03-15', 'MEDIUM', 'Technical', 5, 4.0);
INSERT INTO support_tickets VALUES (97, 84, 12, '2023-05-22', '2023-05-23', 'HIGH', 'Integration', 4, 18.0);
INSERT INTO support_tickets VALUES (98, 85, 13, '2023-07-30', '2023-07-30', 'LOW', 'General', 5, 1.5);
INSERT INTO support_tickets VALUES (99, 86, 12, '2023-09-15', '2023-09-15', 'MEDIUM', 'Technical', 5, 3.5);
INSERT INTO support_tickets VALUES (100, 87, 13, '2023-11-20', '2023-11-20', 'HIGH', 'Performance', 5, 5.0);
INSERT INTO support_tickets VALUES (101, 88, 12, '2024-01-05', '2024-01-05', 'LOW', 'Billing', 4, 2.0);
INSERT INTO support_tickets VALUES (102, 89, 13, '2024-02-10', '2024-02-10', 'MEDIUM', 'Technical', 5, 4.5);
INSERT INTO support_tickets VALUES (103, 90, 12, '2024-03-15', '2024-03-15', 'HIGH', 'Integration', 4, 8.5);
INSERT INTO support_tickets VALUES (104, 92, 13, '2023-02-18', '2023-02-18', 'MEDIUM', 'Technical', 5, 3.0);
INSERT INTO support_tickets VALUES (105, 93, 12, '2023-06-25', '2023-06-25', 'LOW', 'General', 5, 1.0);
INSERT INTO support_tickets VALUES (106, 96, 13, '2023-04-18', '2023-04-19', 'HIGH', 'Performance', 4, 16.0);
INSERT INTO support_tickets VALUES (107, 97, 12, '2023-07-25', '2023-07-25', 'MEDIUM', 'Technical', 5, 4.0);
INSERT INTO support_tickets VALUES (108, 99, 13, '2023-10-08', '2023-10-08', 'LOW', 'Billing', 5, 1.5);
INSERT INTO support_tickets VALUES (109, 100, 12, '2023-01-20', '2023-01-20', 'MEDIUM', 'Technical', 4, 6.0);
INSERT INTO support_tickets VALUES (110, 101, 13, '2023-05-05', '2023-05-05', 'HIGH', 'Integration', 5, 5.5);
INSERT INTO support_tickets VALUES (111, 102, 12, '2023-08-12', '2023-08-12', 'CRITICAL', 'Security', 5, 2.5);
INSERT INTO support_tickets VALUES (112, 103, 13, '2023-10-28', '2023-10-28', 'MEDIUM', 'Performance', 5, 4.0);
INSERT INTO support_tickets VALUES (113, 104, 12, '2023-12-15', '2023-12-15', 'HIGH', 'Technical', 4, 8.0);
INSERT INTO support_tickets VALUES (114, 107, 13, '2023-11-22', '2023-11-22', 'CRITICAL', 'Security', 5, 3.0);
INSERT INTO support_tickets VALUES (115, 109, 12, '2023-08-25', '2023-08-25', 'MEDIUM', 'Technical', 5, 3.5);
INSERT INTO support_tickets VALUES (116, 122, 14, '2023-08-10', '2023-08-10', 'MEDIUM', 'Technical', 5, 4.0);
INSERT INTO support_tickets VALUES (117, 123, 15, '2023-06-18', '2023-06-18', 'HIGH', 'Performance', 5, 5.5);
INSERT INTO support_tickets VALUES (118, 125, 14, '2023-03-05', '2023-03-05', 'LOW', 'General', 4, 2.0);
INSERT INTO support_tickets VALUES (119, 126, 15, '2023-06-15', '2023-06-15', 'MEDIUM', 'Technical', 5, 3.0);
INSERT INTO support_tickets VALUES (120, 127, 14, '2023-09-28', '2023-09-28', 'HIGH', 'Integration', 4, 9.0);
INSERT INTO support_tickets VALUES (121, 128, 15, '2023-12-10', '2023-12-10', 'LOW', 'Billing', 5, 1.0);
INSERT INTO support_tickets VALUES (122, 131, 14, '2023-04-12', '2023-04-12', 'MEDIUM', 'Technical', 5, 4.5);
INSERT INTO support_tickets VALUES (123, 132, 15, '2023-07-22', '2023-07-22', 'HIGH', 'Performance', 5, 5.0);
INSERT INTO support_tickets VALUES (124, 133, 14, '2023-10-05', '2023-10-05', 'LOW', 'General', 5, 1.5);
INSERT INTO support_tickets VALUES (125, 135, 15, '2023-04-18', '2023-04-18', 'MEDIUM', 'Technical', 4, 6.0);
INSERT INTO support_tickets VALUES (126, 136, 14, '2023-07-02', '2023-07-02', 'HIGH', 'Integration', 5, 5.5);
INSERT INTO support_tickets VALUES (127, 137, 15, '2023-09-15', '2023-09-15', 'CRITICAL', 'Security', 5, 2.5);
INSERT INTO support_tickets VALUES (128, 141, 14, '2023-04-05', '2023-04-05', 'MEDIUM', 'Technical', 5, 3.5);
INSERT INTO support_tickets VALUES (129, 142, 15, '2023-05-18', '2023-05-18', 'HIGH', 'Performance', 4, 8.0);
INSERT INTO support_tickets VALUES (130, 143, 14, '2023-05-25', '2023-05-25', 'LOW', 'General', 5, 1.0);
INSERT INTO support_tickets VALUES (131, 144, 15, '2023-06-20', '2023-06-20', 'MEDIUM', 'Technical', 5, 4.0);
INSERT INTO support_tickets VALUES (132, 147, 14, '2023-11-25', '2023-11-25', 'HIGH', 'Integration', 4, 7.5);
INSERT INTO support_tickets VALUES (133, 148, 15, '2024-01-08', '2024-01-08', 'MEDIUM', 'Technical', 5, 3.5);
INSERT INTO support_tickets VALUES (134, 150, 14, '2024-04-05', '2024-04-05', 'LOW', 'Billing', 5, 1.0);
INSERT INTO support_tickets VALUES (135, 47, 7, '2023-01-25', '2023-01-25', 'CRITICAL', 'Security', 5, 2.0);
INSERT INTO support_tickets VALUES (136, 47, 8, '2023-04-10', '2023-04-10', 'HIGH', 'Performance', 5, 4.5);
INSERT INTO support_tickets VALUES (137, 47, 13, '2023-07-18', '2023-07-18', 'CRITICAL', 'Security', 5, 2.5);
INSERT INTO support_tickets VALUES (138, 48, 7, '2023-02-05', '2023-02-05', 'HIGH', 'Integration', 5, 5.0);
INSERT INTO support_tickets VALUES (139, 48, 8, '2023-05-22', '2023-05-22', 'CRITICAL', 'Performance', 5, 3.5);
INSERT INTO support_tickets VALUES (140, 48, 13, '2023-09-08', '2023-09-08', 'HIGH', 'Technical', 4, 8.0);
INSERT INTO support_tickets VALUES (141, 67, 7, '2023-06-12', '2023-06-12', 'CRITICAL', 'Security', 5, 2.0);
INSERT INTO support_tickets VALUES (142, 67, 8, '2023-09-25', '2023-09-25', 'HIGH', 'Performance', 5, 4.0);
INSERT INTO support_tickets VALUES (143, 67, 13, '2024-01-15', '2024-01-15', 'CRITICAL', 'Security', 5, 2.5);
INSERT INTO support_tickets VALUES (144, 82, 7, '2023-01-18', '2023-01-18', 'HIGH', 'Integration', 5, 5.5);
INSERT INTO support_tickets VALUES (145, 82, 8, '2023-05-08', '2023-05-08', 'CRITICAL', 'Security', 5, 2.0);
INSERT INTO support_tickets VALUES (146, 82, 13, '2023-09-20', '2023-09-20', 'HIGH', 'Performance', 5, 4.5);
INSERT INTO support_tickets VALUES (147, 104, 7, '2023-12-10', '2023-12-10', 'CRITICAL', 'Security', 5, 2.5);
INSERT INTO support_tickets VALUES (148, 104, 8, '2024-02-28', '2024-02-28', 'HIGH', 'Technical', 5, 5.0);
INSERT INTO support_tickets VALUES (149, 113, 7, '2023-04-22', '2023-04-22', 'CRITICAL', 'Security', 5, 2.0);
INSERT INTO support_tickets VALUES (150, 113, 8, '2023-08-15', '2023-08-15', 'HIGH', 'Performance', 5, 4.0);