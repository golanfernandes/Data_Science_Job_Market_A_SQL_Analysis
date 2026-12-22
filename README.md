# Introduction
This project explores the data analyst job market using SQL. It looks at top-paying roles, the skills those roles ask for, and which skills combine high demand with high pay. The goal is to show practical SQL skills: joins, CTEs, aggregations, filtering and clear, reproducible analysis.

This project is split into three parts, where SQL queries of each part are organised into their respective folders:

The first folder is Luke Barousse's Course content.
1. [SQL Course queries](/project_sql/)

I also performed additional analysis on the dataset, which includes-

2. [Primary Analysis](/primary_analysis/)
3. [Extended Analysis](/extended_analysis/)

This project uses a dataset offered by Luke Barousse and his team. This dataset was part of a course he was offering. The [project_sql](/project_sql/) folder contains SQL queries that answer questions from the course. I went further and perfomed a [Primary Analysis](primary_analysis/) and [Extended Analysis](extended_analysis/) to further derive insights and answer more questions.

I concluded the project by building an [interactive dashboard](/assets/other_assets/data_job_market_interactive_dashboard.html) and [Powerpoint presentation](/assets/other_assets/Data_Analyst_Job_Market_Insights.pptx) to visualise my insights.

# Background
I was looking for a good dataset for a SQL project. Thats when I came across Luke's course. His course dataset seemed perfect for generating insights as he had real life job data. I completed the course content and found myself going a few steps further to write more queries.

# Tools and Assets used
**SQL** was the language I coded in. **PostgreSQL** was the **RDBMS** I preferred as it was the easiest to pickup while learning. I used **VScode** as a code editor which I then connected to Postgress via **SQLtools** (by Matheus Teixeira).
I used Git and Github to showcase my project to the public. I would like to thank **Luke Barrouse** and his team for this dataset.

# The Analysis
Each query for this project is aimed at investigating speciffic aspects of the data analyst job market. To showcase my SQL insights, I have placed my work (primary and extended analysis) ahead of Luke's course queries in this analysis section. Luke I hope you dont mind!

The following diagram is the schema of the database:
![database_schema](/assets/other_assets/database_schema.png)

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
The most common job titles are:
|  Job Title  | Job Count  |
|-------------|------------|
| Data Analyst |196,593 |
| Data Engineer | 186,679 |
| Data Scientist | 172,726 |

* Data Analyst is the biggest category with 196.6k postings (25% of 787.7k), ahead of Data Engineer (186.7k) and Data Scientist (172.7k).
* Business Analyst (49k) and Senior Data Analyst (29k) are much smaller. Senior Data Analyst is only about 15% of the size of Data Analyst, so the market is heavily weighted toward junior and mid-level roles.
There is a caveat this counts postings, not openings, so one employer posting the same job repeatedly inflates it.

### 2. What is the average yearly salary for Data Analyst jobs, and how does it compare with Data Scientist jobs?
This query compares the average yearly salary of Data Analysts, the entry point of the data career ladder, with Data Scientists, near the top of it.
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

The Data Analyst average is $93.9k (median $90k). Data Scientist is $135.9k (median $127.5k). That is about $42k, or 45%, more.
The gap is the reward for moving from reporting and analysis into modeling and ML.

For anyone starting out in data, it gives a rough picture of where the salary ladder can lead.

### 3. How many Data Analyst jobs are remote and how many are not?

```sql
SELECT job_work_from_home AS is_remote, COUNT(*) AS postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY job_work_from_home
ORDER BY job_work_from_home DESC;
```

| Remote | Non-Remote |
|--|--|
| 6.8% | 93.2% |

Only 13.3k of 196.6k Data Analyst postings are remote (6.8%). The other 93.2% are on-site or hybrid.
Analyst work is still mostly tied to an office, so a remote-only job search sharply narrows the field.

### 4. List the 10 highest-paying Data Analyst postings that have a stated salary, with the title, location and salary.

