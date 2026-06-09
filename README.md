# Gambling Hub - Backend API

Gambling Hub adalah sistem backend *high-concurrency* yang dirancang untuk mendukung ekosistem permainan lotre dan jackpot secara *real-time*. Proyek ini difokuskan pada integritas data transaksional yang ketat, keamanan otentikasi, dan otomatisasi siklus hidup permainan mulai dari pemasangan taruhan hingga pengarsipan hasil.

## 🎯 Visi Proyek
Tujuan utama pengembangan sistem ini adalah menciptakan *game engine* yang adil dan aman. Dalam dunia aplikasi taruhan/permainan, konsistensi saldo adalah prioritas tertinggi. Oleh karena itu, backend ini mengedepankan operasi **Atomicity** (semua transaksi berhasil atau gagal total) untuk mencegah *race condition* atau kehilangan data saldo pengguna.

## 🛠️ Arsitektur & Teknologi
Sistem dibangun di atas fondasi **Node.js** dan **Express.js** dengan driver **MySQL2** untuk interaksi basis data yang efisien. Pemilihan teknologi ini didasarkan pada kebutuhan akan *throughput* yang tinggi namun tetap ringan.

- **Autentikasi State-Less:** Menggunakan sistem JWT (*JSON Web Token*) ganda untuk memisahkan akses jangka pendek dan penyegaran token, memberikan lapisan keamanan ekstra melalui *HttpOnly Cookies*.
- **Database Transaction Core:** Seluruh operasi krusial (seperti transfer saldo atau taruhan lotre) dibungkus dalam *Database Transaction*. Hal ini menjamin bahwa tidak ada saldo yang terpotong tanpa ada catatan taruhan yang masuk.

## ⚙️ Modul & Logika Sistem

### 1. Manajemen Finansial (Balance Control)
Backend ini mengimplementasikan logika kontrol saldo yang presisi. Setiap pengisian saldo oleh Admin dilakukan melalui transaksi terkunci (*Locked Transaction*). Sistem memastikan saldo Admin mencukupi sebelum transfer diproses, mencegah pembuatan saldo "kosong" atau manipulasi data di luar alur sistem.

### 2. Game Engine: Tebak Angka (Lotre)
Sistem lotre dirancang dengan siklus hidup dua tahap:
- **Fase Aktif:** Data taruhan disimpan dalam tabel `tebakangka` sebagai entitas taruhan yang sedang berlangsung.
- **Fase Arsip:** Setelah Admin mengeksekusi fungsi pengundian, sistem secara otomatis memproses pemenang, mendistribusikan hadiah, dan memindahkan entitas dari tabel aktif ke `history_tebakangka`. Proses ini menghilangkan beban *query* pada tabel aktif, sehingga aplikasi tetap berjalan cepat meski volume data taruhan besar.

### 3. Modul Jackpot & Recycle Bin
Berbeda dengan sistem lotre, modul jackpot mengadopsi mekanisme *Soft Delete* (Recycle Bin). 
- Catatan kemenangan jackpot tidak langsung dihapus dari *database* fisik.
- Data yang dihapus hanya ditandai dengan flag `deleted_at`.
- Hal ini memberikan fleksibilitas bagi administrator untuk melakukan audit atau pemulihan (*restore*) data jika terjadi penghapusan tidak disengaja oleh operator sistem.

## 🛡️ Integritas Relasional
Basis data dirancang dengan hubungan relasional yang ketat (*Foreign Key Constraints*):
- **ON DELETE CASCADE:** Digunakan untuk tabel taruhan. Jika user dihapus, seluruh data taruhan milik user tersebut otomatis dibersihkan untuk menjaga kebersihan data.
- **ON DELETE SET NULL:** Digunakan untuk riwayat jackpot. Jika user dihapus, rekam jejak kemenangan jackpot tetap tersimpan sebagai catatan historis (dengan status *anonymous*), menjaga integritas laporan statistik jackpot secara global.

## 📈 Skalabilitas
Struktur API dikelompokkan berdasarkan fungsi bisnis (`auth`, `admin`, `games`, `users`), yang memudahkan pengembangan fitur di masa depan. Dengan memisahkan logika bisnis (Controller) dari lapisan data, proyek ini siap untuk dikembangkan menjadi arsitektur yang lebih kompleks, seperti pemisahan *Service Layer* atau implementasi *Caching* (Redis) untuk antrian taruhan massal.

---
*Proyek ini merupakan representasi dari backend permainan yang mengutamakan keamanan transaksi dan akurasi data.*
