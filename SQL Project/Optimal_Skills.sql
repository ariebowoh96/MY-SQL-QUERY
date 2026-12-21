/*
Answer: What are the most optimal skills to learn (aka it’s in high demand and a high-paying skill)?
- Identify skills in high demand and associated with high average salaries for Data Analyst roles
- Concentrates on remote positions with specified salaries
- Why? Targets skills that offer job security (high demand) and financial benefits (high salaries), 
    offering strategic insights for career development in data analysis
*/

/* ============================================================================
   4. OPTIMAL SKILLS (VERSI CTE)
   Tujuan: Mencari 25 skill terbaik yang menggabungkan permintaan tinggi 
           (> 10 lowongan) dan rata-rata gaji tertinggi untuk Data Analyst WFH.
   ============================================================================ */

-- CTE 1: Menghitung jumlah permintaan (demand) untuk setiap skill
WITH skills_demand AS (
    SELECT
        SD.skill_id,
        SD.skills,
        COUNT(SJ.job_id) AS count_skills
    FROM 
        job_postings_fact AS JP
    INNER JOIN
        skills_job_dim AS SJ 
        ON JP.job_id = SJ.job_id
    INNER JOIN
        skills_dim AS SD 
        ON SJ.skill_id = SD.skill_id
    WHERE
        JP.job_title_short = 'Data Analyst'
        AND JP.salary_year_avg IS NOT NULL
        AND JP.job_work_from_home = TRUE
    GROUP BY
        SD.skill_id, SD.skills            -- Kelompokkan per skill_id (dan nama skill)
    ORDER BY
        count_skills DESC
),
-- CTE 2: Menghitung rata-rata gaji untuk setiap skill
average_salary AS (
    SELECT
        SD.skill_id,
        SD.skills,
        ROUND(AVG(JP.salary_year_avg), 0) AS Average_Salary
    FROM 
        job_postings_fact AS JP
    INNER JOIN
        skills_job_dim AS SJ 
        ON JP.job_id = SJ.job_id
    INNER JOIN
        skills_dim AS SD 
        ON SJ.skill_id = SD.skill_id
    WHERE
        JP.job_title_short = 'Data Analyst'
        AND JP.salary_year_avg IS NOT NULL
        AND JP.job_work_from_home = TRUE
    GROUP BY
        SD.skill_id, SD.skills
    ORDER BY
        Average_Salary DESC
)
-- Query utama: Gabungkan hasil demand dan rata-rata gaji berdasarkan skill_id
SELECT
    SD.skill_id,
    SD.skills,
    count_skills,
    Average_Salary
FROM
    skills_demand AS SD
INNER JOIN
    average_salary AS AV 
    ON SD.skill_id = AV.skill_id
WHERE
    count_skills > 10                     -- Filter agar hanya skill dengan > 10 lowongan yang masuk
ORDER BY
    Average_Salary DESC,                  -- Prioritas 1: urutkan dari gaji tertinggi
    count_skills DESC                     -- Prioritas 2: jika gaji sama, urutkan dari demand terbanyak
LIMIT 25;


/* ============================================================================
   5. OPTIMAL SKILLS (VERSI RINGKAS / LEBIH EFISIEN)
   Tujuan: Sama dengan query #4, tetapi tanpa CTE sehingga lebih pendek, 
           mudah dibaca, dan lebih cepat dieksekusi.
   ============================================================================ */
SELECT 
    SD.skill_id,
    SD.skills,
    COUNT(SJ.job_id) AS count_skills,                    -- Total permintaan per skill
    ROUND(AVG(JP.salary_year_avg), 0) AS Average_Salary  -- Rata-rata gaji per skill (dibulatkan)
FROM 
    job_postings_fact AS JP
INNER JOIN 
    skills_job_dim AS SJ ON JP.job_id = SJ.job_id
INNER JOIN 
    skills_dim AS SD ON SJ.skill_id = SD.skill_id
