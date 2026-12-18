# Introduction JPG le male le parfum
This project explores the data analyst job market using SQL. It looks at top-paying roles, the skills those roles ask for, and which skills combine high demand with high pay. The goal is to show practical SQL skills: joins, CTEs, aggregations, filtering and clear, reproducible analysis.

The SQL queries are organised into three folders:

The first folder is Luke Barousse's Course content.
1. [SQL Course queries](/project_sql/)

I also performed additional analysis on the dataset, which includes-

2. [Primary Analysis](/primary_analysis/)
3. [Extended Analysis](/extended_analysis/)

This project uses a dataset offered by Luke Barousse and his team. This dataset was part of a course he was offering. The [project_sql](/project_sql/) folder contains SQL queries that answer questions from the course. I went further and perfomed a [Primary Analysis](primary_analysis/) and [Extended Analysis](extended_analysis/) to further derive insights and answer more questions.

# Background
I was looking for a good dataset for a SQL project. Thats when I came across Luke's course. His course dataset seemed perfect for generating insights as he had real life job data. I completed the course content and found myself going a few steps further to write more queries.

# Tools and Assets used
**SQL** was the language I coded in. **PostgreSQL** was the **RDBMS** I preferred as it was the easiest to pickup while learning. I used **VScode** as a code editor which I then connected to Postgress via **SQLtools** (by Matheus Teixeira).
I used Git and Github to showcase my project to the public. I would like to thank **Luke Barrouse** and his team for this dataset.

# The Analysis
Each query for this project is aimed at investigating speciffic aspects of the data analyst job market. 

## Primary Analysis
This is a folder for my foundational queries. I answer simple questions straight from the tables using filtering, grouping, sorting and basic aggregates, with no complicated joins, CTEs or window functions.

### 1. What are the most popular Data job titles?
This shows you the most popular job roles that companies hire for.
```SQL
SELECT 
    job_title_short,
    COUNT(*) AS job_count
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY job_count DESC;
```
![Most Popular Job Titles](/assets/primary_analysis_png/q01_postings_by_title.png)

### 2. What is the average yearly salary for Data Analyst jobs, and how does it compare with Data Scientist jobs?
This query compares the average yearly salary of Data Analysts, the entry point of the data career ladder, with Data Scientists, near the top of it. For anyone starting out in data, it gives a concrete picture of where the ladder can lead.
The gap between the two ($93,876 vs $135,929, about 45% more) shows the pay lift that comes with moving up from analysis to advanced modelling.
```sql
SELECT 
    job_title_short,
    ROUND(AVG(salary_year_avg),0)
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst' OR
      job_title_short = 'Data Scientist'
GROUP BY job_title_short;
```
![Data Analyst vs Data Scientist Yearly Salary](/assets/primary_analysis_png/q02_avg_salary_analyst_vs_scientist.png)


### 3. How many Data Analyst jobs are remote and how many are not?
```sql
SELECT job_work_from_home AS is_remote, COUNT(*) AS postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY job_work_from_home
ORDER BY job_work_from_home DESC;
```
![Remote vs Non_remote](/assets/primary_analysis_png/q03_remote_vs_onsite.png)

### 4. List the 10 highest-paying Data Analyst postings that have a stated salary, with the title, location and salary.
```sql
SELECT job_title, job_location, salary_year_avg
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
  AND salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 10;
```
![Top Ten Data Analyst Jobs](/assets/primary_analysis_png/q04_top_paying_analyst_jobs.png)

### 5. How many Data Analyst postings were posted in each month?
```sql
SELECT EXTRACT(MONTH FROM job_posted_date) AS month, COUNT(*) AS postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY month;
```
![Data analyst Postings per month](/assets/primary_analysis_png/q05_analyst_postings_by_month.png)

### 6. Which 10 companies have the most job postings? Join to company_dim for the company name.
```sql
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
```
![Top 10 employers](/assets/primary_analysis_png/q06_top_companies.png)

### 7. Which skills appear in the most remote Data Analyst postings? Show the top 5 with their counts.
```sql
SELECT s.skills, COUNT(*) AS postings
FROM job_postings_fact AS j
JOIN skills_job_dim AS sj ON sj.job_id = j.job_id
JOIN skills_dim AS s ON s.skill_id = sj.skill_id
WHERE j.job_title_short = 'Data Analyst'
  AND j.job_work_from_home = TRUE
GROUP BY s.skills
ORDER BY postings DESC
LIMIT 5;
```
![In-demand Data Analyst Skills](/assets/primary_analysis_png/q07_top_skills_remote_analyst.png)

## Extended Analysis
My harder, multi-step questions. I used multi-table joins, CTEs and window functions to compare against benchmarks like the market average and turn the results into decisions, such as a target employer list.

### 8. Which companies hire the most Data Analysts, and do they pay above the market average?	
Why this matters? This gives us a target employer list.	We can then prioritise applying to these companies.	

