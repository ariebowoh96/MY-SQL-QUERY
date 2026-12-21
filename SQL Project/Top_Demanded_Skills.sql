/*
Question: What are the most in-demand skills for data analysts?
- Join job postings to inner join table similar to query 2
- Identify the top 5 in-demand skills for a data analyst.
- Focus on all job postings.
- Why? Retrieves the top 5 skills with the highest demand in the job market, 
    providing insights into the most valuable skills for job seekers.
*/

/* ============================================================================
   2. TOP DEMANDED SKILLS
   Tujuan: Mengetahui 5 skill yang paling sering diminta (paling populer) 
           untuk posisi Data Analyst.
   ============================================================================ */
SELECT
    SD.skills,
    COUNT(SJ.job_id) AS count_skills      -- Hitung berapa kali setiap skill muncul di lowongan
FROM 
    job_postings_fact AS JP
INNER JOIN
    skills_job_dim AS SJ 
    ON JP.job_id = SJ.job_id              -- Hubungkan lowongan dengan relasi skill
INNER JOIN
    skills_dim AS SD 
    ON SJ.skill_id = SD.skill_id          -- Ambil nama skill
WHERE
    JP.job_title_short = 'Data Analyst'   -- Filter khusus posisi Data Analyst
GROUP BY
    SD.skills                             -- Kelompokkan data berdasarkan nama skill
ORDER BY
    count_skills DESC                     -- Urutkan dari jumlah permintaan terbanyak
LIMIT 5;                                  -- Ambil 5 skill teratas



SELECT
    SD.skills,
    COUNT(SJ.job_id) AS count_skills
FROM 
job_postings_fact AS JP
INNER JOIN
    skills_job_dim AS SJ ON JP.job_id = SJ.job_id
INNER JOIN
    skills_dim AS SD ON SJ.skill_id = SD.skill_id
WHERE
    JP.job_title_short = 'Data Analyst'
GROUP BY
    SD.skills
ORDER BY
    count_skills DESC
LIMIT 5

/*
Here's the breakdown of the most demanded skills for data analysts in 2023
SQL and Excel remain fundamental, emphasizing the need for strong foundational skills in data processing and spreadsheet manipulation.
Programming and Visualization Tools like Python, Tableau, and Power BI are essential, pointing towards the increasing importance of technical skills in data storytelling and decision support.


--OUTPUT

[
    {
        "skills": "sql",
        "count_skills": "92628"
    },
    {
        "skills": "excel",
        "count_skills": "67031"
    },
    {
        "skills": "python",
        "count_skills": "57326"
    },
    {
        "skills": "tableau",
        "count_skills": "46554"
    },
    {
        "skills": "power bi",
        "count_skills": "39468"
    }
]

-- BARCHART (USING PYTHON LIBRARY PANDAS AND MATPLOTLIB)

/*

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.ticker as ticker

# 1. Membaca file CSV
df = pd.read_csv('Top_demanded_skills.csv')

# 2. Mengurutkan data secara menaik agar peringkat #1 tampil di paling atas pada barh
df_sorted = df.sort_values(by='count_skills', ascending=True).reset_index(drop=True)
total_top5 = df_sorted['count_skills'].sum()

# 3. Membuat figure dan axes
fig, ax = plt.subplots(figsize=(10, 5.5))

# Menentukan warna (sorot skill #1 dengan warna biru paling gelap, sisanya biru lebih lembut)
colors = ['#6baed6'] * (len(df_sorted) - 1) + ['#2171b5']

# 4. Membuat horizontal bar chart
bars = ax.barh(
    df_sorted['skills'].str.upper(),
    df_sorted['count_skills'],
    color=colors,
    height=0.6,
    edgecolor='none'
)

# 5. Menambahkan label nilai (dengan pemisah ribuan) dan persentase di ujung setiap bar
for bar in bars:
    width = bar.get_width()
    pct = (width / total_top5) * 100
    ax.text(
        width + (df_sorted['count_skills'].max() * 0.015),
        bar.get_y() + bar.get_height() / 2,
        f'{int(width):,} ({pct:.1f}%)',
        va='center',
        ha='left',
        fontsize=10.5,
        fontweight='bold',
        color='#1f2937'
    )

# 6. Mengatur judul, subjudul, dan label sumbu
ax.text(
    0, 1.11,
    'Top 5 Most Demanded Skills',
    transform=ax.transAxes,
    fontsize=16,
    fontweight='bold',
    color='#111827',
    ha='left'
)
ax.text(
    0, 1.04,
    'Berdasarkan jumlah permintaan (count_skills) dari Top_demanded_skills.csv',
    transform=ax.transAxes,
    fontsize=10.5,
    color='#6b7280',
    ha='left'
)

ax.set_xlabel('Jumlah Permintaan (Count)', fontsize=11, labelpad=10, color='#374151')
ax.set_ylabel('Skill', fontsize=11, labelpad=10, color='#374151')

# Format angka sumbu X dengan pemisah ribuan
ax.xaxis.set_major_formatter(ticker.StrMethodFormatter('{x:,.0f}'))

# Batas sumbu X agar label di ujung kanan tidak terpotong
ax.set_xlim(0, df_sorted['count_skills'].max() * 1.24)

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

# Catatan kaki penjelasan persentase
fig.text(
    0.125, 0.015,
    f'Catatan: Persentase dihitung dari total akumulasi 5 skill teratas ({total_top5:,}).',
    fontsize=8.5,
    color='#6b7280',
    style='italic'
)

# 7. Mengatur margin & menyimpan grafik
plt.tight_layout(rect=[0, 0.04, 1, 0.94])
plt.savefig('top_demanded_skills.png', dpi=300, bbox_inches='tight')
plt.show()

*/
