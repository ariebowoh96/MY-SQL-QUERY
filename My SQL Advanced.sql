-- =====================================================================
-- BAGIAN AWAL: PERAWATAN & MANAJEMEN TABEL
-- =====================================================================

-- ANALYZE TABLE: Menganalisis dan memperbarui statistik indeks tabel agar
-- query optimizer MySQL bisa membuat rencana eksekusi yang lebih cepat.
ANALYZE TABLE job_posting_fact;

-- OPTIMIZE TABLE: Merapikan ulang ruang penyimpanan fisik tabel (defragmentasi)
-- untuk menghemat ruang disk dan meningkatkan performa baca/tulis.
OPTIMIZE TABLE job_posting_fact;

-- DROP TABLE: Menghapus tabel beserta seluruh data dan strukturnya secara permanen.
-- (Hati-hati: perintah ini tidak bisa di-undo)
DROP TABLE job_postings_fact;


-- =====================================================================
-- 1. AGREGASI GAJI BERDASARKAN NAMA PEKERJAAN
-- =====================================================================
-- Fungsi yang dipakai:
-- - AS: Memberi alias (nama sementara) pada kolom hasil query.
-- - AVG(): Menghitung rata-rata nilai.
-- - MIN(): Mencari nilai terkecil.
-- - MAX(): Mencari nilai terbesar.
-- - GROUP BY: Mengelompokkan baris berdasarkan nilai kolom tertentu.
SELECT
    job_title_short AS Jobs,
    AVG(salary_year_avg) AS Average_salary,
    MIN(salary_year_avg) AS Min_salary,
    MAX(salary_year_avg) AS Max_salary
FROM
    job_postings_fact
GROUP BY    
    job_title_short;


-- =====================================================================
-- 2. MENGGANTI NAMA TABEL
-- =====================================================================
-- RENAME TABLE: Mengubah nama tabel dari job_posting_fact menjadi job_postings_fact.
RENAME TABLE job_posting_fact TO job_postings_fact;


-- =====================================================================
-- 3. OPERASI ARITMATIKA & SEGMENTASI DENGAN CASE WHEN
-- =====================================================================
-- Fungsi yang dipakai:
-- - Operasi aritmatika (/, *): Membagi dan mengalikan nilai antar kolom.
-- - CASE ... WHEN ... THEN ... ELSE ... END: Logika percabangan (mirip IF-ELSE)
--   untuk membuat kategori/label berdasarkan kondisi tertentu.
-- - BETWEEN a AND b: Mengecek apakah nilai berada di rentang a sampai b (inklusif).
-- - ORDER BY ... DESC: Mengurutkan hasil dari nilai terbesar ke terkecil.
SELECT
    hours_rate,
    hours_spent,
    (hours_spent / hours_rate) AS ratio_lower,
    (hours_rate * hours_spent) AS task_priority,
    (hours_rate * hours_spent) / (hours_spent / hours_rate) AS total_priority,
    CASE
        WHEN (hours_rate * hours_spent) / (hours_spent / hours_rate) BETWEEN 0 AND 2000 THEN 'Low'
        WHEN (hours_rate * hours_spent) / (hours_spent / hours_rate) BETWEEN 2001 AND 5000 THEN 'Medium'
        ELSE 'High'
    END AS priority_segment
FROM
    invoices_fact
ORDER BY
    (hours_rate * hours_spent) / (hours_spent / hours_rate) DESC;


-- =====================================================================
-- 4. SIMULASI KENAIKAN TARIF & FILTERING DENGAN WHERE
-- =====================================================================
-- Fungsi yang dipakai:
-- - Aritmatika (+, *): Menambah tarif per jam sebesar 5 lalu mengalikan dengan jam kerja.
-- - WHERE: Menyaring baris data agar hanya menampilkan total proyek > 1000.
SELECT
    project_company,
    nerd_id,
    nerd_role,
    hours_spent,
    hours_rate AS rate_original,
    hours_rate + 5 AS rate_hike,
    (hours_rate + 5) * hours_spent AS Project_total
FROM
    invoices_fact
WHERE
    (hours_rate + 5) * hours_spent > 1000;


-- =====================================================================
-- 5. KONVERSI TANGGAL EXCEL & FILTER GAJI
-- =====================================================================
-- Fungsi yang dipakai:
-- - DATE_ADD(tanggal, INTERVAL x DAY): Menambahkan sejumlah hari ke tanggal dasar.
--   '1899-12-30' umum dipakai untuk mengonversi angka serial tanggal dari Excel.
-- - OR: Operator logika (salah satu kondisi benar sudah cukup).
--   (Catatan: '> 65000 OR >= 65000' sebenarnya sama artinya dengan '>= 65000')
SELECT
    job_id,
    job_title_short,
    job_location,
    job_via,
    DATE_ADD('1899-12-30', INTERVAL job_posted_date DAY) AS job_posted_date,
    salary_year_avg