```sql
WITH company_stats AS (

    SELECT
        c.company_id,
        c.name,
        COUNT(*) AS total_postings,
        COUNT(j.salary_year_avg) AS postings_with_salary,
        ROUND(AVG(j.salary_year_avg),0) AS avg_company_salary
    FROM job_postings_fact AS j
    INNER JOIN company_dim AS c
    ON j.company_id =  c.company_id

    WHERE j.job_title_short = 'Data Analyst'
    GROUP BY c.company_id, c.name
),

market AS (
    SELECT ROUND(AVG(salary_year_avg),0) AS market_avg_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst' AND
        salary_year_avg IS NOT NULL
)

SELECT 
    cs.company_id,
    cs.name,
    cs.total_postings,
    cs.postings_with_salary,
    cs.avg_company_salary,
    m.market_avg_salary,
    cs.avg_company_salary - m.market_avg_salary AS diff_vs_market
FROM company_stats AS cs
CROSS JOIN market AS m

WHERE cs.postings_with_salary >= 3        -- minimum sample so one posting doesn't skew the average
  AND cs.avg_company_salary > m.market_avg_salary
ORDER BY cs.total_postings DESC, cs.avg_company_salary DESC
LIMIT 10;
```

![top_companies_for_data_analyst](/assets/extended_analysis_png/q08_employers_to_target.png)

### 9. How does posting demand change month by month for each job role?
This gives us an idea of which time of the year is the best time to apply for data jobs.
```SQL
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
```
![job_posting_demand_change_by_month](/assets/extended_analysis_png/q09_job_demand_changes_by_month.png)

Here's what I did:
1. I used DATE_TRUNC('month', job_posted_date) as it rounds each posting's timestamp down to the first day of its month. (For example- 2023-09-25 17:46:06 becomes 2023-09-01 00:00:00. Every posting in September now has the same value.)

2. ::DATE in PostgreSQL drops the time part, so you see 2023-09-01 instead of 2023-09-01 00:00:00.

3. GROUP BY job_title_short, DATE_TRUNC('month', job_posted_date) puts postings into one group per role and month.

4. COUNT(*) counts the postings in each group.

### 10. Which countries and cities have the highest-paying Data Analyst jobs,and how do they compare to the global average?
This would give us the top cities for job seekers to move to advance their the data science careers.
- I only chose Data Analyst postings with a stated salary, to avoid nulls
- Minimum 10 salaried postings per location, so small samples don't skew the ranking
- 'Anywhere' (remote) is excluded from the city ranking because it is not a real city

```sql
-- Calculate global average yearly salary for Data Analysts
WITH global_avg AS (
    SELECT ROUND(AVG(salary_year_avg), 0) AS global_avg_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
),

-- Calculate average yearly salary of Data Analysts grouped by Country
country_stats AS (
    SELECT
        'Country' AS level,
        job_country AS location,
        COUNT(*) AS salaried_postings,
        ROUND(AVG(salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
    GROUP BY job_country
    HAVING COUNT(*) >= 10
),

-- Calculate average yearly salary of Data Analysts grouped by City. Exclude remote job postings
city_stats AS (
    SELECT
        'City' AS level,
        job_location AS location,
        COUNT(*) AS salaried_postings,
        ROUND(AVG(salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
      AND job_location <> 'Anywhere'
    GROUP BY job_location
    HAVING COUNT(*) >= 10
),

--Stack country rows on top of city rows using UNION ALL
combined AS (
    SELECT * FROM country_stats
    UNION ALL
    SELECT * FROM city_stats
),

 
ranked AS (
    SELECT
        c.*,
        g.global_avg_salary,   -- CROSS JOIN attaches the single-row global average to every row
        c.avg_salary - g.global_avg_salary AS diff_vs_global,
        ROUND(100.0 * (c.avg_salary - g.global_avg_salary) / g.global_avg_salary, 1) AS pct_vs_global,
        RANK() OVER (PARTITION BY c.level ORDER BY c.avg_salary DESC) AS salary_rank
    FROM combined AS c
    CROSS JOIN global_avg AS g
)
SELECT *
FROM ranked
WHERE salary_rank <= 10
ORDER BY level, salary_rank;
```
![highest_paying_jobs_country_vs_city](/assets/extended_analysis_png/q10_highest_paying_data_analyst_job_countries.png)


### 11. What share of postings are remote, by role and country?
- Remote = job_work_from_home is true
- Minimum 500 postings per role/country, so percentages are meaningful

```sql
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
```
![remote_postings_by_role_and_country](/assets/extended_analysis_png/q11_percentage_of_remote_jobs.png)


### 12. Which job platforms carry the best-paying Data Analyst jobs?
- Only postings with a stated salary
- Minimum 50 salaried postings per platform, so small platforms don't skew the ranking
```sql
SELECT
    job_via,
    COUNT(*) AS salaried_postings,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_year_avg)::NUMERIC, 0) AS median_salary
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
  AND salary_year_avg IS NOT NULL
GROUP BY job_via
HAVING COUNT(*) >= 50
ORDER BY avg_salary DESC
LIMIT 10;
```
![best_job_playforms_data_analyst](/assets/extended_analysis_png/q12_best_paying_job_platforms.png)

## SQL Course Queries
### 1. Top Paying Data Analyst Jobs
To identify the highest paying roles, I filtered data analyst positions by average yearly salary, and location, focussing on remote jobs.

