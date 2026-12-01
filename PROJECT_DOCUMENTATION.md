# Project Overview & System Documentation: Aplikasi Uquudul Jumaan (TQN Suryalaya)

Dokumen ini disusun sebagai acuan bersama antara tim pengembang dan seluruh pemangku kepentingan (*stakeholder* manajemen pondok, tim konten/admin, serta pengambil keputusan) untuk memahami nilai guna, alur kerja, arsitektur sistem, serta rencana pengembangan aplikasi **Uquudul Jumaan**.

---

## 1. Informasi Dasar Aplikasi

* **Nama Aplikasi:** Uquudul Jumaan (TQN Suryalaya) — versi `1.0.0+1`
* **Tujuan Utama:** Menyediakan panduan ibadah (*amaliah*) harian dan bulanan, tuntunan audio, kalender Hijriah & jadwal Manaqiban (Sebelasan), serta pusat informasi resmi Pondok Pesantren Suryalaya dalam satu aplikasi digital yang tetap dapat digunakan secara *offline*, dilengkapi panel admin untuk pengelolaan informasi secara terpusat.
* **Target Pengguna:**
  * **Jamaah / Ikhwan (Pengguna Umum & Tamu):** Pengguna yang mengakses panduan amaliah, audio tuntunan, kalender Sebelasan, dan info siaran langsung (baik sebagai tamu tanpa login maupun dengan akun terdaftar).
  * **Admin Pondok Pesantren:** Pengelola resmi yang mengatur jadwal *live streaming*, publikasi artikel/tausiyah, pemantauan aturan kalender Sebelasan, dan pengumuman jamaah melalui Dashboard Admin.

---

## 2. Executive Summary

**Uquudul Jumaan** adalah aplikasi digital resmi berbasis mobile (Android) dan web yang dirancang sebagai pendamping ibadah (*amaliah*) serta pusat informasi bagi jamaah/ikhwan **Tarekat Qodiriyyah Naqsyabandiyyah (TQN) Pondok Pesantren Suryalaya**.

Aplikasi ini menjawab dua kebutuhan utama:

1. **Bagi Jamaah / Ikhwan:** Memudahkan akses panduan ibadah harian dan bulanan (Dzikir, Tawasul, Khataman, Tanbih, Manaqib, Silsilah) beserta tuntunan audio dan kalender Manaqiban (Sebelasan) yang akurat di mana saja—bahkan saat perangkat tidak memiliki koneksi internet.
2. **Bagi Pengurus / Admin Pondok:** Menyediakan pusat kendali (*Dashboard Admin*) untuk mempublikasikan jadwal siaran langsung (*live streaming*) YouTube dan artikel/tausiyah pesantren secara terpusat agar cepat diterima oleh jamaah.

Dari sisi kesiapan saat ini, fondasi aplikasi inti (seluruh teks amaliah, pemutar audio, kalender Hijriah, autentikasi dasar, dashboard admin, serta paket instalasi Android/APK versi `1.0.0`) telah selesai dibangun dan siap masuk ke tahap pengujian lapangan serta penyempurnaan integrasi *cloud*.

---

## 3. Core Features & Business Value

Berikut adalah fitur-fitur utama aplikasi beserta manfaat langsungnya bagi pengguna dan organisasi:

* **Panduan Amaliah Digital & Materi Edukasi TQN**
  * **Cakupan:** Dzikir & Wiridan, Tawasul, Khataman, Tanbih, Manaqib, Silsilah Mursyid, serta modul *Mengenal TQN* (sejarah pesantren, riwayat Pangersa Abah Sepuh & Abah Anom, dan daftar Wakil Talqin).
  * **Manfaat:** Menjaga keseragaman bacaan dan memudahkan jamaah baru maupun jamaah senior mengakses tuntunan resmi tanpa harus selalu membawa kitab fisik.
* **Desain Ramah Lansia & Personalisasi Tampilan**
  * **Cakupan:** Pengaturan ukuran huruf (*zoom* teks dari skala `0.85x` hingga `1.5x`), opsi menampilkan/menyembunyikan teks Arab, Latin, dan Terjemahan secara mandiri, serta dukungan Tema Terang, Gelap, atau mengikuti sistem ponsel (*Light/Dark Mode*).
  * **Manfaat:** Meningkatkan kenyamanan baca untuk seluruh rentang usia, terutama jamaah lanjut usia.
* **Pemutar Audio Tuntunan Terpusat (*Background Audio*)**
  * **Cakupan:** Pemutaran audio *Dzikir Wiridan*, *Dzikir Khataman*, dan *Shalawat Bani Hasyim* yang dilengkapi bilah kontrol mini (*Mini Audio Bar*) sehingga audio tetap berjalan meski pengguna berpindah halaman.
  * **Manfaat:** Membantu jamaah mengikuti irama dan pelafalan dzikir secara tepat.
