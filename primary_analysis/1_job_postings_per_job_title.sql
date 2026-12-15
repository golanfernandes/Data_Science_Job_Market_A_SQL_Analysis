-- Q1) How many job postings are in the dataset for each job title? Sort from most to fewest.

SELECT 
    job_title_short,
    COUNT(*) AS job_count
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY job_count DESC;
