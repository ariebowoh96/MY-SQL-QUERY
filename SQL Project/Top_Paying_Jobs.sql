/*
Question: What skills are required for the top-paying data analyst jobs?
- Use the top 10 highest-paying Data Analyst jobs from first query
- Add the specific skills required for these roles
- Why? It provides a detailed look at which high-paying jobs demand certain skills, 
    helping job seekers understand which skills to develop that align with top salaries
*/

/* ============================================================================
   1. TOP PAYING JOBS SKILLS
   Tujuan: Menampilkan daftar skill yang dibutuhkan pada 10 lowongan 
           Data Analyst remote (Anywhere) dengan gaji tahunan tertinggi.
   ============================================================================ */

-- CTE (Common Table Expression) untuk mengambil 10 lowongan gaji tertinggi terlebih dahulu
WITH top_paying_jobs AS (
    SELECT
        JP.job_id,
        JP.job_title,
        JP.job_location,
        JP.job_schedule_type,
        JP.salary_year_avg,
        JP.job_posted_date,
        CD.name AS company_name           -- Ambil nama perusahaan dari tabel company_dim
    FROM
        job_postings_fact AS JP
    LEFT JOIN
        company_dim AS CD 
        ON JP.company_id = CD.company_id  -- Tetap tampilkan lowongan meski nama perusahaan kosong
    WHERE
        job_title_short = 'Data Analyst'  -- Filter khusus posisi Data Analyst
        AND job_location = 'Anywhere'     -- Filter lowongan kerja jarak jauh / remote
        AND salary_year_avg IS NOT NULL   -- Abaikan lowongan yang tidak mencantumkan gaji
    ORDER BY
        salary_year_avg DESC              -- Urutkan dari gaji tertinggi ke terendah
    LIMIT 10                              -- Ambil 10 lowongan teratas saja
)
-- Query utama: Gabungkan 10 lowongan teratas tersebut dengan daftar skill-nya
SELECT 
    TP.*,                                 -- Tampilkan semua kolom dari CTE top_paying_jobs
    SD.skills                             -- Tambahkan nama skill
FROM 
    top_paying_jobs AS TP
INNER JOIN
    skills_job_dim AS SJ 
    ON TP.job_id = SJ.job_id              -- Hanya ambil lowongan yang memiliki data skill
INNER JOIN
    skills_dim AS SD 
    ON SJ.skill_id = SD.skill_id          -- Ambil nama skill berdasarkan skill_id
ORDER BY
    TP.salary_year_avg DESC;              -- Urutkan hasil akhir dari gaji tertingg
    
    

WITH top_paying_jobs AS(
    SELECT
        JP.job_id,
        JP.job_title,
        JP.job_location,
        JP.job_schedule_type,
        JP.salary_year_avg,
        JP.job_posted_date,
        CD.name AS company_name
    FROM
        job_postings_fact AS JP
    LEFT JOIN
        company_dim AS CD ON JP.company_id = CD.company_id 
    WHERE
        job_title_short = 'Data Analyst' AND
        job_location = 'Anywhere' AND
        salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    LIMIT 10
)
SELECT 
    TP.*,
    SD.skills
FROM 
    top_paying_jobs AS TP
INNER JOIN
    skills_job_dim AS SJ ON TP.job_id = SJ.job_id
INNER JOIN
    skills_dim AS SD ON SJ.skill_id = SD.skill_id
ORDER BY
    TP.salary_year_avg DESC
    
