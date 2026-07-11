-- ============================================================
-- SQL FOR DATA ENGINEERING — PROJECT 1: EXPLORATORY DATA ANALYSIS
-- Luke Barousse | Course Timestamp: ~10:30 – ~13:00
-- Source: https://github.com/lukebarousse/SQL_Data_Engineering_Course/tree/main/Projects/1_EDA
-- ============================================================
-- OBJECTIVE: Answer 3 key questions about the Data Engineer job market
--   Q1. Which skills are MOST IN-DEMAND for remote Data Engineer roles?
--   Q2. Which skills command the HIGHEST SALARIES?
--   Q3. What is the OPTIMAL skill set (best balance of demand + salary)?
-- ============================================================
-- DATABASE SCHEMA USED:
--   job_postings_fact  ← fact table (job postings)
--   company_dim        ← dimension (company info)
--   skills_dim         ← dimension (skill catalog)
--   skills_job_dim     ← bridge table (job ↔ skill, many-to-many)
-- ============================================================


-- ============================================================
-- QUERY 1: Top 10 Most In-Demand Skills for Remote Data Engineers
-- File: 01_top_demanded_skills.sql
-- ============================================================
-- QUESTION: Which skills appear most often in remote Data Engineer job postings?
-- APPROACH: JOIN fact → bridge → skills, filter remote + Data Engineer,
--           COUNT occurrences, sort descending.
-- KEY FINDINGS:
--   • SQL and Python dominate (~29,000 postings each)
--   • AWS and Azure are critical cloud platforms
--   • Apache Spark leads big data tools

SELECT
    sd.skills,
    COUNT(jpf.*) AS demand_count
FROM job_postings_fact jpf
INNER JOIN skills_job_dim sjd ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = True
GROUP BY
    sd.skills
ORDER BY
    demand_count DESC
LIMIT 10;


-- ============================================================
-- QUERY 2: Top 25 Highest-Paying Skills for Remote Data Engineers
-- File: 02_top_paying_skills.sql
-- ============================================================
-- QUESTION: Which skills are associated with the highest median salaries?
--           (Only skills with at least 100 job postings for statistical reliability)
-- APPROACH: JOIN tables, filter remote Data Engineer with salary data,
--           compute MEDIAN salary per skill, apply HAVING >= 100 count threshold.
-- KEY FINDINGS:
--   • Rust commands highest median (~$210K) but low volume
--   • Terraform and Golang match Rust salary with much higher demand
--   • Airflow and Kubernetes: high salary + strong market presence

SELECT
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary,
    COUNT(jpf.*) AS skill_count
FROM job_postings_fact jpf
INNER JOIN skills_job_dim sjd ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = True
GROUP BY
    sd.skills
HAVING
    COUNT(sd.skills) >= 100
ORDER BY
    median_salary DESC
LIMIT 25;


-- ============================================================
-- QUERY 3: Optimal Skills — Best Balance of Demand AND Salary
-- File: 03_optimal_skills.sql
-- ============================================================
-- QUESTION: What is the single best skill to learn that balances
--           both high demand (job availability) and high salary?
-- APPROACH: Compute an "optimal score" = LN(demand) × median_salary / 1,000,000
--           Using natural log normalizes demand (avoids SQL/Python drowning out others).
--           Threshold: only skills with >= 100 postings, salary not NULL, remote only.
-- KEY FINDINGS:
--   • SQL and Python still score highly due to massive demand
--   • Terraform, Kubernetes, dbt score well on the combined metric
--   • LN transformation prevents demand from fully overshadowing salary

SELECT
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 1) AS median_salary,
    COUNT(jpf.*) AS demand_count,
    ROUND(LN(COUNT(jpf.*)), 1) AS ln_demand_count,
    ROUND((LN(COUNT(jpf.*)) * MEDIAN(jpf.salary_year_avg))/1_000_000, 2) AS optimal_score
FROM job_postings_fact jpf
INNER JOIN skills_job_dim sjd ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.salary_year_avg IS NOT NULL
    AND jpf.job_work_from_home = True
GROUP BY
    sd.skills
HAVING
    COUNT(sjd.job_id) >= 100
ORDER BY
    optimal_score DESC
LIMIT 25;


-- ============================================================
-- BONUS QUERIES (Self-Study Extension)
-- ============================================================

-- BONUS Q1: Same as Query 1, but for ALL Data Engineer roles (not just remote).
SELECT
    sd.skills,
    COUNT(jpf.*) AS demand_count
FROM job_postings_fact jpf
INNER JOIN skills_job_dim sjd ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
GROUP BY sd.skills
ORDER BY demand_count DESC
LIMIT 10;

-- BONUS Q2: Break down top skills by skill TYPE (programming, cloud, libraries, etc.).
SELECT
    sd.type     AS skill_type,
    sd.skills,
    COUNT(jpf.job_id) AS demand_count
FROM job_postings_fact jpf
INNER JOIN skills_job_dim sjd ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = TRUE
GROUP BY sd.type, sd.skills
ORDER BY sd.type, demand_count DESC;

-- BONUS Q3: Which companies hire the most remote Data Engineers?
SELECT
    cd.name  AS company_name,
    COUNT(*) AS de_job_count
FROM job_postings_fact jpf
INNER JOIN company_dim cd ON jpf.company_id = cd.company_id
WHERE jpf.job_title_short = 'Data Engineer'
    AND jpf.job_work_from_home = TRUE
GROUP BY cd.name
ORDER BY de_job_count DESC
LIMIT 15;
