SELECT
    job_id,
    job_title,
    name AS company_name,
    jpf.location AS company_location,
FROM 
    job_postings_fact AS jpf
inner JOIN  company_dim AS cd
    on jpf.company_id = cd.company_id;

SELECT 
    jpf.job_id,
    jpf.job_title,
from job_postings_fact AS jpf
inner JOIN skill_job_dim AS SK
    on jpf.company_id = cd.company_id
left JOIN skills_dim AS sd
    on SK.skill_id = sd.skill_id
Limit 10;

EXPLAIN ANALYSE
SELECT 
    cd.name AS company_name,
    COUNT(jpf.job_id) AS postings_count
FROM 
    job_postings_fact AS jpf
LEFT JOIN company_dim AS cd
    ON jpf.company_id = cd.company_id
WHERE jpf.job_country = 'United States'
GROUP BY cd.name
HAVING COUNT(jpf.job_id) > 3000
ORDER BY postings_count DESC
LIMIT 10;

SELECT DISTINCT 
FROM;