FROM
    job_postings_fact
WHERE
    salary_year_avg > 65000 OR salary_year_avg >= 65000;


-- =====================================================================
-- 6. PENCARIAN TEKS DENGAN LIKE & WILDCARD
-- =====================================================================
-- Fungsi yang dipakai:
-- - LIKE '%kata%': Mencari teks yang mengandung 'kata' di posisi mana pun.
--   Tanda '%' mewakili nol atau lebih karakter bebas.
-- - NOT LIKE: Mengecualikan baris yang mengandung pola teks tertentu.
-- - AND / OR: Menggabungkan beberapa syarat pencarian.
SELECT
    job_title,
    job_location AS location,
    salary_year_avg AS average_yearly_salary
FROM
    job_postings_fact
WHERE
    (job_title LIKE '%Data%' OR job_title LIKE '%Business%')
    AND (job_title LIKE '%Analyst%')
    AND (job_title NOT LIKE '%Senior%');


-- =====================================================================
-- 7. AGREGASI, FORMAT ANGKA, & FILTER HASIL GRUP (HAVING)
-- =====================================================================
-- Fungsi yang dipakai:
-- - COUNT(): Menghitung jumlah baris/data.
-- - FORMAT(angka, 0): Memformat angka dengan pemisah ribuan dan 0 desimal (output berupa teks).
-- - HAVING: Menyaring hasil setelah dikelompokkan dengan GROUP BY.
-- - ORDER BY ... ASC: Mengurutkan hasil secara menaik (A-Z).
SELECT
    job_title_short AS Jobs,
    COUNT(job_title_short) AS Job_count,
    FORMAT(AVG(salary_year_avg), 0) AS Average_salary,
    MIN(salary_year_avg) AS Min_salary,
    MAX(salary_year_avg) AS Max_salary
FROM
    job_postings_fact
GROUP BY    
    job_title_short
HAVING
    COUNT(job_title_short) > 1000
ORDER BY
    job_title_short ASC;


-- =====================================================================
-- 8. LATIHAN AGREGASI & PENGECEKAN NULL
-- =====================================================================

-- Problem 1: Rata-rata gaji tahunan khusus pekerjaan remote (WFH)
-- - SUM(): Menjumlahkan semua nilai.
-- - ROUND(angka, 0): Membulatkan angka ke bilangan bulat terdekat.
-- - IS NOT NULL: Memastikan kolom tidak kosong.
SELECT
    ROUND(SUM(salary_year_avg) / COUNT(job_work_from_home), 0) AS avg_yearly_salary
FROM 
    job_postings_fact
WHERE 
    job_work_from_home = TRUE
    AND salary_year_avg IS NOT NULL;

-- Problem 2: Menghitung jumlah lowongan yang menyediakan asuransi kesehatan
SELECT
    COUNT(job_health_insurance)
FROM
    job_postings_fact
WHERE 
    job_health_insurance = TRUE;

-- Problem 3: Menghitung jumlah lowongan kerja per negara (diurutkan A-Z)
SELECT
    job_country,
    COUNT(job_id) AS job_count
FROM
    job_postings_fact
WHERE
    job_country IS NOT NULL
GROUP BY
    job_country
ORDER BY 
    job_country ASC;


-- =====================================================================
-- 9. MENGHITUNG BIAYA PROYEK PER PROJECT_ID
-- =====================================================================
-- Menghitung total biaya proyek asli dan simulasi jika tarif naik +5 per jam.
SELECT
    project_id,
    hours_spent,
    hours_rate,
    SUM(hours_spent * hours_rate) AS Project_cost,
    SUM(hours_spent * (hours_rate + 5)) AS Project_cost_add
FROM
    invoices_fact
WHERE
    project_id IS NOT NULL
GROUP BY
    project_id,
    hours_spent,
    hours_rate
ORDER BY    
    project_id;


-- =====================================================================
-- 10. FILTER DATA NULL DAN NOT NULL
-- =====================================================================

-- Problem 1: Mengambil daftar skill yang memiliki tipe (tidak NULL)
SELECT
    skill_id,
    skills
FROM
    skills_dim
WHERE
    type IS NOT NULL;

-- Problem 2: Mengambil lowongan yang sama sekali tidak mencantumkan gaji tahunan maupun per jam
-- - IS NULL: Mengecek apakah nilai kolom kosong.
SELECT
    job_id,
    job_title,
    salary_year_avg,
    salary_hour_avg
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NULL
    AND salary_hour_avg IS NULL;


