/*
Question 9- How does posting demand change month by month for each job role?
*/

WITH monthly_demand AS (
    SELECT job_title_short,
           DATE_TRUNC('month', job_posted_date)::DATE AS posting_month,
           COUNT(*) AS postings
    FROM job_postings_fact
    GROUP BY job_title_short, DATE_TRUNC('month', job_posted_date)
),
with_prev AS (
    SELECT *,
           LAG(postings) OVER (PARTITION BY job_title_short ORDER BY posting_month) AS prev_month_postings
    FROM monthly_demand
)
SELECT job_title_short, posting_month, postings, prev_month_postings,
       ROUND(100.0 * (postings - prev_month_postings) / NULLIF(prev_month_postings, 0), 1) AS mom_pct_change
FROM with_prev
WHERE job_title_short IN ('Data Analyst', 'Data Scientist', 'Data Engineer')
ORDER BY job_title_short, posting_month;

/*
1. I used DATE_TRUNC('month', job_posted_date) as it rounds each posting's timestamp down to the first day of its month. (For example- 2023-09-25 17:46:06 becomes 2023-09-01 00:00:00. Every posting in September now has the same value.)

2. ::DATE in PostgreSQL drops the time part, so you see 2023-09-01 instead of 2023-09-01 00:00:00.

3. GROUP BY job_title_short, DATE_TRUNC('month', job_posted_date) puts postings into one group per role and month.

4. COUNT(*) counts the postings in each group.
*/