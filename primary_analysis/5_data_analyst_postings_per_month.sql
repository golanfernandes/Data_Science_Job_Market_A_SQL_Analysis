-- Q5) How many Data Analyst postings were posted in each month?

SELECT EXTRACT(MONTH FROM job_posted_date) AS month, COUNT(*) AS postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY month;