-- =====================================================================
-- 11. PENGGABUNGAN TABEL (JOIN: LEFT, RIGHT, INNER)
-- =====================================================================

-- LEFT JOIN: Mengambil semua data dari tabel kiri (job_postings_fact)
-- dan data yang cocok dari tabel kanan (company_dim). Jika tidak cocok, hasil NULL.
SELECT 
    JP.job_id,
    JP.job_title_short,
    JP.company_id,
    CD.name AS company
FROM
    job_postings_fact AS JP
LEFT JOIN 
    company_dim AS CD
    ON JP.company_id = CD.company_id;

-- RIGHT JOIN: Kebalikan LEFT JOIN; mengambil semua data dari tabel kanan (company_dim)
-- dan data yang cocok dari tabel kiri (job_postings_fact).
SELECT 
    JP.job_id,
    JP.job_title_short,
    JP.company_id,
    CD.name AS company
FROM
    job_postings_fact AS JP
RIGHT JOIN 
    company_dim AS CD
    ON JP.company_id = CD.company_id;

-- INNER JOIN: Hanya mengambil data yang memiliki pasangan di kedua tabel.
SELECT
    SJ.job_id,
    JP.job_title
FROM
    job_postings_fact AS JP
INNER JOIN
    skills_job_dim AS SJ
    ON JP.job_id = SJ.job_id
WHERE
    JP.job_id IS NOT NULL
ORDER BY
    JP.job_id ASC;

-- Multiple INNER JOIN (3 tabel): Mencari skill bertipe 'programming' untuk posisi 'Data Analyst'.
SELECT
    JP.job_id,
    SJ.skill_id,
    JP.job_title,
    SD.skills,
    SD.type
FROM
    job_postings_fact AS JP
INNER JOIN
    skills_job_dim AS SJ
    ON JP.job_id = SJ.job_id
INNER JOIN
    skills_dim AS SD
    ON SJ.skill_id = SD.skill_id
WHERE
    JP.job_title = 'Data Analyst'
    AND SD.type = 'programming'
ORDER BY
    JP.job_id ASC;

-- Problem 1: Menampilkan lowongan 'Data Scientist' beserta nama perusahaannya.
SELECT
    JP.job_title,
    CD.name
FROM
    job_postings_fact AS JP
INNER JOIN
    company_dim AS CD
    ON JP.company_id = CD.company_id
WHERE
    JP.job_title = 'Data Scientist';

-- Problem 2: Memilih database aktif lalu mencari lowongan di New York dengan asuransi kesehatan.
-- - USE: Menentukan database yang sedang dipakai.
USE db_barrouse;

SELECT
    JP.job_title,
    SD.skills,
    JP.job_location
FROM
    job_postings_fact AS JP
LEFT JOIN
    skills_job_dim AS SJ
    ON JP.job_id = SJ.job_id
LEFT JOIN
    skills_dim AS SD
    ON SJ.skill_id = SD.skill_id
WHERE
    JP.job_location = 'New York'
    AND JP.job_health_insurance = TRUE
ORDER BY
    JP.job_title ASC;


-- =====================================================================
-- 12. DDL & DML: CREATE, INSERT, TRUNCATE, ALTER, UPDATE
-- =====================================================================

-- Pindah ke database db_fake
USE db_fake;

-- CREATE TABLE: Membuat tabel baru beserta nama kolom dan tipe datanya.
CREATE TABLE job_applied (
    job_id INT,
    app_sent_date DATE,
    custom_resume BOOLEAN,
    resume_title_name VARCHAR(256),
    cover_letter_sent BOOLEAN,
    cover_letter_file_name VARCHAR(256),
    status VARCHAR(50)
);

-- DESC & SHOW COLUMNS: Melihat struktur kolom, tipe data, dan aturan nullability tabel.
DESC job_applied;
SHOW COLUMNS FROM job_applied;

