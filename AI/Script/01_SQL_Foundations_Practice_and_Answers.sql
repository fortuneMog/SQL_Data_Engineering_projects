-- ============================================================
-- SQL FOR DATA ENGINEERING — SECTION 1: SQL FOUNDATIONS
-- Luke Barousse | Course Timestamp: ~0:19 – ~4:30
-- Practice Problems with Answers
-- Dataset: job_postings_fact, company_dim, skills_dim, skills_job_dim
-- ============================================================


-- ============================================================
-- TOPIC 1A: SELECT, FROM, WHERE, LIMIT, DISTINCT
-- Timestamp: ~0:19
-- ============================================================

-- PRACTICE Q1: Retrieve all columns from the job_postings_fact table. Limit to 10 rows.
-- ▶ ANSWER:
SELECT *
FROM job_postings_fact
LIMIT 10;

-- PRACTICE Q2: Select only job_title_short, job_location, and salary_year_avg from job_postings_fact.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location,
    salary_year_avg
FROM job_postings_fact
LIMIT 10;

-- PRACTICE Q3: Find all jobs where the job title is 'Data Engineer'.
-- ▶ ANSWER:
SELECT *
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
LIMIT 10;

-- PRACTICE Q4: Find all jobs that allow remote work (job_work_from_home = TRUE).
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location,
    job_work_from_home
FROM job_postings_fact
WHERE job_work_from_home = TRUE
LIMIT 10;

-- PRACTICE Q5: List all DISTINCT job title categories (job_title_short) in the dataset.
-- ▶ ANSWER:
SELECT DISTINCT job_title_short
FROM job_postings_fact;

-- PRACTICE Q6: List all DISTINCT countries where jobs are posted.
-- ▶ ANSWER:
SELECT DISTINCT job_country
FROM job_postings_fact
ORDER BY job_country;


-- ============================================================
-- TOPIC 1B: ORDER BY
-- Timestamp: ~0:45
-- ============================================================

-- PRACTICE Q7: List all Data Engineer jobs sorted by salary (highest first).
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_title,
    salary_year_avg
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
    AND salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 20;

-- PRACTICE Q8: List jobs sorted by job_posted_date (most recent first), limit 15 rows.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location,
    job_posted_date
FROM job_postings_fact
ORDER BY job_posted_date DESC
LIMIT 15;

-- PRACTICE Q9: Sort jobs by job_title_short (A–Z) then by salary_year_avg (highest first).
-- ▶ ANSWER:
SELECT
    job_title_short,
    salary_year_avg
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
ORDER BY job_title_short ASC, salary_year_avg DESC
LIMIT 20;


-- ============================================================
-- TOPIC 1C: COMPARISON & LOGICAL OPERATORS
-- Timestamp: ~1:00
-- ============================================================

-- PRACTICE Q10: Find all Data Engineer jobs with a salary above $150,000.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_title,
    job_location,
    salary_year_avg
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
    AND salary_year_avg > 150000
ORDER BY salary_year_avg DESC;

-- PRACTICE Q11: Find jobs that are either 'Data Engineer' or 'Data Scientist'.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location,
    salary_year_avg
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
    OR job_title_short = 'Data Scientist'
LIMIT 20;

-- PRACTICE Q12: Using IN, find jobs with title 'Data Engineer', 'Data Analyst', or 'Machine Learning Engineer'.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location,
    salary_year_avg
FROM job_postings_fact
WHERE job_title_short IN ('Data Engineer', 'Data Analyst', 'Machine Learning Engineer')
LIMIT 20;

-- PRACTICE Q13: Find Data Engineer jobs with salary BETWEEN $100,000 and $200,000.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_title,
    salary_year_avg
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
    AND salary_year_avg BETWEEN 100000 AND 200000
ORDER BY salary_year_avg DESC;

-- PRACTICE Q14: Find all jobs where salary is NOT NULL and job is remote.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location,
    salary_year_avg
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
    AND job_work_from_home = TRUE
LIMIT 20;


-- ============================================================
-- TOPIC 1D: WILDCARDS & ALIASES
-- Timestamp: ~1:20
-- ============================================================

-- PRACTICE Q15: Find all jobs where the full job_title contains the word 'Senior'.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_title,
    salary_year_avg
FROM job_postings_fact
WHERE job_title LIKE '%Senior%'
LIMIT 20;

-- PRACTICE Q16: Find jobs posted via platforms that start with 'LinkedIn'.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_via,
    job_location
FROM job_postings_fact
WHERE job_via LIKE 'LinkedIn%'
LIMIT 10;

-- PRACTICE Q17: Use aliases to rename columns in a query for readability.
-- ▶ ANSWER:
SELECT
    job_title_short AS job_category,
    job_location    AS location,
    salary_year_avg AS annual_salary,
    job_posted_date AS date_posted
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
    AND salary_year_avg IS NOT NULL
LIMIT 10;


-- ============================================================
-- TOPIC 1E: AGGREGATE FUNCTIONS & GROUP BY
-- Timestamp: ~1:45
-- ============================================================

-- PRACTICE Q18: Count how many job postings exist for each job title category.
-- ▶ ANSWER:
SELECT
    job_title_short,
    COUNT(*) AS job_count
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY job_count DESC;

-- PRACTICE Q19: Find the average, min, and max salary for each job title category.
-- ▶ ANSWER:
SELECT
    job_title_short,
    ROUND(AVG(salary_year_avg), 0)  AS avg_salary,
    MIN(salary_year_avg)             AS min_salary,
    MAX(salary_year_avg)             AS max_salary,
    COUNT(*)                         AS job_count
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
GROUP BY job_title_short
ORDER BY avg_salary DESC;

-- PRACTICE Q20: Count how many remote vs non-remote jobs exist per job title.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_work_from_home,
    COUNT(*) AS job_count
