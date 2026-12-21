-- Q4) What are the 10 highest-paying Data Analyst postings with a stated salary?
-- Cleaning applied:
--   1. Keep only titles containing "analy" (drops mislabeled roles such as DBA or Research Scientist).
--   2. Exclude salaries above the 99th percentile of Data Analyst salaries (about $200k),
--      so extreme outliers like the $650k posting don't dominate the list.
--   3. DISTINCT collapses duplicate postings of the same job.

WITH salary_cap AS (
    SELECT
        PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY salary_year_avg) AS p99
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
)
SELECT DISTINCT
    j.job_title,
    c.name AS company_name,
    j.job_location,
    j.salary_year_avg
FROM job_postings_fact AS j
LEFT JOIN company_dim AS c
    ON j.company_id = c.company_id
CROSS JOIN salary_cap AS s
WHERE j.job_title_short = 'Data Analyst'
  AND j.salary_year_avg IS NOT NULL
  AND j.job_title ILIKE '%analy%'
  AND j.salary_year_avg <= s.p99
ORDER BY j.salary_year_avg DESC
LIMIT 10;