/*
Q12: Which job platforms (job_via) carry the best-paying Data Analyst jobs?
- Only postings with a stated salary
- Minimum 50 salaried postings per platform, so small platforms don't skew the ranking
*/

SELECT
    job_via,
    COUNT(*) AS salaried_postings,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_year_avg)::NUMERIC, 0) AS median_salary
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
  AND salary_year_avg IS NOT NULL
GROUP BY job_via
HAVING COUNT(*) >= 50
ORDER BY avg_salary DESC
LIMIT 10;