FROM job_postings_fact
GROUP BY job_title_short, job_work_from_home
ORDER BY job_title_short, job_work_from_home;

-- PRACTICE Q21: Find job titles with more than 5,000 total postings (use HAVING).
-- ▶ ANSWER:
SELECT
    job_title_short,
    COUNT(*) AS job_count
FROM job_postings_fact
GROUP BY job_title_short
HAVING COUNT(*) > 5000
ORDER BY job_count DESC;

-- PRACTICE Q22: Find the median salary per job title (DuckDB supports MEDIAN).
-- ▶ ANSWER:
SELECT
    job_title_short,
    ROUND(MEDIAN(salary_year_avg), 0) AS median_salary,
    COUNT(*)                           AS job_count
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
GROUP BY job_title_short
ORDER BY median_salary DESC;


-- ============================================================
-- TOPIC 1F: TERMINAL BASICS & DUCKDB SETUP
-- Timestamp: ~2:15
-- ============================================================
-- NOTE: These are command-line instructions, not SQL queries.

-- Launch DuckDB locally:
--   $ duckdb

-- Connect to MotherDuck:
--   $ export MOTHERDUCK_TOKEN=<your_token>
--   $ duckdb "md:"

-- Attach the course shared database in DuckDB:
--   ATTACH 'md:_share/luke_barousse/6f86e8db-8c78-4b29-882d-32cfe6c14a02' AS course_db;
--   USE course_db;

-- List all tables in current database:
SHOW TABLES;

-- Describe a table structure:
DESCRIBE job_postings_fact;


-- ============================================================
-- TOPIC 1G: JOINS (LEFT, RIGHT, INNER, FULL OUTER)
-- Timestamp: ~2:45
-- ============================================================

-- PRACTICE Q23: INNER JOIN — Get job title and company name for all job postings.
-- ▶ ANSWER:
SELECT
    jpf.job_title_short,
    jpf.job_title,
    cd.name AS company_name
FROM job_postings_fact AS jpf
INNER JOIN company_dim AS cd
    ON jpf.company_id = cd.company_id
LIMIT 15;

-- PRACTICE Q24: LEFT JOIN — Get all job postings with company name (include jobs with no company match).
-- ▶ ANSWER:
SELECT
    jpf.job_id,
    jpf.job_title_short,
    cd.name AS company_name
FROM job_postings_fact AS jpf
LEFT JOIN company_dim AS cd
    ON jpf.company_id = cd.company_id
LIMIT 15;

-- PRACTICE Q25: Multi-table JOIN — Get job title, company name, and required skills for Data Engineer roles.
-- ▶ ANSWER:
SELECT
    jpf.job_title_short,
    cd.name    AS company_name,
    sd.skills  AS required_skill,
    sd.type    AS skill_type
FROM job_postings_fact AS jpf
INNER JOIN company_dim AS cd
    ON jpf.company_id = cd.company_id
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
LIMIT 20;

-- PRACTICE Q26: Count how many job postings each company has for 'Data Engineer' roles.
-- ▶ ANSWER:
SELECT
    cd.name AS company_name,
    COUNT(jpf.job_id) AS job_count
FROM job_postings_fact AS jpf
INNER JOIN company_dim AS cd
    ON jpf.company_id = cd.company_id
WHERE jpf.job_title_short = 'Data Engineer'
GROUP BY cd.name
ORDER BY job_count DESC
LIMIT 20;

-- PRACTICE Q27: Find all skills listed for 'Data Engineer' remote jobs, sorted by frequency.
-- ▶ ANSWER:
SELECT
    sd.skills,
    COUNT(jpf.job_id) AS demand_count
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = TRUE
GROUP BY sd.skills
ORDER BY demand_count DESC
LIMIT 15;


-- ============================================================
-- TOPIC 1H: QUERY EXECUTION ORDER & OPTIMIZATION
-- Timestamp: ~3:30
-- ============================================================

-- SQL Execution Order (logical):
-- 1. FROM / JOIN
-- 2. WHERE
-- 3. GROUP BY
-- 4. HAVING
-- 5. SELECT
-- 6. ORDER BY
-- 7. LIMIT

-- PRACTICE Q28: Demonstrate execution order — find the top 5 most demanded skills
--               for remote Data Engineer jobs that have > 500 demand count.
-- ▶ ANSWER (notice the logical order: FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT):
SELECT                                          -- 5. SELECT
    sd.skills,
    COUNT(jpf.job_id) AS demand_count
FROM job_postings_fact AS jpf                   -- 1. FROM
INNER JOIN skills_job_dim AS sjd                -- 1. JOIN
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd                     -- 1. JOIN
    ON sjd.skill_id = sd.skill_id
WHERE                                           -- 2. WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = TRUE
GROUP BY sd.skills                              -- 3. GROUP BY
HAVING COUNT(jpf.job_id) > 500                 -- 4. HAVING
ORDER BY demand_count DESC                      -- 6. ORDER BY
LIMIT 5;                                        -- 7. LIMIT

-- PRACTICE Q29: Rewrite Q27 using a table alias for every table to improve readability.
-- ▶ ANSWER:
SELECT
    sd.skills          AS skill_name,
    sd.type            AS skill_type,
    COUNT(jpf.job_id)  AS posting_count
FROM   job_postings_fact AS jpf
JOIN   skills_job_dim    AS sjd ON jpf.job_id  = sjd.job_id
JOIN   skills_dim        AS sd  ON sjd.skill_id = sd.skill_id
WHERE  jpf.job_title_short  = 'Data Engineer'
   AND jpf.job_work_from_home = TRUE
GROUP  BY sd.skills, sd.type
ORDER  BY posting_count DESC
LIMIT  10;
