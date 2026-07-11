-- ============================================================
-- SQL FOR DATA ENGINEERING — PROJECT 2: DATA WAREHOUSE & MART BUILD
-- STEP 7: Create Company Hiring Mart (Optional)
-- Luke Barousse | Course Timestamp: ~24:00+
-- Source: https://github.com/lukebarousse/SQL_Data_Engineering_Course/tree/main/Projects/2_WH_Mart_Build
-- ============================================================
-- OBJECTIVE: Build an optional analytical mart focused on company hiring trends.
-- GRAIN: company_id + job_title_short + location + month_start_date
-- TABLES CREATED:
--   company_mart.dim_company          — company dimension
--   company_mart.dim_job_title_short  — abbreviated job title dimension
--   company_mart.dim_job_title        — full job title dimension
--   company_mart.dim_location         — location dimension
--   company_mart.dim_date_month       — monthly calendar dimension
--   company_mart.bridge_company_location — company-to-location bridge
--   company_mart.bridge_job_title       — job title hierarchy bridge
--   company_mart.fact_company_hiring_monthly — core fact table
-- NOTE: This mart is OPTIONAL — skip if not needed for your use case.
-- ============================================================

-- Drop existing schema (idempotency)
DROP SCHEMA IF EXISTS company_mart CASCADE;
CREATE SCHEMA company_mart;

-- ─────────────────────────────────────────────────────────────
-- Dimension 1: Company
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_mart.dim_company (
    company_id   INTEGER PRIMARY KEY,
    company_name VARCHAR
);

INSERT INTO company_mart.dim_company (company_id, company_name)
SELECT company_id, name
FROM company_dim;

-- ─────────────────────────────────────────────────────────────
-- Dimension 2: Abbreviated job title (job_title_short)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_mart.dim_job_title_short (
    job_title_short_id INTEGER PRIMARY KEY,
    job_title_short    VARCHAR
);

INSERT INTO company_mart.dim_job_title_short (job_title_short_id, job_title_short)
SELECT
    ROW_NUMBER() OVER (ORDER BY job_title_short) AS job_title_short_id,
    job_title_short
FROM (SELECT DISTINCT job_title_short FROM job_postings_fact) t;

-- ─────────────────────────────────────────────────────────────
-- Dimension 3: Full job title
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_mart.dim_job_title (
    job_title_id INTEGER PRIMARY KEY,
    job_title    VARCHAR
);

INSERT INTO company_mart.dim_job_title (job_title_id, job_title)
SELECT
    ROW_NUMBER() OVER (ORDER BY job_title) AS job_title_id,
    job_title
FROM (SELECT DISTINCT job_title FROM job_postings_fact WHERE job_title IS NOT NULL) t;

-- ─────────────────────────────────────────────────────────────
-- Dimension 4: Location
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_mart.dim_location (
    location_id  INTEGER PRIMARY KEY,
    job_location VARCHAR,
    job_country  VARCHAR
);

INSERT INTO company_mart.dim_location (location_id, job_location, job_country)
SELECT
    ROW_NUMBER() OVER (ORDER BY job_location, job_country) AS location_id,
    job_location,
    job_country
FROM (
    SELECT DISTINCT job_location, job_country
    FROM job_postings_fact
    WHERE job_location IS NOT NULL
) t;

-- ─────────────────────────────────────────────────────────────
-- Dimension 5: Monthly date dimension
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_mart.dim_date_month (
    month_start_date DATE PRIMARY KEY,
    year             INTEGER,
    month            INTEGER,
    quarter          INTEGER,
    quarter_name     VARCHAR,
    year_quarter     VARCHAR
);

INSERT INTO company_mart.dim_date_month
SELECT DISTINCT
    DATE_TRUNC('month', job_posted_date)::DATE AS month_start_date,
    EXTRACT(year  FROM job_posted_date)::INTEGER,
    EXTRACT(month FROM job_posted_date)::INTEGER,
    EXTRACT(quarter FROM job_posted_date)::INTEGER,
    'Q' || CAST(EXTRACT(quarter FROM job_posted_date) AS VARCHAR),
    CAST(EXTRACT(year FROM job_posted_date) AS VARCHAR) || '-Q' ||
    CAST(EXTRACT(quarter FROM job_posted_date) AS VARCHAR)
FROM job_postings_fact
WHERE job_posted_date IS NOT NULL;

-- ─────────────────────────────────────────────────────────────
-- Bridge 1: Company ↔ Location (many-to-many)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_mart.bridge_company_location (
    company_id  INTEGER,
    location_id INTEGER,
    PRIMARY KEY (company_id, location_id),
    FOREIGN KEY (company_id)  REFERENCES company_mart.dim_company(company_id),
    FOREIGN KEY (location_id) REFERENCES company_mart.dim_location(location_id)
);

