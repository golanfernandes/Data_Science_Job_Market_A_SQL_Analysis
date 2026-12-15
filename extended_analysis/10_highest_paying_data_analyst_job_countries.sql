/*
Q10: Which countries and cities have the highest-paying Data Analyst jobs,
and how do they compare to the global average?
- Only Data Analyst postings with a stated salary
- Minimum 10 salaried postings per location, so small samples don't skew the ranking
- 'Anywhere' (remote) is excluded from the city ranking because it is not a real city
*/

-- Calculate global average yearly salary for Data Analysts
WITH global_avg AS (
    SELECT ROUND(AVG(salary_year_avg), 0) AS global_avg_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
),

-- Calculate average yearly salary of Data Analysts grouped by Country
country_stats AS (
    SELECT
        'Country' AS level,
        job_country AS location,
        COUNT(*) AS salaried_postings,
        ROUND(AVG(salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
    GROUP BY job_country
    HAVING COUNT(*) >= 10
),

-- Calculate average yearly salary of Data Analysts grouped by City. Exclude remote job postings
city_stats AS (
    SELECT
        'City' AS level,
        job_location AS location,
        COUNT(*) AS salaried_postings,
        ROUND(AVG(salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
      AND job_location <> 'Anywhere'
    GROUP BY job_location
    HAVING COUNT(*) >= 10
),

--Stack country rows on top of city rows using UNION ALL
combined AS (
    SELECT * FROM country_stats
    UNION ALL
    SELECT * FROM city_stats
),

 
ranked AS (
    SELECT
        c.*,
        g.global_avg_salary,   -- CROSS JOIN attaches the single-row global average to every row
        c.avg_salary - g.global_avg_salary AS diff_vs_global,
        ROUND(100.0 * (c.avg_salary - g.global_avg_salary) / g.global_avg_salary, 1) AS pct_vs_global,
        RANK() OVER (PARTITION BY c.level ORDER BY c.avg_salary DESC) AS salary_rank
    FROM combined AS c
    CROSS JOIN global_avg AS g
)
SELECT *
FROM ranked
WHERE salary_rank <= 10
ORDER BY level, salary_rank;