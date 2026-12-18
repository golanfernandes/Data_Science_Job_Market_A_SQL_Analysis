-- Q1) What are the most popular Data job titles? Sort from most to fewest.

SELECT 
    job_title_short,
    COUNT(*) AS job_count
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY job_count DESC;