INSERT INTO company_mart.bridge_company_location (company_id, location_id)
SELECT DISTINCT
    jpf.company_id,
    dl.location_id
FROM job_postings_fact jpf
JOIN company_mart.dim_location dl
    ON jpf.job_location = dl.job_location
    AND jpf.job_country = dl.job_country
WHERE jpf.company_id IS NOT NULL;

-- ─────────────────────────────────────────────────────────────
-- Bridge 2: Full title ↔ Short title hierarchy
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_mart.bridge_job_title (
    job_title_id       INTEGER,
    job_title_short_id INTEGER,
    PRIMARY KEY (job_title_id, job_title_short_id)
);

INSERT INTO company_mart.bridge_job_title (job_title_id, job_title_short_id)
SELECT DISTINCT
    djt.job_title_id,
    djts.job_title_short_id
FROM job_postings_fact jpf
JOIN company_mart.dim_job_title djt
    ON jpf.job_title = djt.job_title
JOIN company_mart.dim_job_title_short djts
    ON jpf.job_title_short = djts.job_title_short
WHERE jpf.job_title IS NOT NULL;

-- ─────────────────────────────────────────────────────────────
-- Fact Table: fact_company_hiring_monthly
-- Grain: company + job_title_short + location + month
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_mart.fact_company_hiring_monthly (
    company_id          INTEGER,
    job_title_short_id  INTEGER,
    location_id         INTEGER,
    month_start_date    DATE,
    postings_count      INTEGER,
    remote_count        INTEGER,
    health_ins_count    INTEGER,
    no_degree_count     INTEGER,
    salary_median       DOUBLE,
    salary_min          DOUBLE,
    salary_max          DOUBLE,
    PRIMARY KEY (company_id, job_title_short_id, location_id, month_start_date)
);

INSERT INTO company_mart.fact_company_hiring_monthly
SELECT
    jpf.company_id,
    djts.job_title_short_id,
    dl.location_id,
    DATE_TRUNC('month', jpf.job_posted_date)::DATE AS month_start_date,
    COUNT(*)                                        AS postings_count,
    SUM(CASE WHEN jpf.job_work_from_home   = TRUE THEN 1 ELSE 0 END) AS remote_count,
    SUM(CASE WHEN jpf.job_health_insurance = TRUE THEN 1 ELSE 0 END) AS health_ins_count,
    SUM(CASE WHEN jpf.job_no_degree_mention = TRUE THEN 1 ELSE 0 END) AS no_degree_count,
    MEDIAN(jpf.salary_year_avg)                    AS salary_median,
    MIN(jpf.salary_year_avg)                       AS salary_min,
    MAX(jpf.salary_year_avg)                       AS salary_max
FROM job_postings_fact jpf
JOIN company_mart.dim_job_title_short djts
    ON jpf.job_title_short = djts.job_title_short
JOIN company_mart.dim_location dl
    ON jpf.job_location = dl.job_location
    AND jpf.job_country = dl.job_country
WHERE jpf.company_id IS NOT NULL
    AND jpf.job_posted_date IS NOT NULL
GROUP BY ALL;

-- ─────────────────────────────────────────────────────────────
-- Verify all tables
-- ─────────────────────────────────────────────────────────────
SELECT 'dim_company'               AS table_name, COUNT(*) AS cnt FROM company_mart.dim_company
UNION ALL SELECT 'dim_job_title_short',            COUNT(*) FROM company_mart.dim_job_title_short
UNION ALL SELECT 'dim_job_title',                  COUNT(*) FROM company_mart.dim_job_title
UNION ALL SELECT 'dim_location',                   COUNT(*) FROM company_mart.dim_location
UNION ALL SELECT 'dim_date_month',                 COUNT(*) FROM company_mart.dim_date_month
UNION ALL SELECT 'bridge_company_location',        COUNT(*) FROM company_mart.bridge_company_location
UNION ALL SELECT 'bridge_job_title',               COUNT(*) FROM company_mart.bridge_job_title
UNION ALL SELECT 'fact_company_hiring_monthly',    COUNT(*) FROM company_mart.fact_company_hiring_monthly;

-- Sample from fact table
SELECT '=== Company Hiring Fact Sample ===' AS info;
SELECT
    dc.company_name,
    djts.job_title_short,
    dl.job_location,
    dl.job_country,
    fchm.month_start_date,
    fchm.postings_count,
    fchm.remote_count,
    fchm.salary_median
FROM company_mart.fact_company_hiring_monthly fchm
JOIN company_mart.dim_company dc        ON fchm.company_id = dc.company_id
JOIN company_mart.dim_job_title_short djts ON fchm.job_title_short_id = djts.job_title_short_id
JOIN company_mart.dim_location dl       ON fchm.location_id = dl.location_id
ORDER BY fchm.postings_count DESC
LIMIT 10;