-- INSERT INTO ... VALUES: Memasukkan banyak baris data sekaligus ke dalam tabel.
INSERT INTO job_applied (
    job_id,
    app_sent_date,
    custom_resume,
    resume_title_name,
    cover_letter_sent,
    cover_letter_file_name,
    status
)
VALUES
(101, '2026-01-05', TRUE, 'Resume_Data_Analyst', TRUE, 'Cover_Letter_101.pdf', 'Applied'),
(102, '2026-01-06', TRUE, 'Resume_SQL_Developer', FALSE, NULL, 'Applied'),
(103, '2026-01-07', FALSE, 'Resume_General', TRUE, 'Cover_Letter_103.pdf', 'Interview'),
(104, '2026-01-08', TRUE, 'Resume_Python_Analyst', TRUE, 'Cover_Letter_104.pdf', 'Rejected'),
(105, '2026-01-09', FALSE, 'Resume_General', FALSE, NULL, 'Applied'),
(106, '2026-01-10', TRUE, 'Resume_Business_Analyst', TRUE, 'Cover_Letter_106.pdf', 'Interview'),
(107, '2026-01-11', TRUE, 'Resume_Data_Engineer', FALSE, NULL, 'Applied'),
(108, '2026-01-12', FALSE, 'Resume_General', TRUE, 'Cover_Letter_108.pdf', 'Rejected'),
(109, '2026-01-13', TRUE, 'Resume_Power_BI_Analyst', TRUE, 'Cover_Letter_109.pdf', 'Applied'),
(110, '2026-01-14', TRUE, 'Resume_SQL_Developer', FALSE, NULL, 'Interview'),
(111, '2026-01-15', FALSE, 'Resume_General', TRUE, 'Cover_Letter_111.pdf', 'Applied'),
(112, '2026-01-16', TRUE, 'Resume_Data_Analyst', TRUE, 'Cover_Letter_112.pdf', 'Rejected'),
(113, '2026-01-17', TRUE, 'Resume_Python_Analyst', FALSE, NULL, 'Applied'),
(114, '2026-01-18', FALSE, 'Resume_General', TRUE, 'Cover_Letter_114.pdf', 'Interview'),
(115, '2026-01-19', TRUE, 'Resume_Data_Engineer', TRUE, 'Cover_Letter_115.pdf', 'Applied'),
(116, '2026-01-20', TRUE, 'Resume_Business_Analyst', FALSE, NULL, 'Rejected'),
(117, '2026-01-21', FALSE, 'Resume_General', TRUE, 'Cover_Letter_117.pdf', 'Applied'),
(118, '2026-01-22', TRUE, 'Resume_Power_BI_Analyst', TRUE, 'Cover_Letter_118.pdf', 'Interview'),
(119, '2026-01-23', TRUE, 'Resume_SQL_Developer', FALSE, NULL, 'Applied'),
(120, '2026-01-24', FALSE, 'Resume_General', TRUE, 'Cover_Letter_120.pdf', 'Rejected');

-- TRUNCATE: Mengosongkan seluruh isi baris tabel dengan cepat tanpa menghapus struktur tabel.
TRUNCATE job_applied;

-- Menampilkan semua baris yang memakai custom_resume = TRUE.
SELECT *
FROM job_applied
WHERE custom_resume = TRUE;

-- Pindah ke database db_barrouse
USE db_barrouse;

-- ALTER TABLE ... ADD: Menambahkan kolom baru bernama 'contact' bertipe VARCHAR(50).
ALTER TABLE job_applied
ADD contact VARCHAR(50);

SELECT * FROM job_applied;

-- UPDATE ... SET ... CASE ... WHERE IN:
-- Memperbarui nilai kolom 'contact' berbeda-beda untuk tiap job_id dalam satu query.
UPDATE job_applied
SET
    contact = CASE
        WHEN job_id = 101 THEN 'Ray Bocino'
        WHEN job_id = 102 THEN 'Roman Kray'
        WHEN job_id = 103 THEN 'Lamar Davis'
        WHEN job_id = 104 THEN 'Mikhail Zeeb'
        WHEN job_id = 105 THEN 'Roy Deney'
        WHEN job_id = 106 THEN 'Darko Brevic'
        WHEN job_id = 107 THEN 'Vincenzo Lima'
        WHEN job_id = 108 THEN 'Claudio Zem'
        WHEN job_id = 109 THEN 'Juan Cortez'
        WHEN job_id = 110 THEN 'Troy Deeny'
        WHEN job_id = 111 THEN 'Danny Well'
        WHEN job_id = 112 THEN 'Wayne Bryce'
        WHEN job_id = 113 THEN 'Khamal Kumar'
        WHEN job_id = 114 THEN 'Lee Jae Suk'
        WHEN job_id = 115 THEN 'Jimmy Pegolo'
        WHEN job_id = 116 THEN 'Lian Brycle'
        WHEN job_id = 117 THEN 'Lukas Barr'
        WHEN job_id = 118 THEN 'Bara Khol'
        WHEN job_id = 119 THEN 'Lukas Diamante'
        WHEN job_id = 120 THEN 'Rosio Lozio'
    END
WHERE job_id IN (101,102,103,104,105,106,107,108,109,110,
                 111,112,113,114,115,116,117,118,119,120);

-- Mengubah nama kolom 'contact' menjadi 'contact_name'.
ALTER TABLE job_applied
RENAME COLUMN contact TO contact_name;

-- Mengubah tipe data kolom 'contact_name' menjadi TEXT.
ALTER TABLE job_applied
MODIFY COLUMN contact_name TEXT;

-- Menghapus kolom 'contact_name' dari tabel.
ALTER TABLE job_applied
DROP COLUMN contact_name;

