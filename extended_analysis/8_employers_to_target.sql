/*
Question 8- Which companies hire the most Data Analysts, and do they pay above the market average?	
Why this matters? This gives us a target employer list.	We can then prioritise applying to these companies.	
*/

WITH company_stats AS (

    SELECT
        c.company_id,
        c.name,
        COUNT(*) AS total_postings,
        COUNT(j.salary_year_avg) AS postings_with_salary,
        ROUND(AVG(j.salary_year_avg),0) AS avg_company_salary
    FROM job_postings_fact AS j
    INNER JOIN company_dim AS c
    ON j.company_id =  c.company_id

    WHERE j.job_title_short = 'Data Analyst'
    GROUP BY c.company_id, c.name
),

market AS (
    SELECT ROUND(AVG(salary_year_avg),0) AS market_avg_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst' AND
        salary_year_avg IS NOT NULL
)

SELECT 
    cs.company_id,
    cs.name,
    cs.total_postings,
    cs.postings_with_salary,
    cs.avg_company_salary,
    m.market_avg_salary,
    cs.avg_company_salary - m.market_avg_salary AS diff_vs_market
FROM company_stats AS cs
CROSS JOIN market AS m

WHERE cs.postings_with_salary >= 3        -- minimum sample so one posting doesn't skew the average
  AND cs.avg_company_salary > m.market_avg_salary
ORDER BY cs.total_postings DESC, cs.avg_company_salary DESC
LIMIT 10;
