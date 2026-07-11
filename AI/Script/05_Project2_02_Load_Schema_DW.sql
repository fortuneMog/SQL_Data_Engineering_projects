-- ============================================================
-- SQL FOR DATA ENGINEERING — PROJECT 2: DATA WAREHOUSE & MART BUILD
-- STEP 2: Load Data from Google Cloud Storage (ETL Extract & Load)
-- Luke Barousse | Course Timestamp: ~14:00+
-- Source: https://github.com/lukebarousse/SQL_Data_Engineering_Course/tree/main/Projects/2_WH_Mart_Build
-- ============================================================
-- OBJECTIVE: Extract CSV files from Google Cloud Storage and load
--            them into the star schema tables created in Step 1.
-- LOAD ORDER (critical — must respect FK dependencies):
--   1. company_dim     (no FK deps)
--   2. skills_dim      (no FK deps)
--   3. job_postings_fact (FK → company_dim)
--   4. skills_job_dim  (FK → job_postings_fact + skills_dim)
-- TOOL: DuckDB's read_csv() with auto-detection + httpfs extension
-- ============================================================

-- Load dimension tables first (no FK dependencies)
-- ─────────────────────────────────────────────────────────────
-- Load company_dim from GCS
-- ─────────────────────────────────────────────────────────────
INSERT INTO company_dim
SELECT * FROM read_csv(
    'https://storage.googleapis.com/lukebarousse-data-analyst/0_job_data/company_dim.csv',
    AUTO_DETECT = TRUE
);

-- ─────────────────────────────────────────────────────────────
-- Load skills_dim from GCS
-- ─────────────────────────────────────────────────────────────
INSERT INTO skills_dim
SELECT * FROM read_csv(
    'https://storage.googleapis.com/lukebarousse-data-analyst/0_job_data/skills_dim.csv',
    AUTO_DETECT = TRUE
);

-- ─────────────────────────────────────────────────────────────
-- Load job_postings_fact from GCS (references company_dim)
-- ─────────────────────────────────────────────────────────────
INSERT INTO job_postings_fact
SELECT * FROM read_csv(
    'https://storage.googleapis.com/lukebarousse-data-analyst/0_job_data/job_postings_fact.csv',
    AUTO_DETECT = TRUE
);

-- ─────────────────────────────────────────────────────────────
-- Load skills_job_dim from GCS (references both dim + fact)
-- ─────────────────────────────────────────────────────────────
INSERT INTO skills_job_dim
SELECT * FROM read_csv(
    'https://storage.googleapis.com/lukebarousse-data-analyst/0_job_data/skills_job_dim.csv',
    AUTO_DETECT = TRUE
);

-- ─────────────────────────────────────────────────────────────
-- Verify: Record counts per table
-- ─────────────────────────────────────────────────────────────
SELECT 'company_dim'        AS table_name, COUNT(*) AS record_count FROM company_dim
UNION ALL
SELECT 'skills_dim',        COUNT(*) FROM skills_dim
UNION ALL
SELECT 'job_postings_fact', COUNT(*) FROM job_postings_fact
UNION ALL
SELECT 'skills_job_dim',    COUNT(*) FROM skills_job_dim;

-- ─────────────────────────────────────────────────────────────
-- Verify: Referential integrity checks (should return 0 orphans)
-- ─────────────────────────────────────────────────────────────

-- Orphaned job_postings (company_id not in company_dim)
SELECT 'Orphaned job_postings (company)' AS check_name,
       COUNT(*) AS orphan_count
FROM job_postings_fact jpf
LEFT JOIN company_dim cd ON jpf.company_id = cd.company_id
WHERE cd.company_id IS NULL;

-- Orphaned skills_job_dim (job_id not in job_postings_fact)
SELECT 'Orphaned skills_job (job_id)' AS check_name,
       COUNT(*) AS orphan_count
FROM skills_job_dim sjd
LEFT JOIN job_postings_fact jpf ON sjd.job_id = jpf.job_id
WHERE jpf.job_id IS NULL;

-- Orphaned skills_job_dim (skill_id not in skills_dim)
SELECT 'Orphaned skills_job (skill_id)' AS check_name,
       COUNT(*) AS orphan_count
FROM skills_job_dim sjd
LEFT JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
WHERE sd.skill_id IS NULL;

-- ─────────────────────────────────────────────────────────────
-- Sample data from each table
-- ─────────────────────────────────────────────────────────────
SELECT '=== company_dim sample ===' AS info;
SELECT * FROM company_dim LIMIT 5;

SELECT '=== skills_dim sample ===' AS info;
SELECT * FROM skills_dim LIMIT 5;

SELECT '=== job_postings_fact sample ===' AS info;
SELECT * FROM job_postings_fact LIMIT 5;

SELECT '=== skills_job_dim sample ===' AS info;
SELECT * FROM skills_job_dim LIMIT 5;