WHERE
    job_title_short = 'Data Analyst'      -- Filter posisi Data Analyst
    AND salary_year_avg IS NOT NULL       -- Hanya lowongan yang memiliki data gaji
    AND job_work_from_home = TRUE         -- Filter khusus kerja remote (WFH)
GROUP BY
    SD.skill_id, SD.skills                -- Kelompokkan berdasarkan ID dan nama skill
HAVING
    COUNT(SJ.job_id) > 10                 -- Filter hasil agregasi: wajib > 10 lowongan
ORDER BY
    Average_Salary DESC,                  -- Urutkan gaji tertinggi terlebih dahulu
    count_skills DESC                     -- Jika seri, urutkan berdasarkan demand terbanyak
LIMIT 25;                                 -- Ambil 25 skill optimal teratas



WITH skills_demand AS(
    SELECT
        SD.skill_id,
        SD.skills,
        COUNT(SJ.job_id) AS count_skills
    FROM 
    job_postings_fact AS JP
    INNER JOIN
        skills_job_dim AS SJ ON JP.job_id = SJ.job_id
    INNER JOIN
        skills_dim AS SD ON SJ.skill_id = SD.skill_id
    WHERE
        JP.job_title_short = 'Data Analyst' AND
        JP.salary_year_avg IS NOT NULL AND
        JP.job_work_from_home = TRUE
    GROUP BY
        SD.skill_id
    ORDER BY
        count_skills DESC
)
,average_salary AS(
    SELECT
        SD.skill_id,
        SD.skills,
        ROUND(AVG(JP.salary_year_avg),0) AS Average_Salary
    FROM 
    job_postings_fact AS JP
    INNER JOIN
        skills_job_dim AS SJ ON JP.job_id = SJ.job_id
    INNER JOIN
        skills_dim AS SD ON SJ.skill_id = SD.skill_id
    WHERE
        JP.job_title_short = 'Data Analyst' AND
        JP.salary_year_avg IS NOT NULL AND
        JP.job_work_from_home = TRUE
    GROUP BY
        SD.skill_id
    ORDER BY
        Average_Salary DESC
)
SELECT
    SD.skill_id,
    SD.skills,
    count_skills,
    Average_Salary
FROM
    skills_demand AS SD
INNER JOIN
    average_salary AS AV ON SD.skill_id = AV.skill_id
WHERE
    count_skills > 10
ORDER BY
    Average_Salary DESC,
    count_skills DESC
LIMIT 25

-- rewriting this same query more concisely
SELECT 
    SD.skill_id,
    SD.skills,
    COUNT(SJ.job_id) AS count_skills,
    ROUND(AVG(JP.salary_year_avg), 0) AS Average_Salary
FROM job_postings_fact AS JP
INNER JOIN skills_job_dim AS SJ ON JP.job_id = SJ.job_id
INNER JOIN skills_dim AS SD ON SJ.skill_id = SD.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
    AND job_work_from_home = True 
GROUP BY
    SD.skill_id
HAVING
    COUNT(SJ.job_id) > 10
ORDER BY
    Average_Salary DESC,
    count_skills DESC
LIMIT 25;