```sql
WITH salary_cap AS (
    SELECT
        PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY salary_year_avg) AS p99
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND salary_year_avg IS NOT NULL
)
SELECT DISTINCT
    j.job_title,
    c.name AS company_name,
    j.job_location,
    j.salary_year_avg
FROM job_postings_fact AS j
LEFT JOIN company_dim AS c
    ON j.company_id = c.company_id
CROSS JOIN salary_cap AS s
WHERE j.job_title_short = 'Data Analyst'
  AND j.salary_year_avg IS NOT NULL
  AND j.job_title ILIKE '%analy%'
  AND j.salary_year_avg <= s.p99
ORDER BY j.salary_year_avg DESC
LIMIT 10;
```
![Top Ten Data Analyst Jobs](/assets/primary_analysis_png/q04_top_paying_analyst_jobs.png)

What I found:
* The median is $90k, the 90th percentile is about $133k and the 95th about $152k. Top-10 salaries of $190k to $200k are therefore roughly double the typical analyst's pay and sit in the top 1% of the market.
* The top paid are not entry-level analyst jobs. Those positions mostly require years of experience.
* Pay is concentrated in tech and finance companies, mostly in California. Intuit, Upstart, Airbnb, ThinkingData and Applied Materials are all based there, and those postings are in Mountain View, San Francisco and Santa Clara. Geography and employer industry also affects the pay ranges
* The list hits a ceiling, not a spread. Seven of the ten are at exactly $200k. This may indicate that employers are using round-number salary bands, and that postings with stated pay cluster at band maximums.
* Performing cleaning and fine tuning the query, did alter the results by a bit. Before the fix, the top 10 ran up to $650k and included a DBA in Belarus and a Research Scientist. After it, the list is plausible and every role is analytics-related.

### 5. How many Data Analyst postings were posted in each month?
By calculating this, we can find the best time of the year to apply to data analyst positions.
```sql
SELECT EXTRACT(MONTH FROM job_posted_date) AS month, COUNT(*) AS postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY month;
```
![Data analyst Postings per month](/assets/primary_analysis_png/q05_analyst_postings_by_month.png)

January is the peak with 23.7k, then 15k to 16k a month with a dip in May (13.5k) and a bump in August (18.6k).
The pattern looks like hiring clustering at the start of the year, a mid-year slowdown, and a late-summer push before the final quarter.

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

- The list is led by Emprego (6.7k), then Booz Allen Hamilton (2.9k), Dice (2.8k), Harnham (2.6k), Insight Global (2.3k), Citi (2.2k), Capital One (2.0k) and Robert Half (1.9k).
- Several of these are job boards or recruiters (Emprego, Dice, Harnham, Insight Global, Listopro, Robert Half), not hiring employers. Booz Allen, Citi and Capital One are the real employers.
- Even the top company is under 1% of all postings, so the market is highly fragmented.
It counts all roles, not only Data Analyst, so it is not a target list for analysts. Extended Q8 does that properly.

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

SQL is in 7.3k of the 13.3k remote postings which makes about 55%, then Excel (4.6k at 35%), Python (4.3k at 32%), Tableau (3.7k at 28%) and Power BI (2.6k at 20%).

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

|Employer|Average salary|No of postings|
|-|-|-|
|Citi|$121,509|875|
|UnitedHealth group|$103,464|592|
|Tik Tok|$157,418|216|

I have three observations:
- Citi had the highest count of postings (875 jobs), with an average salaary of $121,509 on 90 salaried postings. This is a strong company to target, with a high volume and a strong sample.
- Tik Tok ono the other hand, had lesser posings (216 jobs), but had the highest average salary at $157,418.
- Wells Fargo, Centene, UnitedHealth, Lockheed Martin and Harnham pass the filter on only 7 to 10 salaried postings, so we can treat them as indicative.
- Recruitment companies like Hays and Michael Page only had 5 salaried posings, which wasnt a big enough sample. Recruitment companies often post one ad on behalf of many clients, so their averages mean little.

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

Here's what I did:
1. I used DATE_TRUNC('month', job_posted_date) as it rounds each posting's timestamp down to the first day of its month. (For example- 2023-09-25 17:46:06 becomes 2023-09-01 00:00:00. Every posting in September now has the same value.)

2. ::DATE in PostgreSQL drops the time part, so you see 2023-09-01 instead of 2023-09-01 00:00:00.

3. GROUP BY job_title_short, DATE_TRUNC('month', job_posted_date) puts postings into one group per role and month.

4. COUNT(*) counts the postings in each group.

![job_posting_demand_change_by_month](/assets/extended_analysis_png/q09_job_demand_changes_by_month.png)

