-- ============================================================
-- SQL FOR DATA ENGINEERING — PROJECT 2: DATA WAREHOUSE & MART BUILD
-- STEP 1: Create Star Schema Tables (DDL)
-- Luke Barousse | Course Timestamp: ~13:00+
-- Source: https://github.com/lukebarousse/SQL_Data_Engineering_Course/tree/main/Projects/2_WH_Mart_Build
-- ============================================================
-- OBJECTIVE: Define the star schema for the data warehouse.
-- Tables created:
--   • company_dim       — dimension: company info
--   • skills_dim        — dimension: skill catalog
--   • job_postings_fact — fact table: job postings
--   • skills_job_dim    — bridge: many-to-many job ↔ skills
-- DESIGN PRINCIPLE: Drop tables first (idempotency) so script is safely re-runnable.
-- ============================================================

-- Enable progress bar (DuckDB-specific setting)
SET enable_progress_bar = true;

-- Drop tables in reverse FK dependency order (for idempotency)
DROP TABLE IF EXISTS skills_job_dim;
DROP TABLE IF EXISTS job_postings_fact;
DROP TABLE IF EXISTS skills_dim;
DROP TABLE IF EXISTS company_dim;

-- ─────────────────────────────────────────────────────────────
-- DIMENSION TABLE 1: company_dim
-- Stores company reference data
-- ─────────────────────────────────────────────────────────────
CREATE TABLE company_dim (
    company_id  INTEGER PRIMARY KEY,
    name        VARCHAR,
    link        VARCHAR,
    link_google VARCHAR,
    thumbnail   VARCHAR
);

-- ─────────────────────────────────────────────────────────────
-- DIMENSION TABLE 2: skills_dim
-- Stores the skills catalog with type classification
-- ─────────────────────────────────────────────────────────────
CREATE TABLE skills_dim (
    skill_id INTEGER PRIMARY KEY,
    skills   VARCHAR,
    type     VARCHAR
);

-- ─────────────────────────────────────────────────────────────
-- FACT TABLE: job_postings_fact
-- One row per job posting; FK to company_dim
-- ─────────────────────────────────────────────────────────────
CREATE TABLE job_postings_fact (
    job_id              INTEGER PRIMARY KEY,
    company_id          INTEGER,
    job_title_short     VARCHAR,
    job_title           VARCHAR,
    job_location        VARCHAR,
    job_via             VARCHAR,
    job_schedule_type   VARCHAR,
    job_work_from_home  BOOLEAN,
    search_location     VARCHAR,
    job_posted_date     TIMESTAMP,
    job_no_degree_mention BOOLEAN,
    job_health_insurance  BOOLEAN,
    job_country         VARCHAR,
    salary_rate         VARCHAR,
    salary_year_avg     DOUBLE,
    salary_hour_avg     DOUBLE,
    FOREIGN KEY (company_id) REFERENCES company_dim (company_id)
);

-- ─────────────────────────────────────────────────────────────
-- BRIDGE TABLE: skills_job_dim
-- Resolves many-to-many between job_postings_fact and skills_dim
-- ─────────────────────────────────────────────────────────────
CREATE TABLE skills_job_dim (
    job_id   INTEGER,
    skill_id INTEGER,
    PRIMARY KEY (job_id, skill_id),
    FOREIGN KEY (job_id)   REFERENCES job_postings_fact (job_id),
    FOREIGN KEY (skill_id) REFERENCES skills_dim (skill_id)
);

-- Verify tables were created
SHOW TABLES;