/*
Here's a breakdown of the most optimal skills for Data Analysts in 2023: 
High-Dem

-- rewriting this same query more concisely
SELECT 
    skills_dim.skill_id,
    skills_dim.skills,
    COUNT(skills_job_dim.job_id) AS demand_count,
    ROUND(AVG(job_postings_fact.salary_year_avg), 0) AS avg_salary
FROM job_postings_fact
INNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
    AND job_work_from_home = True 
GROUP BY
    skills_dim.skill_id
HAVING
    COUNT(skills_job_dim.job_id) > 10
ORDER BY
    avg_salary DESC,
    demand_count DESC
LIMIT 25;and Programming Languages: Python and R stand out for their high demand, with demand counts of 236 and 148 respectively. Despite their high demand, their average salaries are around $101,397 for Python and $100,499 for R, indicating that proficiency in these languages is highly valued but also widely available.
Cloud Tools and Technologies: Skills in specialized technologies such as Snowflake, Azure, AWS, and BigQuery show significant demand with relatively high average salaries, pointing towards the growing importance of cloud platforms and big data technologies in data analysis.
Business Intelligence and Visualization Tools: Tableau and Looker, with demand counts of 230 and 49 respectively, and average salaries around $99,288 and $103,795, highlight the critical role of data visualization and business intelligence in deriving actionable insights from data.
Database Technologies: The demand for skills in traditional and NoSQL databases (Oracle, SQL Server, NoSQL) with average salaries ranging from $97,786 to $104,534, reflects the enduring need for data storage, retrieval, and management expertise.

-- OUTPUT
/*
[
  {
    "skill_id": 226,
    "skills": "terminal",
    "count_skills": 21,
    "Average_Salary": 15357
  },
  {
    "skill_id": 219,
    "skills": "atlassian",
    "count_skills": 43,
    "Average_Salary": 15251
  },
  {
    "skill_id": 255,
    "skills": "webex",
    "count_skills": 12,
    "Average_Salary": 13542
  },
  {
    "skill_id": 13,
    "skills": "c++",
    "count_skills": 81,
    "Average_Salary": 13439
  },
  {
    "skill_id": 235,
    "skills": "planner",
    "count_skills": 32,
    "Average_Salary": 12000
  },
  {
    "skill_id": 137,
    "skills": "phoenix",
    "count_skills": 34,
    "Average_Salary": 11439
  },
  {
    "skill_id": 12,
    "skills": "bash",
    "count_skills": 51,
    "Average_Salary": 11360
  },
  {
    "skill_id": 249,
    "skills": "microsoft teams",
    "count_skills": 32,
    "Average_Salary": 10982
  },
  {
    "skill_id": 218,
    "skills": "bitbucket",
    "count_skills": 38,
    "Average_Salary": 9956
  },
  {
    "skill_id": 211,
    "skills": "jenkins",
    "count_skills": 39,
    "Average_Salary": 9649
  },
  {
    "skill_id": 35,
    "skills": "swift",
    "count_skills": 32,
    "Average_Salary": 9609
  },
  {
    "skill_id": 236,
    "skills": "smartsheet",
    "count_skills": 35,
    "Average_Salary": 9000
  },
  {
    "skill_id": 97,
    "skills": "hadoop",
    "count_skills": 286,
    "Average_Salary": 8707
  },
  {
    "skill_id": 220,
    "skills": "gitlab",
    "count_skills": 57,
    "Average_Salary": 8132
  },
  {
    "skill_id": 67,
    "skills": "db2",
    "count_skills": 58,
    "Average_Salary": 7867
  },
  {
    "skill_id": 14,
    "skills": "c#",
    "count_skills": 112,
    "Average_Salary": 7727
  },
  {
    "skill_id": 29,
    "skills": "julia",
    "count_skills": 19,
    "Average_Salary": 7489
  },
  {
    "skill_id": 23,
    "skills": "crystal",
    "count_skills": 82,
    "Average_Salary": 7323
  },
  {
    "skill_id": 16,
    "skills": "t-sql",
    "count_skills": 123,
    "Average_Salary": 7051
  },
  {
    "skill_id": 2,
    "skills": "nosql",
    "count_skills": 187,
    "Average_Salary": 7050
  },
  {
    "skill_id": 199,
    "skills": "spss",
    "count_skills": 318,
    "Average_Salary": 6956
  },
  {
    "skill_id": 5,
    "skills": "r",
    "count_skills": 2142,
    "Average_Salary": 6944
  },
  {
    "skill_id": 234,
    "skills": "confluence",
    "count_skills": 182,
    "Average_Salary": 6903
  },
  {
    "skill_id": 80,
    "skills": "snowflake",
    "count_skills": 608,
    "Average_Salary": 6873
  },
  {
    "skill_id": 204,
    "skills": "visio",
    "count_skills": 141,
    "Average_Salary": 6797
  }
]
*/

-- BARCHART (USING PYTHON LIBRARY PANDAS AND MATPLOTLIB)