Here are my observations:
- All three roles move together: January peak (Analyst 23.7k, Engineer 21.6k, Scientist 20.9k), a 26% to 33% drop in February, a May low, a rebound in June and a big August spike (Analyst +15%, Scientist +20%).
- The big September drop (about -19% for Analyst and Scientist) is the August spike unwinding. Analyst and Scientist demand are tightly correlated. Data Engineer is steadier.
- Overall demand is stable around 13k to 16k a month for Analyst, with the main hiring pushes in January and August.

### 10. Which countries and cities have the highest-paying Data Analyst jobs,and how do they compare to the global average?
This would give us the top cities for job seekers to move to advance their the data science careers.

Here are some filters:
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

Here  is what we see:

The global average salary is $93.9K. 
|Top Paying Countries|Average Salary|Differece with Global Average|
|-|-|-|
|South Korea|$115,709|+23.3%|
|Greece|$111,683|+19.0%|
|Thailand|$106,973|+14.0%|

|Top Paying Cities|Average Salary|Differece with Global Average|
|-|-|-|
|Bethesda, MD|$163,044|+73.7%|
|Mountain View, CA|$143,434|+52.8%|
|San Mateo, CA|$133543|+42.3%|

### 11. What share of postings are remote, by role and country?
I filtered a minimum of 500 postings per role/country, the so percentages are meaningful.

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

- The highest remote share of data jobs was seen in countries like Brazil 24%, Canada 21%, India 17%, Romania 14%, Philippines 13%, then Australia and the UK at about 9%.
- Colombia, Singapore and Hong Kong were the lowest at about 1%, and Kenya and Luxembourg under 2%. 
Compared with other roles, Analyst remote share is the lowest at about 6.8%. Senior Data Engineer (14.7%), Data Engineer (11.4%) and Machine Learning Engineer (10.5%) are higher.

I noticed one ssue with the jobs in Sudan. It shows 1,774 analyst postings and 122 salaried postings, which looks unusual and may be a data-quality issue. I inspected the job postins with job_country 'Sudan', and I found:

```sql
SELECT job_location,
        COUNT(*) AS postings
FROM job_postings_fact
WHERE job_country = 'Sudan'
GROUP BY job_location
ORDER BY postings DESC
LIMIT 1000;
```


 Many job location labels mapped to the wrong country. The above query, for job country as 'Sudan' the returned job locations are overwhelmingly American.

### 12. Which job platforms carry the best-paying Data Analyst jobs?
I filtered only postings that had a stated salary. Also had to make sure to filter a minimum of 50 salaried postings per platform, so small platforms don't skew the ranking.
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

The following was the result:
- Ladders was the best job platform with 517 postings with an average yearly salary of $118.4K ($115K median salary). It leads by approximately $20K, and is a platform a platform for higher paid jobs
- LinkedIn followed second with $98.8K average salasry (869 postings, $92.5K median) and Ai-jobs.net was third with $93.3K average salary (1106 postings)
- Indeed had the most salaried postings at 1144 jobs, but payed below average ($83K, median $78K)
- Medians salaries were lower than average ones was another observation seen. This meant that a few higher salaries pulled averages up.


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
![top_paying_data_analyst_jobs](/assets/project_sql_png/q1_top_paying_jobs.png)
Here's the breakdown of the top data analyst jobs in 2023:

Wide Salary Range: Top 10 paying data analyst roles span from $184,000 to $650,000, indicating significant salary potential in the field.

Diverse Employers: Companies like SmartAsset, Meta, and AT&T are among those offering high salaries, showing a broad interest across different industries.

Job Title Variety: There's a high diversity in job titles, from Data Analyst to Director of Analytics, reflecting varied roles and specializations within data analytics.

### 2. Skills for Top paying remote Data Analyst jobs.
To understand what skills do top paying job employers look for, I joined skills table to the job postings table.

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

From the graph, we see that the top-paying remote job skills are:
- SQL (8 jobs)
- Python (7 jobs)
- Tableau (6 jobs)
- R (4 jobs)
- Excel (3 jobs)

### 3. Top 5 in-demand Data Analyst skills
This query helps identify top data analyst skills be demand.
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

- We see that SQL and Excel remain pivotal for data processing and spreadsheet manipulation.
- Data visualisation tools like **Python**, **Tableau** and **PowerBI** are also seen useful for data storytelling and insight visualisation.