SELECT * FROM job_applied;

-- Memperbarui status menjadi 'Interview' untuk job_id 119 dan 120.
UPDATE job_applied
SET
    status = CASE
        WHEN job_id = 119 THEN 'Interview'
        WHEN job_id = 120 THEN 'Interview'
    END
WHERE job_id IN (119, 120);

-- Memperbarui dua kolom sekaligus (status dan contact_name) hanya untuk job_id 102.
UPDATE job_applied
SET
    status = 'Interview',
    contact_name = 'Roman Fominok'
WHERE job_id = 102;


-- =====================================================================
-- 13. FUNGSI TANGGAL DASAR & IMPORT FILE CSV (LOAD DATA)
-- =====================================================================

USE db_barrouse;
SELECT * FROM job_postings_fact;

-- Menampilkan string tanggal statis.
SELECT '2026-10-02';

-- NOW(): Mengambil tanggal dan waktu saat ini.
-- DATE_ADD(..., INTERVAL 3 MONTH): Menambah 3 bulan dari waktu saat ini.
SELECT DATE_ADD(NOW(), INTERVAL 3 MONTH);

-- DATE_SUB(..., INTERVAL 3 MONTH): Mengurangi 3 bulan dari waktu saat ini.
SELECT DATE_SUB(NOW(), INTERVAL 3 MONTH);

DESC job_postings_fact;

-- LOAD DATA LOCAL INFILE: Mengimpor data dari file CSV lokal langsung ke tabel MySQL.
-- - CHARACTER SET utf8mb4: Mendukung karakter internasional & emoji.
-- - FIELDS TERMINATED BY ',': Pemisah antar kolom adalah koma.
-- - OPTIONALLY ENCLOSED BY '"': Teks boleh diapit tanda kutip ganda.
-- - LINES TERMINATED BY '\n': Pemisah antar baris adalah newline.
-- - IGNORE 1 LINES: Melewati baris pertama (header CSV).
DESCRIBE skills_job_dim;

LOAD DATA LOCAL INFILE
'C:\\Users\\Windows\\Desktop\\PHY\\MY SQL\\company_dim.csv'
INTO TABLE company_dim
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE
'C:\\Users\\Windows\\Desktop\\PHY\\MY SQL\\job_postings_fact.csv'
INTO TABLE job_postings_fact
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE
'C:\\Users\\Windows\\Desktop\\PHY\\MY SQL\\skills_dim.csv'
INTO TABLE skills_dim
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- [CATATAN TYPO]: Di baris OPTIONALLY ENCLOSED BY '"' terdapat huruf 'w' di akhir ('"'w).
-- Hapus huruf 'w' tersebut sebelum dijalankan agar tidak syntax error.
LOAD DATA LOCAL INFILE
'C:\\Users\\Windows\\Desktop\\PHY\\MY SQL\\skills_job_dim.csv'
INTO TABLE skills_job_dim
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

USE sql_course;

-- Mengecek apakah fitur local_infile sedang aktif (ON/OFF).
SHOW GLOBAL VARIABLES LIKE 'local_infile';

SELECT * FROM company_dim;
SELECT * FROM job_postings_fact;
SELECT * FROM skills_dim;
SELECT * FROM skills_job_dim;

-- Menampilkan pesan peringatan dari query terakhir (berguna setelah import CSV).
SHOW WARNINGS;

USE sql_course;

-- Memperbarui statistik indeks dan mengoptimalkan seluruh tabel.
ANALYZE TABLE job_postings_fact;
ANALYZE TABLE company_dim;
ANALYZE TABLE skills_dim;
ANALYZE TABLE skills_job_dim;
OPTIMIZE TABLE job_postings_fact;


-- =====================================================================
-- 13 (LANJUTAN). EKSTRAKSI TANGGAL & KONVERSI ZONA WAKTU
-- =====================================================================

-- YEAR(): Mengambil bagian tahun saja dari tanggal.
SELECT 
    job_title_short AS title,
    job_location AS location,
    YEAR(job_posted_date) AS date
FROM
    job_postings_fact;

-- MONTHNAME(): Mengambil nama bulan (contoh: January, February).
SELECT 
    job_title_short AS title,
    job_location AS location,
    MONTHNAME(job_posted_date) AS date
FROM
    job_postings_fact;

-- CONVERT_TZ(tanggal, zona_asal, zona_tujuan): Mengonversi zona waktu dari UTC (+00:00) ke WIB (+07:00).
SELECT 
    CONVERT_TZ(job_posted_date, '+00:00', '+07:00') AS job_posted_date_wib
FROM
    job_postings_fact;