```SQL
SELECT 
    job_id,
    job_title,
    company_dim.name AS company_name,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date

FROM job_postings_fact
LEFT JOIN company_dim
ON job_postings_fact.company_id = company_dim.company_id

WHERE
    job_title_short = 'Data Analyst' AND
    job_location = 'Anywhere' AND
    salary_year_avg IS NOT NULL
ORDER BY 
    salary_year_avg DESC
LIMIT 10;
```
### 2. Skills for Top paying remote Data Analyst jobs.


```sql
WITH top_paying_jobs AS (

    SELECT 
        job_id,
        job_title_short,
        job_title,
        salary_year_avg

    FROM job_postings_fact
    LEFT JOIN company_dim
    ON job_postings_fact.company_id = company_dim.company_id

    WHERE
        job_title_short = 'Data Analyst' AND
        job_location = 'Anywhere' AND
        salary_year_avg IS NOT NULL
    ORDER BY 
        salary_year_avg DESC
    LIMIT 10
)

SELECT 
    top_paying_jobs.*,
    skills
FROM top_paying_jobs

INNER JOIN skills_job_dim
ON top_paying_jobs.job_id = skills_job_dim.job_id

INNER JOIN skills_dim
ON skills_job_dim.skill_id = skills_dim.skill_id

ORDER BY salary_year_avg DESC
```
![Skills for top paying data jobs](/assets/project_sql_png/q2_top_paying_job_skills.png)


### 3. Top 5 in-demand Data Analyst skills

```sql
SELECT 
    skills,
    COUNT(skills_job_dim.job_id) AS demand_count
FROM job_postings_fact

INNER JOIN skills_job_dim
ON job_postings_fact.job_id = skills_job_dim.job_id

INNER JOIN skills_dim
ON skills_job_dim.skill_id = skills_dim.skill_id

WHERE job_title_short = 'Data Analyst' 

GROUP BY skills
ORDER BY demand_count DESC
LIMIT 5;
```
![top in-demand data analyst skills](/assets/project_sql_png/q3_top_in_demand_skills.png)

### 4. Top-paying Skills based on Salary

```sql
SELECT skills,
       ROUND(AVG(salary_year_avg),0) AS avg_salary

FROM job_postings_fact

INNER JOIN skills_job_dim
ON job_postings_fact.job_id = skills_job_dim.job_id

INNER JOIN skills_dim
ON skills_job_dim.skill_id = skills_dim.skill_id

WHERE job_title_short = 'Data Analyst' AND
        salary_year_avg IS NOT NULL

GROUP BY 
    skills
ORDER BY 
    avg_salary DESC
LIMIT 25;
```
![Top-paying Skills based on Salary](/assets/project_sql_png/q4_top_paying_skills.png)

As we can see the top paying jobs have more rarely known skills. This because employers are willing to pay more for rare skills.

### 5. Most optimal skills to learn

```sql
WITH skills_demand AS (
    SELECT
        skills_dim.skill_id,
        skills_dim.skills,
        COUNT(skills_job_dim.job_id) AS demand_count
    FROM job_postings_fact
    INNER JOIN skills_job_dim
        ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim
        ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE
        job_title_short = 'Data Analyst'
        AND salary_year_avg IS NOT NULL
        AND job_work_from_home = TRUE
    GROUP BY skills_dim.skill_id, skills_dim.skills
),
average_salary AS (
    SELECT
        skills_job_dim.skill_id,
        ROUND(AVG(salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact
    INNER JOIN skills_job_dim
        ON job_postings_fact.job_id = skills_job_dim.job_id
    WHERE
        job_title_short = 'Data Analyst'
        AND salary_year_avg IS NOT NULL
        AND job_work_from_home = TRUE
    GROUP BY skills_job_dim.skill_id
)
SELECT
    skills_demand.skill_id,
    skills_demand.skills,
    demand_count,
    avg_salary
FROM skills_demand
INNER JOIN average_salary
    ON skills_demand.skill_id = average_salary.skill_id
WHERE demand_count > 10
ORDER BY avg_salary DESC, demand_count DESC
LIMIT 25;

-- REWRITING the query more concisely

SELECT
    skills_dim.skill_id,
    skills_dim.skills,
    COUNT(skills_job_dim.job_id) AS demand_count,
    ROUND(AVG(job_postings_fact.salary_year_avg),0) AS avg_salary

FROM job_postings_fact

INNER JOIN skills_job_dim 
ON job_postings_fact.job_id = skills_job_dim.job_id

INNER JOIN skills_dim 
ON skills_job_dim.skill_id = skills_dim.skill_id

WHERE
    job_title_short = 'Data Analyst' 
    AND salary_year_avg IS NOT NULL 
    AND job_work_from_home = TRUE

GROUP BY skills_dim.skill_id
HAVING COUNT(skills_job_dim.job_id)>10
ORDER BY
    avg_salary DESC,
    demand_count DESC
LIMIT 25;
```

![mostly optimal skills to learn](/assets/project_sql_png/q5_optimal_skills.png)

# What I learned
There we a couple of functions that I had never used before such as DATE_TRUNC

# Conclusion
