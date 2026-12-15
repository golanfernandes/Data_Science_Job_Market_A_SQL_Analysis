-- Q6) Which 10 companies have the most job postings? Join to company_dim for the company name.

WITH company_job_count AS(
SELECT
        company_id,
        COUNT(*) AS total_jobs
FROM job_postings_fact
GROUP BY company_id
)

SELECT company_dim.name AS company_name,
        company_job_count.total_jobs
FROM company_dim
LEFT JOIN company_job_count
ON company_dim.company_id = company_job_count.company_id
ORDER BY total_jobs DESC
LIMIT 10;