/*
Here's the breakdown of the most demanded skills for data analysts in 2023, based on job postings:
SQL is leading with a bold count of 8.
Python follows closely with a bold count of 7.
Tableau is also highly sought after, with a bold count of 6.
Other skills like R, Snowflake, Pandas, and Excel show varying degrees of demand.
    
-- OUTPUTNYA
    
/*
[
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "sql"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "python"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "r"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "azure"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "databricks"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "aws"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "pandas"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "pyspark"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "jupyter"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "excel"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "tableau"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "power bi"
    },
    {
        "job_id": 552322,
        "job_title": "Associate Director- Data Insights",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "255830",
        "job_posted_date": "2023-06-18 16:03:12",
        "company_name": "AT&T",
        "skills": "powerpoint"
    },
    {
        "job_id": 99305,
        "job_title": "Data Analyst, Marketing",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "232423",
        "job_posted_date": "2023-12-05 20:00:40",
        "company_name": "Pinterest Job Advertisements",
        "skills": "sql"
    },
    {
        "job_id": 99305,
        "job_title": "Data Analyst, Marketing",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "232423",
        "job_posted_date": "2023-12-05 20:00:40",
        "company_name": "Pinterest Job Advertisements",
        "skills": "python"
    },
    {
        "job_id": 99305,
        "job_title": "Data Analyst, Marketing",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "232423",
        "job_posted_date": "2023-12-05 20:00:40",
        "company_name": "Pinterest Job Advertisements",
        "skills": "r"
    },
    {
        "job_id": 99305,
        "job_title": "Data Analyst, Marketing",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "232423",
        "job_posted_date": "2023-12-05 20:00:40",
        "company_name": "Pinterest Job Advertisements",
        "skills": "hadoop"
    },
    {
        "job_id": 99305,
        "job_title": "Data Analyst, Marketing",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "232423",
        "job_posted_date": "2023-12-05 20:00:40",
        "company_name": "Pinterest Job Advertisements",
        "skills": "tableau"
    },
    {
        "job_id": 1021647,
        "job_title": "Data Analyst (Hybrid/Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "217000",
        "job_posted_date": "2023-01-17 00:17:23",
        "company_name": "Uclahealthcareers",
        "skills": "sql"
    },
    {
        "job_id": 1021647,
        "job_title": "Data Analyst (Hybrid/Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "217000",
        "job_posted_date": "2023-01-17 00:17:23",
        "company_name": "Uclahealthcareers",
        "skills": "crystal"
    },
    {
        "job_id": 1021647,
        "job_title": "Data Analyst (Hybrid/Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "217000",
        "job_posted_date": "2023-01-17 00:17:23",
        "company_name": "Uclahealthcareers",
        "skills": "oracle"
    },
    {
        "job_id": 1021647,
        "job_title": "Data Analyst (Hybrid/Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "217000",
        "job_posted_date": "2023-01-17 00:17:23",
        "company_name": "Uclahealthcareers",
        "skills": "tableau"
    },
    {
        "job_id": 1021647,
        "job_title": "Data Analyst (Hybrid/Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "217000",
        "job_posted_date": "2023-01-17 00:17:23",
        "company_name": "Uclahealthcareers",
        "skills": "flow"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "sql"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "python"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "go"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "snowflake"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "pandas"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "numpy"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "excel"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "tableau"
    },
    {
        "job_id": 168310,
        "job_title": "Principal Data Analyst (Remote)",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "205000",
        "job_posted_date": "2023-08-09 11:00:01",
        "company_name": "SmartAsset",
        "skills": "gitlab"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "sql"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "python"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "azure"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "aws"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "oracle"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "snowflake"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "tableau"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "power bi"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "sap"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "jenkins"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "bitbucket"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "atlassian"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "jira"
    },
    {
        "job_id": 731368,
        "job_title": "Director, Data Analyst - HYBRID",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189309",
        "job_posted_date": "2023-12-07 15:00:13",
        "company_name": "Inclusively",
        "skills": "confluence"
    },
    {
        "job_id": 310660,
        "job_title": "Principal Data Analyst, AV Performance Analysis",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189000",
        "job_posted_date": "2023-01-05 00:00:25",
        "company_name": "Motional",
        "skills": "sql"
    },
    {
        "job_id": 310660,
        "job_title": "Principal Data Analyst, AV Performance Analysis",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189000",
        "job_posted_date": "2023-01-05 00:00:25",
        "company_name": "Motional",
        "skills": "python"
    },
    {
        "job_id": 310660,
        "job_title": "Principal Data Analyst, AV Performance Analysis",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189000",
        "job_posted_date": "2023-01-05 00:00:25",
        "company_name": "Motional",
        "skills": "r"
    },
    {
        "job_id": 310660,
        "job_title": "Principal Data Analyst, AV Performance Analysis",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189000",
        "job_posted_date": "2023-01-05 00:00:25",
        "company_name": "Motional",
        "skills": "git"
    },
    {
        "job_id": 310660,
        "job_title": "Principal Data Analyst, AV Performance Analysis",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189000",
        "job_posted_date": "2023-01-05 00:00:25",
        "company_name": "Motional",
        "skills": "bitbucket"
    },
    {
        "job_id": 310660,
        "job_title": "Principal Data Analyst, AV Performance Analysis",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189000",
        "job_posted_date": "2023-01-05 00:00:25",
        "company_name": "Motional",
        "skills": "atlassian"
    },
    {
        "job_id": 310660,
        "job_title": "Principal Data Analyst, AV Performance Analysis",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189000",
        "job_posted_date": "2023-01-05 00:00:25",
        "company_name": "Motional",
        "skills": "jira"
    },
    {
        "job_id": 310660,
        "job_title": "Principal Data Analyst, AV Performance Analysis",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "189000",
        "job_posted_date": "2023-01-05 00:00:25",
        "company_name": "Motional",
        "skills": "confluence"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "sql"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "python"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "go"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "snowflake"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "pandas"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "numpy"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "excel"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "tableau"
    },
    {
        "job_id": 1749593,
        "job_title": "Principal Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "186000",
        "job_posted_date": "2023-07-11 16:00:05",
        "company_name": "SmartAsset",
        "skills": "gitlab"
    },
    {
        "job_id": 387860,
        "job_title": "ERM Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "184000",
        "job_posted_date": "2023-06-09 08:01:04",
        "company_name": "Get It Recruit - Information Technology",
        "skills": "sql"
    },
    {
        "job_id": 387860,
        "job_title": "ERM Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "184000",
        "job_posted_date": "2023-06-09 08:01:04",
        "company_name": "Get It Recruit - Information Technology",
        "skills": "python"
    },
    {
        "job_id": 387860,
        "job_title": "ERM Data Analyst",
        "job_location": "Anywhere",
        "job_schedule_type": "Full-time",
        "salary_year_avg": "184000",
        "job_posted_date": "2023-06-09 08:01:04",
        "company_name": "Get It Recruit - Information Technology",
        "skills": "r"
    }
]
*/    

