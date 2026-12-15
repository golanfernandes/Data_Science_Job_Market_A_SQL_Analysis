-- Q7) Which skills appear in the most remote Data Analyst postings? Show the top 5 with their counts.

SELECT s.skills, COUNT(*) AS postings
FROM job_postings_fact AS j
JOIN skills_job_dim AS sj ON sj.job_id = j.job_id
JOIN skills_dim AS s ON s.skill_id = sj.skill_id
WHERE j.job_title_short = 'Data Analyst'
  AND j.job_work_from_home = TRUE
GROUP BY s.skills
ORDER BY postings DESC
LIMIT 5;