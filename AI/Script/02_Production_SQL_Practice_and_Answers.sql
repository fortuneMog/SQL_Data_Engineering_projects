-- ============================================================
-- SQL FOR DATA ENGINEERING — SECTION 2: PRODUCTION SQL
-- Luke Barousse | Course Timestamp: ~4:30 – ~10:30
-- Practice Problems with Answers
-- Dataset: job_postings_fact, company_dim, skills_dim, skills_job_dim
-- ============================================================


-- ============================================================
-- TOPIC 2A: DATA TYPES & TYPE CASTING
-- Timestamp: ~4:30
-- ============================================================

-- PRACTICE Q1: Cast salary_year_avg to INTEGER (truncates decimals).
-- ▶ ANSWER:
SELECT
    job_title_short,
    salary_year_avg,
    CAST(salary_year_avg AS INTEGER) AS salary_int
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
LIMIT 10;

-- PRACTICE Q2: Cast job_posted_date to a DATE type (removes time component).
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_posted_date,
    CAST(job_posted_date AS DATE) AS date_only
FROM job_postings_fact
LIMIT 10;

-- PRACTICE Q3: Cast salary_year_avg to VARCHAR so it can be concatenated with text.
-- ▶ ANSWER:
SELECT
    job_title_short,
    'Salary: $' || CAST(ROUND(salary_year_avg, 0) AS VARCHAR) AS salary_label
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
LIMIT 10;

-- PRACTICE Q4: Use :: shorthand casting (DuckDB style) — cast posted date to DATE.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_posted_date::DATE AS date_posted
FROM job_postings_fact
LIMIT 10;

-- PRACTICE Q5: Find what data type salary_year_avg is using TYPEOF().
-- ▶ ANSWER:
SELECT TYPEOF(salary_year_avg) AS data_type
FROM job_postings_fact
LIMIT 1;


-- ============================================================
-- TOPIC 2B: DDL / DML — CREATE, INSERT, UPDATE, DELETE, MERGE
-- Timestamp: ~5:00
-- ============================================================

-- PRACTICE Q6: CREATE a new table to store top Data Engineer skills.
-- ▶ ANSWER:
CREATE TABLE IF NOT EXISTS top_de_skills (
    skill_id   INTEGER PRIMARY KEY,
    skill_name VARCHAR,
    skill_type VARCHAR,
    demand     INTEGER
);

-- PRACTICE Q7: INSERT sample rows into the top_de_skills table.
-- ▶ ANSWER:
INSERT INTO top_de_skills (skill_id, skill_name, skill_type, demand)
VALUES
    (1, 'SQL',     'programming', 29000),
    (2, 'Python',  'programming', 29000),
    (3, 'AWS',     'cloud',       17000),
    (4, 'Azure',   'cloud',       13000),
    (5, 'Spark',   'libraries',   12000);

-- PRACTICE Q8: INSERT into top_de_skills using a SELECT from skills_dim (populate from real data).
-- ▶ ANSWER:
INSERT INTO top_de_skills (skill_id, skill_name, skill_type, demand)
SELECT
    sd.skill_id,
    sd.skills,
    sd.type,
    COUNT(sjd.job_id) AS demand
FROM skills_dim AS sd
JOIN skills_job_dim AS sjd ON sd.skill_id = sjd.skill_id
JOIN job_postings_fact AS jpf ON sjd.job_id = jpf.job_id
WHERE jpf.job_title_short = 'Data Engineer'
GROUP BY sd.skill_id, sd.skills, sd.type
ORDER BY demand DESC
LIMIT 10;

-- PRACTICE Q9: UPDATE the demand for 'SQL' in top_de_skills.
-- ▶ ANSWER:
UPDATE top_de_skills
SET demand = 30000
WHERE skill_name = 'SQL';

-- PRACTICE Q10: DELETE skills of type 'other' from top_de_skills.
-- ▶ ANSWER:
DELETE FROM top_de_skills
WHERE skill_type = 'other';

-- PRACTICE Q11: DROP the top_de_skills table (cleanup).
-- ▶ ANSWER:
DROP TABLE IF EXISTS top_de_skills;

