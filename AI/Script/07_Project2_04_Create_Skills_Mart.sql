-- ============================================================
-- SQL FOR DATA ENGINEERING — PROJECT 2: DATA WAREHOUSE & MART BUILD
-- STEP 4: Create Skills Demand Mart (Time-Series Dimensional Mart)
-- Luke Barousse | Course Timestamp: ~18:00+
-- Source: https://github.com/lukebarousse/SQL_Data_Engineering_Course/tree/main/Projects/2_WH_Mart_Build
-- ============================================================
-- OBJECTIVE: Build a time-series mart optimized for skill demand analysis.
-- GRAIN: skill_id + month_start_date + job_title_short
-- KEY PRINCIPLE: All measures are ADDITIVE (counts/sums) — safe to re-aggregate.
-- TABLES CREATED:
--   skills_mart.dim_skill              — skill reference dimension
--   skills_mart.dim_date_month         — monthly calendar dimension
--   skills_mart.fact_skill_demand_monthly — core fact table
-- ============================================================

-- Step 4: Mart - Create skills demand mart (dimensional mart)
-- Run this after Step 3
-- This mart focuses on skills demand over time with clean additive measures

-- Drop existing mart schema if it exists (for idempotency)
DROP SCHEMA IF EXISTS skills_mart CASCADE;

-- Step 1: Create the mart schema
CREATE SCHEMA skills_mart;

-- Step 2: Create dimension tables

-- ─────────────────────────────────────────────────────────────
-- 1. Skills dimension
-- ─────────────────────────────────────────────────────────────
CREATE TABLE skills_mart.dim_skill (
    skill_id INTEGER PRIMARY KEY,
    skills   VARCHAR,
    type     VARCHAR
);

INSERT INTO skills_mart.dim_skill (skill_id, skills, type)
SELECT
    skill_id,
    skills,
    type
FROM skills_dim;

-- ─────────────────────────────────────────────────────────────
-- 2. Month-level date dimension (with quarter and year attributes)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE skills_mart.dim_date_month (
    month_start_date DATE PRIMARY KEY,
    year             INTEGER,
    month            INTEGER,
    quarter          INTEGER,
    quarter_name     VARCHAR,
    year_quarter     VARCHAR
);

INSERT INTO skills_mart.dim_date_month (
    month_start_date,
    year,
    month,
    quarter,
    quarter_name,
    year_quarter
)
SELECT DISTINCT
    DATE_TRUNC('month', job_posted_date)::DATE AS month_start_date,
    EXTRACT(year  FROM job_posted_date) AS year,
    EXTRACT(month FROM job_posted_date) AS month,
    EXTRACT(quarter FROM job_posted_date) AS quarter,
    -- Quarter name e.g. 'Q1', 'Q2', etc.
    'Q' || CAST(EXTRACT(quarter FROM job_posted_date) AS VARCHAR) AS quarter_name,
    -- Year-Quarter combination e.g. '2023-Q1'
    CAST(EXTRACT(year FROM job_posted_date) AS VARCHAR) || '-Q' ||
    CAST(EXTRACT(quarter FROM job_posted_date) AS VARCHAR) AS year_quarter
FROM job_postings_fact
WHERE job_posted_date IS NOT NULL;

-- ─────────────────────────────────────────────────────────────
-- Step 3: Create fact table — fact_skill_demand_monthly
-- Grain: skill_id + month_start_date + job_title_short
-- All measures are additive (counts and sums) — safe to re-aggregate
-- ─────────────────────────────────────────────────────────────
CREATE TABLE skills_mart.fact_skill_demand_monthly (
    skill_id                        INTEGER,
    month_start_date                DATE,
    job_title_short                 VARCHAR,
    postings_count                  INTEGER,
    remote_postings_count           INTEGER,
    health_insurance_postings_count INTEGER,
    no_degree_mention_count         INTEGER,
    PRIMARY KEY (skill_id, month_start_date, job_title_short),
    FOREIGN KEY (skill_id)          REFERENCES skills_mart.dim_skill(skill_id),
    FOREIGN KEY (month_start_date)  REFERENCES skills_mart.dim_date_month(month_start_date)
);

INSERT INTO skills_mart.fact_skill_demand_monthly (
    skill_id,
    month_start_date,
    job_title_short,
    postings_count,
    remote_postings_count,
    health_insurance_postings_count,
    no_degree_mention_count
)
WITH job_postings_prepared AS (
    SELECT
        sj.skill_id,
        DATE_TRUNC('month', jp.job_posted_date)::DATE AS month_start_date,
        jp.job_title_short,
        -- Convert boolean flags to numeric for additive aggregation
        CASE WHEN jp.job_work_from_home  = TRUE THEN 1 ELSE 0 END AS is_remote,
        CASE WHEN jp.job_health_insurance = TRUE THEN 1 ELSE 0 END AS has_health_insurance,
        CASE WHEN jp.job_no_degree_mention = TRUE THEN 1 ELSE 0 END AS no_degree_mention
    FROM
        job_postings_fact jp
    INNER JOIN
        skills_job_dim sj ON jp.job_id = sj.job_id
    WHERE
        jp.job_posted_date IS NOT NULL
)
SELECT
    skill_id,
    month_start_date,
    job_title_short,
    COUNT(*)                         AS postings_count,
    SUM(is_remote)                   AS remote_postings_count,
    SUM(has_health_insurance)        AS health_insurance_postings_count,
    SUM(no_degree_mention)           AS no_degree_mention_count
FROM
    job_postings_prepared
GROUP BY
    skill_id,
    month_start_date,
    job_title_short;

-- ─────────────────────────────────────────────────────────────
-- Verify mart was created
-- ─────────────────────────────────────────────────────────────
SELECT 'Skill Dimension'    AS table_name, COUNT(*) AS record_count FROM skills_mart.dim_skill
UNION ALL
SELECT 'Date Month Dim',    COUNT(*) FROM skills_mart.dim_date_month
UNION ALL
SELECT 'Skill Demand Fact', COUNT(*) FROM skills_mart.fact_skill_demand_monthly;

-- Show sample data from each table
SELECT '=== Skill Dimension Sample ===' AS info;
SELECT * FROM skills_mart.dim_skill LIMIT 10;

SELECT '=== Date Month Dimension Sample ===' AS info;
SELECT * FROM skills_mart.dim_date_month ORDER BY month_start_date DESC LIMIT 10;

SELECT '=== Skill Demand Fact Sample ===' AS info;
SELECT
    fdsm.skill_id,
    ds.skills,
    ds.type AS skill_type,
    fdsm.job_title_short,
    fdsm.month_start_date,
    fdsm.postings_count,
    fdsm.remote_postings_count,
    fdsm.health_insurance_postings_count,
    fdsm.no_degree_mention_count,
    -- Calculate derived metric: remote share (NOT stored — computed from additive measures)
    CASE
        WHEN fdsm.postings_count > 0
        THEN fdsm.remote_postings_count::DOUBLE / fdsm.postings_count
        ELSE 0.0
    END AS remote_share
FROM skills_mart.fact_skill_demand_monthly fdsm
JOIN skills_mart.dim_skill ds ON fdsm.skill_id = ds.skill_id
ORDER BY fdsm.postings_count DESC, fdsm.month_start_date DESC
LIMIT 10;