-- BARCHART (USING PYTHON LIBRARY PANDAS AND MATPLOTLIB)
/*
import pandas as pd
import matplotlib.pyplot as plt

# 1. Membaca file CSV
df = pd.read_csv('Query.csv')

# 2. Menghitung jumlah kemunculan tiap skill dan mengambil 10 teratas
total_jobs = df['job_id'].nunique()
top_skills = df['skills'].value_counts().head(10).sort_values(ascending=True)

# 3. Membuat figure dan axes dengan ukuran yang rapi
fig, ax = plt.subplots(figsize=(10, 6))

# Menentukan warna bar (sorot 3 skill teratas dengan warna biru lebih gelap)
colors = ['#6baed6'] * 7 + ['#2171b5'] * 3

# 4. Membuat horizontal bar chart
bars = ax.barh(top_skills.index, top_skills.values, color=colors, height=0.65, edgecolor='none')

# 5. Menambahkan label nilai & persentase di ujung setiap bar
for bar in bars:
    width = bar.get_width()
    pct = (width / total_jobs) * 100
    ax.text(
        width + 0.15,
        bar.get_y() + bar.get_height() / 2,
        f'{int(width)} ({pct:.0f}%)',
        va='center',
        ha='left',
        fontsize=10,
        fontweight='bold',
        color='#1f2937'
    )

# 6. Mengatur judul, subjudul, dan label sumbu
ax.text(
    0, 1.09,
    'Top 10 Skills for Data Analyst',
    transform=ax.transAxes,
    fontsize=16,
    fontweight='bold',
    color='#111827',
    ha='left'
)
ax.text(
    0, 1.03,
    f'Berdasarkan frekuensi kemunculan dari {total_jobs} lowongan pekerjaan di Query.csv',
    transform=ax.transAxes,
    fontsize=10.5,
    color='#6b7280',
    ha='left'
)

ax.set_xlabel('Jumlah Lowongan (Count)', fontsize=11, labelpad=10, color='#374151')
ax.set_ylabel('Skill', fontsize=11, labelpad=10, color='#374151')

# Batas sumbu X agar label di kanan tidak terpotong
ax.set_xlim(0, top_skills.max() + 1.8)
ax.set_xticks(range(0, int(top_skills.max()) + 1))

# Merapikan garis tepi (spines) dan grid
ax.spines['top'].set_visible(False)
ax.spines['right'].set_visible(False)
ax.spines['left'].set_color('#d1d5db')
ax.spines['bottom'].set_color('#d1d5db')
ax.xaxis.grid(True, linestyle='--', alpha=0.5, color='#d1d5db')
ax.set_axisbelow(True)

# Mengatur ukuran font tick label
ax.tick_params(axis='y', labelsize=11, colors='#1f2937')
ax.tick_params(axis='x', labelsize=10, colors='#4b5563')

# Catatan kaki untuk skill dengan jumlah seri
fig.text(
    0.125, 0.015,
    'Catatan: Beberapa skill lain juga memiliki jumlah kemunculan 2 (mis. power bi, oracle, confluence, gitlab, atlassian).',
    fontsize=8.5,
    color='#6b7280',
    style='italic'
)

# 7. Mengatur margin & menyimpan grafik
plt.tight_layout(rect=[0, 0.04, 1, 0.94])
plt.savefig('top_10_skills_data_analyst.png', dpi=300, bbox_inches='tight')
plt.show()
/*

