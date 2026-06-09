-- =====================================================================
-- DATABASE SETUP SCRIPT FOR GAMBLING HUB BACKEND
-- =====================================================================
-- Deskripsi: Script ini digunakan untuk inisialisasi database dan 
--            pembuatan tabel secara manual karena proyek tidak menggunakan
--            ORM / migration tool otomatis.
-- Driver: mysql2 (Native)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS gamblinghub;
USE gamblinghub;

-- 1. TABEL: user
-- Digunakan untuk otentikasi (auth.js), profil, peran hak akses, dan pelacakan dana (users.js, games.js)
CREATE TABLE IF NOT EXISTS user (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL, -- Diisi dengan hash bcrypt dari backend
    saldo INT DEFAULT 0,
    role INT DEFAULT 0              -- 0: User Biasa, 1: Administrator
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 2. TABEL: history_jackpot
-- Digunakan oleh games.js untuk klaim menang, dan admin.js untuk manajemen riwayat serta sistem Recycle Bin (Soft Delete)
CREATE TABLE IF NOT EXISTS history_jackpot (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,               -- Berubah menjadi NULL jika user dihapus (ON DELETE SET NULL) atau jackpot belum diklaim
    menang INT DEFAULT 0,
    result VARCHAR(255) NULL,
    deleted_at DATETIME NULL,       -- Kolom flag untuk Soft Delete / Recycle Bin admin
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 3. TABEL: tebakangka
-- Digunakan oleh games.js untuk menyimpan data taruhan lotre/togel aktif yang sedang berjalan dari user
CREATE TABLE IF NOT EXISTS tebakangka (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,           -- Terikat penuh pada user yang bertaruh
    tebakan INT NOT NULL,
    taruhan INT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 4. TABEL: history_tebakangka
-- Digunakan oleh admin.js untuk mengarsipkan data taruhan secara permanen setelah "Angka Asli" dikeluarkan oleh Admin
CREATE TABLE IF NOT EXISTS history_tebakangka (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    tebakan INT NOT NULL,
    taruhan INT NOT NULL,
    angka_asli INT NOT NULL,        -- Hasil acak resmi dari admin (snake_case sesuai admin.js baris 228)
    FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =====================================================================
-- CONTOH KUERI UTALITAS / DEVELOPMENT (Opsional)
-- =====================================================================
-- Setelah Anda melakukan 'Register' akun pertama Anda melalui Postman/Frontend,
-- jalankan kueri di bawah ini di SQL Editor untuk menaikkan level akun Anda menjadi Admin:
--
-- UPDATE user SET role = 1, saldo = 10000000 WHERE email = 'email_admin_anda@gmail.com';
-- =====================================================================
