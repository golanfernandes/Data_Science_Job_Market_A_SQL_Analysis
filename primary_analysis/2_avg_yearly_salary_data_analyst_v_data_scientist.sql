-- Q2) What is the average salary_year_avg for Data Analyst jobs, and how does it compare with Data Scientist jobs?

SELECT 
    job_title_short,
    ROUND(AVG(salary_year_avg),0)
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst' OR
      job_title_short = 'Data Scientist'
GROUP BY job_title_short;