* **Kalender Hijriah & Pengingat Jadwal Sebelasan (Manaqib)**
  * **Cakupan:** Perhitungan otomatis tanggal 11 Hijriah setiap bulan, disertai aturan baku pesantren (otomatis bergeser ke hari Sabtu tanggal 12 Hijriah apabila tanggal 11 jatuh pada hari Jumat), hitungan mundur hari pelaksanaan, koreksi tanggal manual (*offset*), dan pengingat H-1/hari-H.
  * **Manfaat:** Memastikan jamaah tidak tertinggal jadwal Manaqiban bulanan sesuai ketetapan pondok.
* **Portal Siaran Langsung (*Live Streaming*) & Berita Pondok**
  * **Cakupan:** Banner khusus di beranda yang menampilkan status siaran (`SEDANG LIVE` atau `SIARAN MENDATANG`) dan mengarahkan pengguna langsung ke kanal YouTube resmi pesantren.
  * **Manfaat:** Meningkatkan partisipasi jamaah jarak jauh dalam kegiatan pengajian dan Manaqiban di Masjid Nurul Asrar.
* **Sistem Akun Multi-Peran & Dashboard Admin**
  * **Cakupan:** Pemisahan hak akses antara **Jamaah**, **Tamu (tanpa login)**, dan **Admin Pondok**. Pengaturan tema serta koreksi kalender tersimpan per akun yang login. Admin memiliki dashboard khusus untuk mengelola jadwal *live streaming* dan artikel pesantren.
  * **Manfaat:** Pengurus pondok dapat memperbarui informasi acara tanpa harus merilis ulang aplikasi, sementara jamaah mendapatkan pengalaman yang personal.

---

## 4. User Journey (Alur Pengguna)

### A. Alur Pengguna Umum (Jamaah & Tamu)

1. **Membuka Aplikasi (*Splash Screen*):** Aplikasi memuat seluruh data teks amaliah lokal dan memeriksa apakah ada sesi akun yang masih tersimpan.
2. **Akses Beranda (*Home*):**
   * Pengguna dapat langsung memakai aplikasi sebagai **Tamu** tanpa harus login terlebih dahulu, atau menekan tombol **Masuk** untuk login/mendaftar akun baru.
   * Di Beranda, pengguna langsung melihat sapaan personal, tanggal Hijriah hari ini, banner jadwal *Live Streaming*, hitungan mundur menuju Manaqiban berikutnya, 6 menu amaliah utama, dan kartu geser *Mengenal TQN*.
3. **Menjalankan Amaliah & Audio:** Pengguna memilih salah satu menu (misalnya *Dzikir & Wiridan*), menyesuaikan ukuran huruf atau tampilan Arab/Latin, lalu memutar audio tuntunan sambil membaca.
4. **Memantau Kalender & Setelan:** Melalui menu navigasi bawah, pengguna membuka tab **Kalender** untuk melihat tanggal Manaqiban/penyesuaian hari Hijriah, serta tab **Setelan** untuk mengatur tema tampilan dan preferensi notifikasi pengingat.

### B. Alur Pengguna Admin Pondok

1. **Login sebagai Admin:** Pada halaman login, pengurus masuk menggunakan kredensial akun dengan peran `admin`. Sistem secara otomatis mendeteksi peran tersebut dan mengarahkan langsung ke **Dashboard Admin**.
2. **Mengelola Jadwal Siaran & Artikel:**
   * Admin memilih tab **Live Streaming** atau **Artikel** untuk menambah data baru, mengedit judul/waktu/tautan YouTube/status (`upcoming`, `live`, `ended`), atau menghapus data lama.
   * Admin juga dapat memantau aturan baku kalender Sebelasan dan daftar file audio di tab **Kalender** dan **Konten & Audio**.
3. **Publikasi ke Jamaah:** Perubahan data *live streaming* yang berhasil tersimpan di server pusat akan tampil pada banner Beranda di aplikasi jamaah. Admin juga dapat beralih melihat tampilan aplikasi jamaah atau keluar (*logout*) kapan saja.

---

## 5. System Architecture & Tech Stack

Sistem dibangun dengan pendekatan **Hybrid (Cloud + Offline-First)** agar cepat, hemat biaya operasional, dan tetap dapat diandalkan di area dengan sinyal internet lemah.