### 4. Top-paying Skills based on Salary

```sql
SELECT 
    skills,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary
FROM job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
    AND job_work_from_home = True 
GROUP BY
    skills
ORDER BY
    avg_salary DESC
LIMIT 25;
```
![Top-paying Skills based on Salary](/assets/project_sql_png/q4_top_paying_skills.png)

As we can see the top paying jobs have more rarely known skills. This because employers are willing to pay more for rare skills.

* **High demand for Big Data and ML skills:** 
Top salaries are commanded by analysts skilled in Big Data technologies such as **Pyspark** and **Couchbase**, machine learning tools such as **DataRobot** and **Jupyter**, and Python libraries **Pandas** and **NumPy**, reflecting the industry's high valuation of data processing and predictive modeling capabilities.

* **Software Development & Deployment Proficiency:** Knowledge of development and deployment tools such as GitLab, Kubernetes and Airflow indicates a lucrative crossover between data analysis and engineering, with a premium on skills that facilitate automation and efficient data pipeline management.
* **Cloud Computing Expertise:** Familiarity with cloud and data engineering tools such as Elasticsearch, Databricks and GCP underscores the growing importance of cloud-based analytics environments, suggesting that cloud proficiency significantly boosts earning potential in data analytics.

### 5. Most optimal skills to learn
Combining insights from demand and salary data, this query aimed to pinpoint skills that are both in high demand and have high salaries, offering a strategic focus for skill development.
```sql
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

The most optimal skills for Data Analysts in 2023:

* **Programming languages:** Python and R are the most in demand, with 236 and 148 postings. Their average salaries sit near $101,397 for Python and $100,499 for R. Employers clearly value these languages, but plenty of candidates already have them.
* **Cloud tools and technologies:** Snowflake, Azure, AWS and BigQuery all combine significant demand with relatively high average salaries. This points to the growing role of cloud platforms and big data technologies in analytics.
* **Business intelligence and visualization:** Tableau has 230 postings at an average of $99,288, and Looker has 49 at an average of $103,795. Both show how central visualization and BI are to turning data into actionable insight.
Databases: Oracle, SQL Server and NoSQL databases pay between $97,786 and $104,534 on average. Demand for data storage, retrieval and management skills remains steady.

# What I Learned
This project took my SQL from basic queries to answering real business questions. I learned to use joins (INNER, LEFT and CROSS) to combine the job postings, company and skills tables, and CTEs to break bigger problems into clear, readable steps. I also got comfortable with aggregations such as COUNT, AVG and PERCENTILE_CONT, window functions such as LAG and RANK for month-over-month change and rankings, date functions like DATE_TRUNC and EXTRACT, and safer calculations using NULLIF and HAVING so that tiny samples or zero divisions could not distort a result.

Beyond the syntax, the biggest lesson was to question the data before trusting it. Salary outliers pushed the original top-10 list as high as $650k, and postings labelled as Sudan turned out to be mostly American locations, so both needed cleaning before the findings made sense. I also learned that medians often tell a different story from averages, that recruiters and job boards inflate posting counts, and that a number only becomes useful when it is compared against a benchmark such as the market average. Along the way I became comfortable with PostgreSQL, VS Code with SQLTools, and Git and GitHub for sharing my work.

# Conclusion
The analysis shows that Data Analyst is the biggest data role, with about 196.6k postings, but it pays roughly 45% less than Data Scientist ($93.9k vs $135.9k) and only 6.8% of postings are remote. This means the role is a strong entry point into data, though a remote-only search narrows the field sharply, and moving into modelling is where the pay lift is.

On skills, SQL is the clear number one, appearing in about 55% of remote analyst postings, followed by Excel, Python, Tableau and Power BI. Specialist skills such as PySpark and cloud tools like Databricks, Snowflake and AWS command the highest salaries, while Python, R and Tableau give the best balance of demand and pay. Hiring also peaks in January and August, and employers like Citi and TikTok stand out as worthwhile targets.

For anyone starting out, my takeaway is to build a strong base in SQL and Excel, add a visualisation tool, and then grow into Python and cloud skills. Just as importantly, always check the quality of your data before drawing conclusions. I would like to thank Luke Barousse and his team for the dataset and the course that started this project.
