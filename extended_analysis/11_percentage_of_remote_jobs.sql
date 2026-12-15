/*
Q11: What share of postings are remote, by role and country?
- Remote = job_work_from_home is true
- Minimum 500 postings per role/country, so percentages are meaningful
*/

SELECT
    job_title_short,
    job_country,
    COUNT(*) AS total_postings,
    COUNT(*) FILTER (WHERE job_work_from_home) AS remote_postings,
    ROUND(100.0 * COUNT(*) FILTER (WHERE job_work_from_home) / COUNT(*), 1) AS remote_pct
FROM job_postings_fact
WHERE job_country IS NOT NULL
GROUP BY job_title_short, job_country
HAVING COUNT(*) >= 500
ORDER BY job_title_short, remote_pct DESC;