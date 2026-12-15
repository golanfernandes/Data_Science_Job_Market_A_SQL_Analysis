# Introduction
This project explores the data analyst job market using SQL. It looks at top-paying roles, the skills those roles ask for, and which skills combine high demand with high pay. The goal is to show practical SQL skills: joins, CTEs, aggregations, filtering and clear, reproducible analysis.

The SQL queries are organised into three folders:

The first folder is Luke Barousse's Course content.
1. [SQL Course queries](/sql_load/project_sql/)

I also performed additional analysis on the dataset, which includes-

2. [Primary Analysis](/sql_load/primary_analysis/)
3. [Extended Analysis](/sql_load/extended_analysis/)

2. [Primary Analysis](/sql_load/primary_analysis/)

This project uses a dataset offered by Luke Barousse and his team. This dataset was part of a course he was offering. The [project_sql](/sql_load/project_sql/) folder contains SQL queries that answer questions from the course. I went further and perfomed a [Primary Analysis](/sql_load/primary_analysis/) and [Extended Analysis](/sql_load/extended_analysis/) to further derive insights and answer more questions.

# Background
I was looking for a good dataset for a SQL project. Thats when I came across Luke's course. His course dataset seemed perfect for generating insights as he had real life job data. I completed the course content and found myself going a few steps further to write more queries.

# Tools and Assets used
**SQL** was the language I coded in. **PostgreSQL** was the **RDBMS** I preferred as it was the easiest to pickup while learning. I used **VScode** as a code editor which I then connected to Postgress via **SQLtools** (by Matheus Teixeira).
I used Git and Github to showcase my project to the public. I would like to thank **Luke Barrouse** and his team for this dataset.

# The Analysis
Each query for this project is aimed at investigating speciffic aspects of the data analyst job market. 

## Primary Analysis
This is a folder for my foundational queries. I answer simple questions straight from the tables using filtering, grouping, sorting and basic aggregates, with no complicated joins, CTEs or window functions.

### 1. How many job postings are in the dataset for each job title? Sort from most to fewest.
This shows you the most popular job roles that companies hire for.
```SQL
SELECT 
    job_title_short,
    COUNT(*) AS job_count
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY job_count DESC;
```


## Extended Analysis
My harder, multi-step questions. I use multi-table joins, CTEs and window functions to compare against benchmarks like the market average and turn the results into decisions, such as a target employer list.

### 8. Which companies hire the most Data Analysts, and do they pay above the market average?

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

# What I learned
There we a couple of functions that I had never used before such as DATE_TRUNC 
# Conclusion