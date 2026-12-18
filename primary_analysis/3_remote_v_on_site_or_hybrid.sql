-- Q3) How many postings are remote (job_work_from_home = true) and how many are not?

SELECT job_work_from_home AS is_remote, COUNT(*) AS postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY job_work_from_home
ORDER BY job_work_from_home DESC;