-- Problem 1: Rata-rata gaji tahunan dan per jam berdasarkan tipe jadwal kerja.
-- [CATATAN LOGIKA]: Bagian WHERE menggunakan job_schedule_type > '2023-06-01'.
-- Kemungkinan yang dimaksud adalah kolom tanggal: job_posted_date > '2023-06-01'.
SELECT
    job_schedule_type,
    AVG(salary_year_avg) AS avg_salary_year,
    AVG(salary_hour_avg) AS avg_salary_hour
FROM
    job_postings_fact
WHERE
    job_schedule_type > '2023-06-01'
GROUP BY
    job_schedule_type
ORDER BY
    AVG(salary_year_avg) DESC;

-- Problem 2: Jumlah lowongan kerja per bulan di tahun 2023 (diurutkan Jan - Des).
SELECT
    MONTHNAME(job_posted_date) AS Month_name,
    COUNT(job_id) AS count
FROM
    job_postings_fact
WHERE
    YEAR(job_posted_date) = 2023
GROUP BY
    MONTH(job_posted_date),
    MONTHNAME(job_posted_date)
ORDER BY
    MONTH(job_posted_date) ASC;

-- Versi menggunakan EXTRACT() & CONVERT_TZ() ke zona waktu -05:00 (EST).
SELECT 
    EXTRACT(MONTH FROM CONVERT_TZ(job_posted_date, '+00:00', '-05:00')) AS month,
    COUNT(job_id) AS job_posting_count
FROM 
    job_postings_fact
WHERE 
    EXTRACT(YEAR FROM CONVERT_TZ(job_posted_date, '+00:00', '-05:00')) = 2023
GROUP BY month
ORDER BY month;

-- Sama seperti di atas, namun menampilkan nama bulan.
SELECT 
    MONTHNAME(CONVERT_TZ(job_posted_date, '+00:00', '-05:00')) AS month_name,
    COUNT(job_id) AS job_posting_count
FROM 
    job_postings_fact
WHERE 
    EXTRACT(YEAR FROM CONVERT_TZ(job_posted_date, '+00:00', '-05:00')) = 2023
GROUP BY 
    EXTRACT(MONTH FROM CONVERT_TZ(job_posted_date, '+00:00', '-05:00')),
    month_name
ORDER BY 
    EXTRACT(MONTH FROM CONVERT_TZ(job_posted_date, '+00:00', '-05:00'));

-- Problem 3: Menampilkan nama perusahaan unik yang menawarkan asuransi kesehatan pada Q2 2023.
-- - SELECT DISTINCT: Menghilangkan duplikat nama perusahaan.
-- - QUARTER(): Mengambil angka kuartal (1–4) dari suatu tanggal.
SELECT DISTINCT
    CD.name AS Company_Name
FROM
    job_postings_fact AS JP
INNER JOIN
    company_dim AS CD
    ON JP.company_id = CD.company_id
WHERE
    JP.job_health_insurance = 1
    AND YEAR(JP.job_posted_date) = 2023
    AND QUARTER(JP.job_posted_date) = 2
ORDER BY
    CD.name;

-- Menghitung distribusi nilai kolom boolean job_work_from_home & job_no_degree_mention.
SELECT
    job_work_from_home,
    COUNT(job_work_from_home) AS count
FROM
    job_postings_fact
GROUP BY
    job_work_from_home;

SELECT
    job_no_degree_mention,
    COUNT(job_no_degree_mention) AS Count
FROM
    job_postings_fact
GROUP BY
    job_no_degree_mention;


-- =====================================================================
-- FIX DATA: CEK & IMPORT ULANG job_postings_fact
-- =====================================================================

SELECT * FROM job_postings_fact;

-- 1. Cek isi asli dan jumlah masing-masing nilai di kolom job_health_insurance
SELECT job_health_insurance, COUNT(*) 
FROM job_postings_fact 
GROUP BY job_health_insurance;

-- 2. Cek rentang tanggal paling awal dan paling akhir
SELECT MIN(job_posted_date), MAX(job_posted_date) 
FROM job_postings_fact;

-- 3. Cek jumlah baris yang berhasil ter-JOIN antara job_postings_fact dan company_dim
SELECT COUNT(*) 
FROM job_postings_fact AS j
INNER JOIN company_dim AS c 
    ON j.company_id = c.company_id;

-- Matikan pengecekan foreign key sementara agar TRUNCATE tidak ditolak
SET FOREIGN_KEY_CHECKS = 0;

-- Kosongkan tabel
TRUNCATE TABLE job_postings_fact;

-- Aktifkan kembali pengecekan foreign key
SET FOREIGN_KEY_CHECKS = 1;

-- Aktifkan izin import file lokal secara global
SET GLOBAL local_infile = 1;

