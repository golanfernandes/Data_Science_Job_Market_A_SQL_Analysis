-- Q4) List the 10 highest-paying Data Analyst postings that have a stated salary, with the title, location and salary.

SELECT job_title, job_location, salary_year_avg
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
  AND salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 10;