| Komponen | Teknologi yang Digunakan | Alasan Pemilihan & Penjelasan Sederhana |
| :--- | :--- | :--- |
| **Aplikasi Klien (*Frontend*)** | **Flutter (Dart)** dengan desain Material 3 | Satu basis kode dapat dijalankan di Android dan Web secara konsisten, tampilan halus, dan responsif di berbagai ukuran layar ponsel. |
| **Backend & Database** | **Supabase** (berbasis **PostgreSQL**) | Layanan *cloud* terkelola yang menyediakan database relasional, autentikasi pengguna, dan API otomatis tanpa perlu membangun dan merawat server fisik sendiri. |
| **Penyimpanan Lokal (*Offline Cache*)** | **SharedPreferences** & Aset Bundel Lokal (JSON + MP3) | Menyimpan teks kitab, audio dzikir, sesi login, serta preferensi tema/kalender langsung di memori HP sehingga amaliah tetap berjalan tanpa kuota internet. |
| **Layanan & Pustaka Pendukung** | `audioplayers`, `hijri`, `google_fonts`, `url_launcher` | Pustaka teruji untuk pemutaran audio latar belakang, konversi kalender Hijriah, tipografi yang nyaman dibaca, dan integrasi buka tautan ke YouTube. |
| **Target Distribusi** | **Android APK** (`app-release.apk`) & Flutter Web | Memudahkan distribusi langsung ke perangkat jamaah maupun akses dashboard melalui browser laptop/desktop. |

---

## 6. Security & Data Management

Untuk menjaga keamanan akses serta keutuhan data pesantren dan jamaah, sistem menerapkan mekanisme berikut:

* **Kontrol Akses Berbasis Peran (*Role-Based Access Control*):**
  * Database membedakan peran pengguna (`admin`, `editor`, `jamaah`) pada tabel `profiles`.
  * Setiap akun baru yang mendaftar secara otomatis dibuatkan profil melalui pemicu (*trigger*) database dengan peran bawaan `jamaah`.
* **Keamanan Tingkat Baris (*Row Level Security / RLS*) di Database:**
  * Kebijakan keamanan diterapkan langsung di tingkat database PostgreSQL (Supabase): publik/tamu hanya diizinkan **membaca** jadwal *live streaming*, artikel yang sudah tayang, dan jadwal manaqiban.
  * Operasi **menambah, mengubah, dan menghapus** konten di server hanya diizinkan jika pengguna terverifikasi sebagai `admin`.
  * Data profil pribadi hanya bisa dibaca dan diubah oleh pemilik akun itu sendiri (atau admin untuk keperluan pemantauan).
* **Isolasi Preferensi Per Akun & Pemulihan Sesi:**
  * Pengaturan koreksi kalender Hijriah dan tema tampilan disimpan dengan kunci unik berdasarkan akun yang sedang aktif, sehingga perubahan pada satu akun tidak menimpa pengaturan akun lainnya maupun mode tamu.
  * Sesi login dipulihkan otomatis saat aplikasi dibuka kembali atau halaman web dimuat ulang agar pengguna tidak perlu login berulang kali.

---

## 7. Future Roadmap & Recommendations

Berdasarkan kondisi sistem saat ini, berikut rekomendasi prioritas jangka pendek dan pengembangan jangka panjang sebelum rilis massal ke seluruh jamaah:

### Prioritas Jangka Pendek (Penyempurnaan Pra-Rilis Produksi)

1. **Sinkronisasi *Cloud* Penuh Tanpa *Fallback* Tersembunyi:** Memastikan setiap operasi pendaftaran akun baru dan perubahan jadwal oleh admin memprioritaskan validasi langsung ke server Supabase (menampilkan pesan error yang jelas jika gagal koneksi, alih-alih menyimpan diam-diam hanya di memori lokal), sehingga data antara admin HP dan laptop selalu identik secara *real-time*.
2. **Penyelesaian Konfigurasi Login Google (OAuth):** Melengkapi pendaftaran *Client ID*, *Client Secret*, serta *Authorized Redirect URI* (baik untuk skema aplikasi Android maupun domain web) di Google Cloud Console dan dashboard Supabase agar login Google berjalan tuntas.
3. **Audit & Keamanan Kredensial:** Memindahkan kunci konfigurasi dari kode sumber ke variabel lingkungan (`.env` / `--dart-define`) dan menonaktifkan pintasan akun demo/admin otomatis pada build produksi demi keamanan.

### Rencana Pengembangan Fitur Masa Depan

1. **Notifikasi *Push* Nyata (Firebase Cloud Messaging / FCM):** Menghubungkan tombol *Broadcast Notifikasi* di Dashboard Admin dengan layanan *push notification* asli (saat ini masih berupa simulasi) agar pengumuman jadwal Manaqiban dan siaran langsung benar-benar muncul di layar HP jamaah.
2. **Manajemen Audio & Gambar Dinamis (Supabase Storage):** Mengaktifkan fitur unggah audio dan gambar artikel langsung dari Dashboard Admin ke penyimpanan *cloud*, sehingga konten multimedia baru dapat ditambahkan tanpa pembaruan aplikasi.
3. **Sinkronisasi Preferensi ke *Cloud*:** Menyimpan pengaturan tema dan *offset* kalender jamaah langsung ke database Supabase agar tetap terbawa saat pengguna berganti ponsel.
4. **Dukungan iOS & Publikasi Resmi Toko Aplikasi:** Menyiapkan build untuk pengguna iPhone (iOS) serta mendistribusikan aplikasi melalui Google Play Store dan Apple App Store untuk mempermudah pembaruan otomatis.