-- Import ulang CSV sekaligus mengonversi teks 'True'/'False' menjadi angka boolean 1/0
-- menggunakan variabel sementara (@nama_kolom) dan klausa SET.
-- - IF(kondisi, nilai_benar, nilai_salah): Percabangan satu baris.
-- - LOWER(): Mengubah teks menjadi huruf kecil semua.
-- - TRIM(): Menghapus spasi berlebih di awal/akhir teks.
LOAD DATA LOCAL INFILE 'C:/Users/Windows/Desktop/PHY/MY SQL/job_postings_fact.csv'
INTO TABLE job_postings_fact
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    job_id,
    company_id,
    job_title_short,
    job_title,
    job_location,
    job_via,
    job_schedule_type,
    @job_work_from_home,
    search_location,
    job_posted_date,
    @job_no_degree_mention,
    @job_health_insurance,
    job_country,
    salary_rate,
    salary_year_avg,
    salary_hour_avg
)
SET
    job_work_from_home = IF(LOWER(TRIM(@job_work_from_home)) = 'true', 1, 0),
    job_no_degree_mention = IF(LOWER(TRIM(@job_no_degree_mention)) = 'true', 1, 0),
    job_health_insurance = IF(LOWER(TRIM(@job_health_insurance)) = 'true', 1, 0);


-- =====================================================================
-- 14. CTAS (CREATE TABLE AS SELECT) PER BULAN
-- =====================================================================
-- Membuat 12 tabel terpisah berdasarkan bulan posting lowongan (Januari - Desember).
-- Fungsi: EXTRACT(MONTH FROM ...) mengambil angka bulan (1-12).

CREATE TABLE january_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 1;

CREATE TABLE february_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 2;

CREATE TABLE march_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 3;

CREATE TABLE april_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 4;

CREATE TABLE may_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 5;

CREATE TABLE june_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 6;

CREATE TABLE july_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 7;

CREATE TABLE august_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 8;

CREATE TABLE september_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 9;

CREATE TABLE october_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 10;

CREATE TABLE november_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 11;

CREATE TABLE december_job AS
SELECT * FROM job_postings_fact WHERE EXTRACT(MONTH FROM job_posted_date) = 12;

-- Menampilkan seluruh data dari tabel februari yang baru dibuat.
SELECT * FROM february_job;


-- =====================================================================
-- 15. KATEGORISASI LOKASI KERJA DENGAN CASE EXPRESSION
-- =====================================================================

-- Mengelompokkan lokasi menjadi 'Remote', 'Local', atau 'Onsite' per baris.
SELECT
    job_title_short,
    job_location,
    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category 
FROM
    job_postings_fact;

-- Menghitung jumlah lowongan berdasarkan kategori lokasi.
SELECT
    COUNT(job_id) AS Number_of_jobs,
    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category 
FROM
    job_postings_fact
GROUP BY
    location_category;

-- Sama seperti di atas, namun difilter khusus untuk 'Data Analyst' dan diurutkan terbanyak.
SELECT
    COUNT(job_id) AS Number_of_jobs,
    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category 
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    location_category
ORDER BY
    COUNT(job_id) DESC;


-- =====================================================================
-- 16. SUBQUERY & CTE (COMMON TABLE EXPRESSION)
-- =====================================================================

-- SUBQUERY: Query di dalam query (derived table) untuk mengambil data bulan Januari.
SELECT *
FROM (
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
) AS job_posted_date_january;

-- CTE (WITH): Membuat tabel sementara bernama CTE_januaryjobs agar query lebih rapi dan mudah dibaca.
WITH CTE_januaryjobs AS (
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
)
SELECT *
FROM CTE_januaryjobs;

-- Subquery di dalam klausa WHERE ... IN: Mencari nama perusahaan yang punya lowongan tanpa syarat gelar.
SELECT  
    name AS company_name
FROM
    company_dim
WHERE
    company_id IN (
        SELECT company_id
        FROM job_postings_fact
        WHERE job_no_degree_mention = TRUE
        ORDER BY company_id
    );

-- CTE + LEFT JOIN: Menghitung total lowongan tiap perusahaan lalu menggabungkannya dengan nama perusahaan.
WITH CTE_company_jobcount AS (      
    SELECT
        company_id,
        COUNT(company_id) AS total_jobs
    FROM
        job_postings_fact
    GROUP BY
        company_id
    ORDER BY
        COUNT(company_id) DESC
)
SELECT
    CD.name AS company_name,
    CJ.total_jobs
FROM
    company_dim AS CD
LEFT JOIN
    CTE_company_jobcount AS CJ ON CD.company_id = CJ.company_id
ORDER BY
    CJ.total_jobs DESC;