-- PRACTICE Q12: CREATE TABLE with idempotency (safe to run multiple times).
-- ▶ ANSWER:
DROP TABLE IF EXISTS staging_jobs;
CREATE TABLE staging_jobs (
    job_id         INTEGER PRIMARY KEY,
    job_title      VARCHAR,
    company_name   VARCHAR,
    salary         DOUBLE,
    loaded_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ============================================================
-- TOPIC 2C: SUBQUERIES & CTEs (Common Table Expressions)
-- Timestamp: ~5:45
-- ============================================================

-- PRACTICE Q13: Use a subquery to find jobs with salary above the overall average.
-- ▶ ANSWER:
SELECT
    job_title_short,
    salary_year_avg
FROM job_postings_fact
WHERE salary_year_avg > (
    SELECT AVG(salary_year_avg)
    FROM job_postings_fact
    WHERE salary_year_avg IS NOT NULL
)
ORDER BY salary_year_avg DESC
LIMIT 20;

-- PRACTICE Q14: Rewrite Q13 using a CTE instead of a subquery.
-- ▶ ANSWER:
WITH avg_salary AS (
    SELECT AVG(salary_year_avg) AS overall_avg
    FROM job_postings_fact
    WHERE salary_year_avg IS NOT NULL
)
SELECT
    jpf.job_title_short,
    jpf.salary_year_avg
FROM job_postings_fact AS jpf
CROSS JOIN avg_salary
WHERE jpf.salary_year_avg > avg_salary.overall_avg
ORDER BY jpf.salary_year_avg DESC
LIMIT 20;

-- PRACTICE Q15: CTE to find the top 10 most in-demand skills for Data Engineer, then filter by skill_type = 'programming'.
-- ▶ ANSWER:
WITH de_skill_demand AS (
    SELECT
        sd.skills,
        sd.type,
        COUNT(jpf.job_id) AS demand_count
    FROM job_postings_fact AS jpf
    JOIN skills_job_dim AS sjd ON jpf.job_id = sjd.job_id
    JOIN skills_dim AS sd ON sjd.skill_id = sd.skill_id
    WHERE jpf.job_title_short = 'Data Engineer'
    GROUP BY sd.skills, sd.type
    ORDER BY demand_count DESC
    LIMIT 10
)
SELECT *
FROM de_skill_demand
WHERE type = 'programming';

-- PRACTICE Q16: Multiple CTEs — combine demand and salary data per skill.
-- ▶ ANSWER:
WITH skill_demand AS (
    SELECT
        sd.skills,
        COUNT(jpf.job_id) AS demand_count
    FROM job_postings_fact AS jpf
    JOIN skills_job_dim AS sjd ON jpf.job_id = sjd.job_id
    JOIN skills_dim AS sd ON sjd.skill_id = sd.skill_id
    WHERE jpf.job_title_short = 'Data Engineer'
    GROUP BY sd.skills
),
skill_salary AS (
    SELECT
        sd.skills,
        ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary
    FROM job_postings_fact AS jpf
    JOIN skills_job_dim AS sjd ON jpf.job_id = sjd.job_id
    JOIN skills_dim AS sd ON sjd.skill_id = sd.skill_id
    WHERE jpf.job_title_short = 'Data Engineer'
        AND jpf.salary_year_avg IS NOT NULL
    GROUP BY sd.skills
)
SELECT
    sd.skills,
    sd.demand_count,
    ss.median_salary
FROM skill_demand AS sd
JOIN skill_salary AS ss ON sd.skills = ss.skills
ORDER BY sd.demand_count DESC
LIMIT 15;


-- ============================================================
-- TOPIC 2D: CASE EXPRESSIONS & CONDITIONAL LOGIC
-- Timestamp: ~6:15
-- ============================================================

-- PRACTICE Q17: Add a salary_tier column based on annual salary range.
-- ▶ ANSWER:
SELECT
    job_title_short,
    salary_year_avg,
    CASE
        WHEN salary_year_avg >= 200000 THEN 'Top Tier (200k+)'
        WHEN salary_year_avg >= 150000 THEN 'High (150k–200k)'
        WHEN salary_year_avg >= 100000 THEN 'Mid (100k–150k)'
        WHEN salary_year_avg >= 50000  THEN 'Entry (50k–100k)'
        ELSE 'Below 50k or Unknown'
    END AS salary_tier
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 20;

-- PRACTICE Q18: Use CASE to label jobs as 'Remote' or 'On-Site'.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location,
    CASE
        WHEN job_work_from_home = TRUE THEN 'Remote'
        ELSE 'On-Site'
    END AS work_type
FROM job_postings_fact
LIMIT 20;

-- PRACTICE Q19: Count jobs per work type using CASE inside aggregate (pivot-style).
-- ▶ ANSWER:
SELECT
    job_title_short,
    COUNT(CASE WHEN job_work_from_home = TRUE THEN 1 END)  AS remote_count,
    COUNT(CASE WHEN job_work_from_home = FALSE THEN 1 END) AS on_site_count,
    COUNT(*) AS total_count
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY total_count DESC;


-- ============================================================
-- TOPIC 2E: DATE FUNCTIONS & TIME ZONE HANDLING
-- Timestamp: ~6:45
-- ============================================================

-- PRACTICE Q20: Extract year, month, and day from job_posted_date.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_posted_date,
    EXTRACT(YEAR  FROM job_posted_date) AS year,
    EXTRACT(MONTH FROM job_posted_date) AS month,
    EXTRACT(DAY   FROM job_posted_date) AS day
FROM job_postings_fact
LIMIT 10;

-- PRACTICE Q21: Count job postings by month (all years combined).
-- ▶ ANSWER:
SELECT
    EXTRACT(MONTH FROM job_posted_date) AS month_num,
    COUNT(*) AS job_count
FROM job_postings_fact
WHERE job_posted_date IS NOT NULL
GROUP BY month_num
ORDER BY month_num;

-- PRACTICE Q22: Use DATE_TRUNC to group postings by month-year.
-- ▶ ANSWER:
SELECT
    DATE_TRUNC('month', job_posted_date)::DATE AS month_start,
    job_title_short,
    COUNT(*) AS job_count
FROM job_postings_fact
WHERE job_posted_date IS NOT NULL
GROUP BY month_start, job_title_short
ORDER BY month_start DESC, job_count DESC
LIMIT 20;

-- PRACTICE Q23: Find jobs posted in the last quarter of the year (Oct–Dec).
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_posted_date
FROM job_postings_fact
WHERE EXTRACT(MONTH FROM job_posted_date) IN (10, 11, 12)
LIMIT 20;

-- PRACTICE Q24: Find how many days ago each job was posted (relative to 2025-01-01).
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_posted_date,
    DATE_DIFF('day', job_posted_date::DATE, DATE '2025-01-01') AS days_ago
FROM job_postings_fact
WHERE job_posted_date IS NOT NULL
ORDER BY days_ago ASC
LIMIT 10;


-- ============================================================
-- TOPIC 2F: WINDOW FUNCTIONS & RANKING
-- Timestamp: ~7:30
-- ============================================================

-- PRACTICE Q25: Rank Data Engineer jobs by salary using RANK().
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_title,
    salary_year_avg,
    RANK() OVER (ORDER BY salary_year_avg DESC) AS salary_rank
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
    AND salary_year_avg IS NOT NULL
LIMIT 20;

-- PRACTICE Q26: Rank jobs by salary WITHIN each job_title_short category (PARTITION BY).
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_title,
    salary_year_avg,
    RANK() OVER (
        PARTITION BY job_title_short
        ORDER BY salary_year_avg DESC
    ) AS rank_within_category
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
ORDER BY job_title_short, rank_within_category
LIMIT 30;

-- PRACTICE Q27: Use ROW_NUMBER() to get the single highest-paying job per title.
-- ▶ ANSWER:
WITH ranked_jobs AS (
    SELECT
        job_title_short,
        job_title,
        salary_year_avg,
        ROW_NUMBER() OVER (
            PARTITION BY job_title_short
            ORDER BY salary_year_avg DESC
        ) AS rn
    FROM job_postings_fact
    WHERE salary_year_avg IS NOT NULL
)
SELECT
    job_title_short,
    job_title,
    salary_year_avg
FROM ranked_jobs
WHERE rn = 1
ORDER BY salary_year_avg DESC;

-- PRACTICE Q28: Calculate running total of job postings by month for Data Engineer.
-- ▶ ANSWER:
WITH monthly_counts AS (
    SELECT
        DATE_TRUNC('month', job_posted_date)::DATE AS month_start,
        COUNT(*) AS monthly_jobs
    FROM job_postings_fact
    WHERE job_title_short = 'Data Engineer'
        AND job_posted_date IS NOT NULL
    GROUP BY month_start
)
SELECT
    month_start,
    monthly_jobs,
    SUM(monthly_jobs) OVER (ORDER BY month_start) AS running_total
FROM monthly_counts
ORDER BY month_start;

-- PRACTICE Q29: Use LAG() to compare each month's job count with the prior month.
-- ▶ ANSWER:
WITH monthly_counts AS (
    SELECT
        DATE_TRUNC('month', job_posted_date)::DATE AS month_start,
        COUNT(*) AS monthly_jobs
    FROM job_postings_fact
    WHERE job_title_short = 'Data Engineer'
        AND job_posted_date IS NOT NULL
    GROUP BY month_start
)
SELECT
    month_start,
    monthly_jobs,
    LAG(monthly_jobs) OVER (ORDER BY month_start) AS prev_month_jobs,
    monthly_jobs - LAG(monthly_jobs) OVER (ORDER BY month_start) AS month_over_month_change
FROM monthly_counts
ORDER BY month_start;

-- PRACTICE Q30: Calculate the PERCENTILE of each skill's demand count.
-- ▶ ANSWER:
WITH skill_demand AS (
    SELECT
        sd.skills,
        COUNT(*) AS demand_count
    FROM skills_dim AS sd
    JOIN skills_job_dim AS sjd ON sd.skill_id = sjd.skill_id
    JOIN job_postings_fact AS jpf ON sjd.job_id = jpf.job_id
    WHERE jpf.job_title_short = 'Data Engineer'
    GROUP BY sd.skills
)
SELECT
    skills,
    demand_count,
    PERCENT_RANK() OVER (ORDER BY demand_count) AS pct_rank,
    NTILE(4) OVER (ORDER BY demand_count)        AS quartile
FROM skill_demand
ORDER BY demand_count DESC
LIMIT 20;


-- ============================================================
-- TOPIC 2G: NESTED DATA — ARRAYS, STRUCTS, JSON
-- Timestamp: ~8:30
-- ============================================================

-- PRACTICE Q31: Aggregate all skills for each job into an ARRAY.
-- ▶ ANSWER:
SELECT
    jpf.job_id,
    jpf.job_title_short,
    ARRAY_AGG(sd.skills) AS skills_list
FROM job_postings_fact AS jpf
JOIN skills_job_dim AS sjd ON jpf.job_id = sjd.job_id
JOIN skills_dim AS sd ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
GROUP BY jpf.job_id, jpf.job_title_short
LIMIT 10;

-- PRACTICE Q32: Create a STRUCT combining skill name and type per job posting.
-- ▶ ANSWER:
SELECT
    jpf.job_id,
    jpf.job_title_short,
    ARRAY_AGG(
        STRUCT_PACK(
            type  := sd.type,
            name  := sd.skills
        )
    ) AS skills_and_types
FROM job_postings_fact AS jpf
JOIN skills_job_dim AS sjd ON jpf.job_id = sjd.job_id
JOIN skills_dim AS sd ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
GROUP BY jpf.job_id, jpf.job_title_short
LIMIT 5;

-- PRACTICE Q33: Use UNNEST to expand an array column back into rows.
-- ▶ ANSWER:
WITH job_skills AS (
    SELECT
        jpf.job_id,
        jpf.job_title_short,
        ARRAY_AGG(sd.skills) AS skills_array
    FROM job_postings_fact AS jpf
    JOIN skills_job_dim AS sjd ON jpf.job_id = sjd.job_id
    JOIN skills_dim AS sd ON sjd.skill_id = sd.skill_id
    GROUP BY jpf.job_id, jpf.job_title_short
    LIMIT 5
)
SELECT
    job_id,
    job_title_short,
    UNNEST(skills_array) AS individual_skill
FROM job_skills;


-- ============================================================
-- TOPIC 2H: TEXT & NULL HANDLING FUNCTIONS
-- Timestamp: ~9:15
-- ============================================================

-- PRACTICE Q34: Use COALESCE to replace NULL salaries with 0.
-- ▶ ANSWER:
SELECT
    job_title_short,
    salary_year_avg,
    COALESCE(salary_year_avg, 0) AS salary_with_default
FROM job_postings_fact
LIMIT 10;

-- PRACTICE Q35: Use NULLIF to treat 'Anywhere' location as NULL.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location,
    NULLIF(job_location, 'Anywhere') AS specific_location
FROM job_postings_fact
LIMIT 15;

-- PRACTICE Q36: Use UPPER, LOWER, and LENGTH on skill names.
-- ▶ ANSWER:
SELECT
    skills,
    UPPER(skills)  AS skills_upper,
    LOWER(skills)  AS skills_lower,
    LENGTH(skills) AS name_length
FROM skills_dim
LIMIT 15;

-- PRACTICE Q37: Use TRIM to remove whitespace, and REPLACE to clean text.
-- ▶ ANSWER:
SELECT
    job_via,
    TRIM(job_via)                      AS trimmed_via,
    REPLACE(job_via, 'via ', '')       AS cleaned_via
FROM job_postings_fact
LIMIT 10;

-- PRACTICE Q38: Use CONCAT (or ||) to build a full location string.
-- ▶ ANSWER:
SELECT
    job_title_short,
    job_location || ', ' || job_country AS full_location
FROM job_postings_fact
WHERE job_location IS NOT NULL
    AND job_country IS NOT NULL
LIMIT 10;

-- PRACTICE Q39: Count how many jobs have NULL salaries vs. non-NULL salaries.
-- ▶ ANSWER:
SELECT
    job_title_short,
    COUNT(salary_year_avg)                        AS non_null_salary_count,
    COUNT(*) - COUNT(salary_year_avg)             AS null_salary_count,
    COUNT(*) AS total
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY total DESC;

-- PRACTICE Q40: Filter out rows where BOTH salary fields are NULL.
-- ▶ ANSWER:
SELECT
    job_title_short,
    salary_year_avg,
    salary_hour_avg
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
   OR salary_hour_avg IS NOT NULL
LIMIT 20;

-- ============================================================
-- END OF SECTION 2: PRODUCTION SQL PRACTICE
-- ============================================================
