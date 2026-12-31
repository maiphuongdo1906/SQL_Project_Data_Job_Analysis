WITH first_quarter_job AS(
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
)
SELECT job_title_short, 
    job_location,
    job_via,
    job_posted_date::DATE,
    salary_year_avg

FROM first_quarter_job
WHERE salary_year_avg > 70000
    AND job_title_short = 'Data Analyst'
ORDER BY salary_year_avg DESC;

(
SELECT 
    job_id,
    job_title,
    'With Salary Info' AS salary_info
FROM job_postings_fact
WHERE 
    salary_year_avg IS NOT NULL OR
    salary_hour_avg IS NOT NULL
)

UNION ALL

(
SELECT 
    job_id,
    job_title,
    'Without Salary Info' AS salary_info
FROM job_postings_fact
WHERE 
    salary_year_avg IS NULL AND
    salary_hour_avg IS NULL
)
ORDER BY job_id;

SELECT 
    first_quarter_jobs.job_id,
    job_title_short,
    job_location, 
    job_via, 
    salary_year_avg,
    skills_dim.skills,
    skills_dim.type
FROM (
    SELECT * 
    FROM january_jobs
    UNION ALL
    SELECT * 
    FROM february_jobs
    UNION ALL
    SELECT * 
    FROM march_jobs
) AS first_quarter_jobs
    LEFT JOIN skills_job_dim ON first_quarter_jobs.job_id = skills_job_dim.job_id
    LEFT JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE salary_year_avg > 70000
ORDER BY first_quarter_jobs.job_id;

SELECT 
    skills_dim.skills,
    EXTRACT(YEAR FROM job_posted_date) AS year,
    EXTRACT(MONTH FROM job_posted_date) AS month,
    COUNT(first_quarter_jobs.job_id) AS jobs_count
FROM (
    SELECT * 
    FROM january_jobs
    UNION ALL
    SELECT * 
    FROM february_jobs
    UNION ALL
    SELECT * 
    FROM march_jobs
) AS first_quarter_jobs
INNER JOIN skills_job_dim ON skills_job_dim.job_id = first_quarter_jobs.job_id
INNER JOIN skills_dim ON skills_dim.skill_id = skills_job_dim.skill_id
GROUP BY
    skills_dim.skills,
    month,
    year
ORDER BY skills, year, month