/*

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.ticker as ticker

# 1. Membaca file CSV
df = pd.read_csv('Optimal_Skills.csv')

# 2. Mengurutkan data secara menaik agar gaji tertinggi tampil di posisi paling atas pada barh
df_sorted = df.sort_values(by='Average_Salary', ascending=True).reset_index(drop=True)
avg_overall = df_sorted['Average_Salary'].mean()

# 3. Membuat figure dan axes dengan tinggi yang lega untuk 25 baris
fig, ax = plt.subplots(figsize=(10.5, 9.5))

# Menentukan warna bar (sorot 3 skill teratas dengan biru tua, sisanya biru lebih lembut)
colors = ['#6baed6'] * (len(df_sorted) - 3) + ['#2171b5'] * 3

# 4. Membuat horizontal bar chart
bars = ax.barh(
    df_sorted['skills'].str.title(),
    df_sorted['Average_Salary'],
    color=colors,
    height=0.68,
    edgecolor='none',
    zorder=2
)

# Menambahkan garis vertikal rata-rata keseluruhan sebagai referensi
ax.axvline(avg_overall, color='#ef4444', linestyle='--', linewidth=1.3, alpha=0.85, zorder=1)
ax.text(
    avg_overall,
    -0.85,
    f'Rata-rata: ${avg_overall:,.0f}',
    color='#b91c1c',
    fontsize=9,
    fontweight='bold',
    va='top',
    ha='center',
    bbox=dict(facecolor='white', edgecolor='none', alpha=0.95, pad=1.5),
    zorder=4
)

# 5. Menambahkan label gaji dan jumlah permintaan (count_skills) di ujung kanan setiap bar
for bar, count in zip(bars, df_sorted['count_skills']):
    width = bar.get_width()
    ax.text(
        width + (df_sorted['Average_Salary'].max() * 0.012),
        bar.get_y() + bar.get_height() / 2,
        f'${int(width):,} ({count:,} lowongan)',
        va='center',
        ha='left',
        fontsize=9,
        fontweight='bold',
        color='#1f2937',
        bbox=dict(facecolor='white', edgecolor='none', alpha=0.85, pad=0.8),
        zorder=4
    )

# 6. Mengatur judul, subjudul, dan label sumbu
ax.text(
    0, 1.055,
    'Optimal Skills for Data Analyst (Salary & Demand)',
    transform=ax.transAxes,
    fontsize=16,
    fontweight='bold',
    color='#111827',
    ha='left'
)
ax.text(
    0, 1.022,
    'Berdasarkan rata-rata gaji (Average_Salary) dan jumlah permintaan (count_skills) dari Optimal_Skills.csv',
    transform=ax.transAxes,
    fontsize=10.5,
    color='#6b7280',
    ha='left'
)

ax.set_xlabel('Rata-rata Gaji (USD)', fontsize=11, labelpad=14, color='#374151')
ax.set_ylabel('Skill', fontsize=11, labelpad=10, color='#374151')

# Format angka sumbu X sebagai mata uang USD dengan pemisah ribuan
ax.xaxis.set_major_formatter(ticker.StrMethodFormatter('${x:,.0f}'))

# Batas sumbu X & Y agar label tidak terpotong
ax.set_xlim(0, df_sorted['Average_Salary'].max() * 1.24)
ax.set_ylim(-1.4, len(df_sorted) - 0.3)

# Merapikan garis tepi (spines) dan grid
ax.spines['top'].set_visible(False)
ax.spines['right'].set_visible(False)
ax.spines['left'].set_color('#d1d5db')
ax.spines['bottom'].set_color('#d1d5db')
ax.xaxis.grid(True, linestyle='--', alpha=0.5, color='#d1d5db', zorder=0)
ax.set_axisbelow(True)

# Mengatur ukuran font tick label
ax.tick_params(axis='y', labelsize=10, colors='#1f2937')
ax.tick_params(axis='x', labelsize=9.5, colors='#4b5563')

# 7. Mengatur margin & menyimpan grafik
plt.tight_layout(rect=[0, 0.01, 1, 0.96])
plt.savefig('optimal_skills.png', dpi=300, bbox_inches='tight')
plt.show()

*/