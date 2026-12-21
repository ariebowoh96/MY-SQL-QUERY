/*
Answer: What are the top skills based on salary?
- Look at the average salary associated with each skill for Data Analyst positions
- Focuses on roles with specified salaries, regardless of location
- Why? It reveals how different skills impact salary levels for Data Analysts and 
    helps identify the most financially rewarding skills to acquire or improve
*/

/* ============================================================================
   3. TOP PAYING SKILLS
   Tujuan: Mengetahui 25 skill dengan rata-rata gaji tahunan tertinggi 
           untuk lowongan Data Analyst remote (WFH).
   ============================================================================ */
SELECT
    SD.skills,
    ROUND(AVG(JP.salary_year_avg), 0) AS Average_Salary  -- Rata-rata gaji, dibulatkan tanpa desimal
FROM 
    job_postings_fact AS JP
INNER JOIN
    skills_job_dim AS SJ 
    ON JP.job_id = SJ.job_id
INNER JOIN
    skills_dim AS SD 
    ON SJ.skill_id = SD.skill_id
WHERE
    JP.job_title_short = 'Data Analyst'   -- Filter posisi Data Analyst
    AND JP.salary_year_avg IS NOT NULL    -- Hanya hitung data yang memiliki nilai gaji
    AND JP.job_work_from_home = TRUE      -- Filter khusus lowongan work from home / remote
GROUP BY
    SD.skills                             -- Kelompokkan berdasarkan nama skill
ORDER BY
    Average_Salary DESC                   -- Urutkan dari rata-rata gaji tertinggi
LIMIT 25;                                 -- Ambil 25 skill teratas



SELECT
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
    SD.skills
ORDER BY
    Average_Salary DESC
LIMIT 25

/*
Here's a breakdown of the results for top paying skills for Data Analysts:
- High Demand for Big Data & ML Skills: Top salaries are commanded by analysts skilled in big data technologies (PySpark, Couchbase), machine learning tools (DataRobot, Jupyter), and Python libraries (Pandas, NumPy), reflecting the industry's high valuation of data processing and predictive modeling capabilities.
- Software Development & Deployment Proficiency: Knowledge in development and deployment tools (GitLab, Kubernetes, Airflow) indicates a lucrative crossover between data analysis and engineering, with a premium on skills that facilitate automation and efficient data pipeline management.
- Cloud Computing Expertise: Familiarity with cloud and data engineering tools (Elasticsearch, Databricks, GCP) underscores the growing importance of cloud-based analytics environments, suggesting that cloud proficiency significantly boosts earning potential in data analytics.


-- OUTPUT
/*
[
    {
        "skills": "couchbase",
        "Average_Salary": "160515"
    },
    {
        "skills": "erlang",
        "Average_Salary": "72500"
    },
    {
        "skills": "sqlite",
        "Average_Salary": "66875"
    },
    {
        "skills": "watson",
        "Average_Salary": "53505"
    },
    {
        "skills": "pascal",
        "Average_Salary": "46000"
    },
    {
        "skills": "datarobot",
        "Average_Salary": "38872"
    },
    {
        "skills": "ibm cloud",
        "Average_Salary": "37167"
    },
    {
        "skills": "sass",
        "Average_Salary": "33750"
    },
    {
        "skills": "colocation",
        "Average_Salary": "33750"
    },
    {
        "skills": "twilio",
        "Average_Salary": "31750"
    },
    {
        "skills": "golang",
        "Average_Salary": "24167"
    },
    {
        "skills": "arch",
        "Average_Salary": "18389"
    },
    {
        "skills": "terminal",
        "Average_Salary": "15357"
    },
    {
        "skills": "atlassian",
        "Average_Salary": "15251"
    },
    {
        "skills": "rust",
        "Average_Salary": "13929"
    },
    {
        "skills": "mariadb",
        "Average_Salary": "13571"
    },
    {
        "skills": "webex",
        "Average_Salary": "13542"
    },
    {
        "skills": "c++",
        "Average_Salary": "13439"
    },
    {
        "skills": "vb.net",
        "Average_Salary": "12857"
    },
    {
        "skills": "planner",
        "Average_Salary": "12000"
    },
    {
        "skills": "phoenix",
        "Average_Salary": "11439"
    },
    {
        "skills": "bash",
        "Average_Salary": "11360"
    },
    {
        "skills": "microsoft teams",
        "Average_Salary": "10982"
    },
    {
        "skills": "clickup",
        "Average_Salary": "10000"
    },
    {
        "skills": "bitbucket",
        "Average_Salary": "9956"
    }
]
*/

-- BARCHART (USING PYTHON LIBRARY PANDAS AND MATPLOTLIB)

/*

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.ticker as ticker

# 1. Membaca file CSV
df = pd.read_csv('Top_Paying_Skills.csv')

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

# Menambahkan garis vertikal rata-rata keseluruhan di belakang label teks
ax.axvline(avg_overall, color='#ef4444', linestyle='--', linewidth=1.3, alpha=0.85, zorder=1)
ax.text(
    avg_overall + 1800,
    0.4,
    f'Rata-rata: ${avg_overall:,.0f}',
    color='#b91c1c',
    fontsize=9,
    fontweight='bold',
    va='bottom',
    ha='left',
    bbox=dict(facecolor='white', edgecolor='none', alpha=0.9, pad=1.5),
    zorder=4
)

# 5. Menambahkan label nilai gaji di ujung kanan setiap bar
for bar in bars:
    width = bar.get_width()
    ax.text(
        width + (df_sorted['Average_Salary'].max() * 0.012),
        bar.get_y() + bar.get_height() / 2,
        f'${int(width):,}',
        va='center',
        ha='left',
        fontsize=9.5,
        fontweight='bold',
        color='#1f2937',
        bbox=dict(facecolor='white', edgecolor='none', alpha=0.85, pad=0.8),
        zorder=4
    )

# 6. Mengatur judul, subjudul, dan label sumbu
ax.text(
    0, 1.055,
    'Top 25 Paying Skills for Data Analyst',
    transform=ax.transAxes,
    fontsize=16,
    fontweight='bold',
    color='#111827',
    ha='left'
)
ax.text(
    0, 1.022,
    'Berdasarkan rata-rata gaji tahunan (Average_Salary) dari Top_Paying_Skills.csv',
    transform=ax.transAxes,
    fontsize=10.5,
    color='#6b7280',
    ha='left'
)

ax.set_xlabel('Rata-rata Gaji (USD)', fontsize=11, labelpad=10, color='#374151')
ax.set_ylabel('Skill', fontsize=11, labelpad=10, color='#374151')

# Format angka sumbu X sebagai mata uang USD dengan pemisah ribuan
ax.xaxis.set_major_formatter(ticker.StrMethodFormatter('${x:,.0f}'))

# Batas sumbu X agar label di kanan tidak terpotong
ax.set_xlim(0, df_sorted['Average_Salary'].max() * 1.18)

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
plt.savefig('top_25_paying_skills.png', dpi=300, bbox_inches='tight')
plt.show()

*/