-- Practice Problem 1 (Versi JOIN langsung): Menampilkan 5 skill yang paling sering diminta.
-- - LIMIT 5: Membatasi hasil hanya 5 baris teratas.
SELECT
    SD.skills,
    COUNT(SD.skill_id) AS skill_count
FROM 
    skills_job_dim AS SJ
INNER JOIN 
    skills_dim AS SD ON SJ.skill_id = SD.skill_id
GROUP BY
    SD.skills
ORDER BY
    COUNT(SD.skill_id) DESC
LIMIT 5;

-- Practice Problem 1 (Versi Subquery): Cari top 5 skill_id dulu, baru di-JOIN untuk ambil namanya.
SELECT
    SD.skills AS skill_name,
    TS.skill_count
FROM (
    SELECT
        skill_id,
        COUNT(*) AS skill_count
    FROM skills_job_dim
    GROUP BY skill_id
    ORDER BY skill_count DESC
    LIMIT 5
) AS TS
INNER JOIN skills_dim AS SD
    ON TS.skill_id = SD.skill_id
ORDER BY TS.skill_count DESC;

-- Practice Problem 2: Mengkategorikan ukuran perusahaan berdasarkan jumlah lowongan (<10 Small, 10-50 Medium, >50 Large).
SELECT
    CD.name,
    TC.total_jobs,
    CASE
        WHEN TC.total_jobs < 10 THEN 'Small'
        WHEN TC.total_jobs BETWEEN 10 AND 50 THEN 'Medium'
        ELSE 'Large'
    END AS category_size
FROM (
    SELECT
        company_id,
        COUNT(*) AS total_jobs
    FROM
        job_postings_fact
    GROUP BY
        company_id
) AS TC
INNER JOIN 
    company_dim AS CD ON TC.company_id = CD.company_id
ORDER BY
    TC.total_jobs DESC;


-- =====================================================================
-- 17. CTE LANJUTAN: TOP 5 SKILL UNTUK REMOTE DATA ANALYST
-- =====================================================================
-- Langkah 1 (CTE): Hitung frekuensi skill khusus lowongan WFH & posisi 'Data Analyst'.
-- Langkah 2 (Query utama): JOIN ke skills_dim untuk menampilkan nama skill, urutkan, lalu ambil 5 teratas.
WITH remote_job_skill AS (
    SELECT
        SJ.skill_id,
        COUNT(*) AS skill_count
    FROM 
        skills_job_dim AS SJ
    INNER JOIN 
        job_postings_fact AS JP ON SJ.job_id = JP.job_id
    WHERE
        JP.job_work_from_home = TRUE
        AND JP.job_title_short = 'Data Analyst'
    GROUP BY
        SJ.skill_id
)
SELECT
    RJ.skill_id,
    SD.skills AS skill_name,
    RJ.skill_count
FROM 
    remote_job_skill AS RJ
INNER JOIN 
    skills_dim AS SD ON RJ.skill_id = SD.skill_id 
ORDER BY
    RJ.skill_count DESC
LIMIT 5;


-- =====================================================================
-- 18. MENGGABUNGKAN BARIS DATA (UNION & UNION ALL)
-- =====================================================================

-- UNION: Menggabungkan hasil query Q1 (Jan, Feb, Mar) dan otomatis MENGHAPUS baris duplikat.
-- Syarat: jumlah kolom dan tipe datanya harus sama di semua query.
SELECT job_title_short, company_id, job_location FROM january_job
UNION
SELECT job_title_short, company_id, job_location FROM february_job
UNION
SELECT job_title_short, company_id, job_location FROM march_job
ORDER BY job_title_short, company_id;

-- UNION ALL: Menggabungkan hasil query Q1 (Jan, Feb, Mar) TANPA menghapus duplikat (lebih cepat).
SELECT job_title_short, company_id, job_location FROM january_job
UNION ALL
SELECT job_title_short, company_id, job_location FROM february_job
UNION ALL
SELECT job_title_short, company_id, job_location FROM march_job
ORDER BY job_title_short, company_id;

-- Practice: Menggabungkan data Q1 (UNION ALL) dalam subquery, lalu memfilter
-- khusus posisi 'Data Analyst' dengan gaji tahunan > 70.000.
-- - DATE(): Mengambil bagian tanggal saja (membuang jam/menit/detik).
SELECT
    Q1.job_title_short,
    Q1.job_location,
    Q1.job_via,
    DATE(Q1.job_posted_date) AS job_posted_date,
    Q1.salary_year_avg
FROM (
    SELECT * FROM january_job
    UNION ALL
    SELECT * FROM february_job 
    UNION ALL
    SELECT * FROM march_job
) AS Q1
WHERE
    Q1.salary_year_avg > 70000
    AND Q1.job_title_short = 'Data Analyst'
ORDER BY
    Q1.salary_year_avg DESC;