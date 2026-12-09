<<<<<<< Updated upstream
=======
<p align="center">
  <img src="assets/images/readme/coverReadMe.web" alt="ReBatik Mobile" width="100%">
</p>

>>>>>>> Stashed changes
<div align="center">
# ReBatik Mobile

Klien mobile Flutter untuk ReBatik: platform upcycling yang mengubah pakaian dan kain tak terpakai
menjadi karya baru bernuansa batik Nusantara.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Django REST Framework](https://img.shields.io/badge/Django_REST-092E20?logo=django&logoColor=white)
![Material 3](https://img.shields.io/badge/Material_3-teal)

[Tentang](#tentang) · [Modul](#modul) · [Alur Pengguna](#alur-pengguna) · [Arsitektur](#arsitektur) · [API](#referensi-api) · [Menjalankan](#menjalankan) · [Tim](#tim) · [Troubleshooting](#troubleshooting--masalah-umum)

</div>

---

## Tentang

Lemari penuh pakaian yang tidak lagi dipakai, kain sisa jahitan, atau batik lama yang
tersimpan bertahun-tahun: semuanya bisa punya hidup kedua. Setiap tahun, banyak pakaian dan
kain berakhir di tempat pembuangan padahal masih bisa diolah. ReBatik mempertemukan tiga pihak
dalam satu aplikasi: **orang yang punya kain bekas**, **pengrajin yang bisa mengolahnya**, dan
**pembeli yang mencari produk berkelanjutan dengan sentuhan batik**. Di sini kamu bisa menemukan
tempat menyalurkan kain bekas, mengajukan pengolahannya menjadi produk baru, memesan desain batik
sesuai gayamu, dan mengumpulkan poin dari setiap kontribusi.
 
Ini adalah aplikasi mobile ReBatik yang dibangun dengan Flutter untuk mata kuliah Pemrograman
Berbasis Platform (PBP) Gasal 2026/2027, **Kelompok 1 PBP-D**. Aplikasi ini adalah pendamping dari
[ReBatik web](https://alisa-selvia-rebatik.pws.cs.ui.ac.id/): data, akun, dan aturan bisnisnya
sama karena terhubung ke backend yang sama melalui Django REST Framework.

| | |
|---|---|
| **Mata kuliah** | Pemrograman Berbasis Platform (CSGE602022), Gasal 2026/2027 |
| **Kelompok** | Kelompok 1, kelas PBP-D |
| **Platform** | Flutter (Dart 3), Material 3 |
| **Backend** | Django 5.2 dan Django REST Framework, di-deploy di PWS Fasilkom UI |
| **Tema** | Upcycling limbah tekstil dan pelestarian budaya batik |

## Kenapa kain bekas jarang dimanfaatkan

Niat untuk mengurangi limbah sudah ada, tetapi lima hal ini sering menghentikannya. Tiap hal
punya modul yang menjawabnya.

| Yang terpikir | Yang ReBatik lakukan |
|---------------|----------------------|
| "Limbah tekstil itu sebenarnya sebanyak apa, dan kontribusiku berarti nggak?" | Landing Page menjelaskan permasalahan limbah tekstil. Impact Tracker menampilkan statistik donasi dan upcycling. |
| "Batik yang aku pakai ini maknanya apa, dan bagaimana kalau aku mau desain sendiri?" | Batik Story menjelaskan sejarah, asal, dan filosofi motif. Batik Custom memberi rekomendasi desain dari gender, style, dan color palette. |
| "Mau beli produk ramah lingkungan, tapi di mana? Dan kain bekasku mau dibawa ke mana?" | Marketplace menjual produk hasil upcycling, dan Drop-Off Point menunjukkan lokasi pengumpulan kain terdekat. |
| "Bajuku masih bagus, sayang kalau dibuang." | Donasi Kain/Pakaian mengumpulkan foto, kategori, kondisi, dan deskripsi barang. Profil mencatat riwayat dan kontribusimu. |
| "Aku punya kain favorit, bisa dijadikan tas atau pouch?" | Upcycling Request menerima pengajuan, memantau statusnya, dan memberi poin lewat Points/Reward yang bisa ditukar voucher diskon. |

**Untuk siapa:** mahasiswa dan pekerja yang punya pakaian tidak terpakai, pencinta batik yang
ingin desain sendiri, pembeli produk ramah lingkungan, dan siapa pun yang ingin mengurangi
limbah tekstil.

## Tim

**Kelompok 1 · PBP-D**

| Nama | NPM | Tanggung jawab |
|------|-----|----------------|
| Ausy Dhafa Adhitama | 2406417954 | Modul 1: Landing Page & Profil |
| Alisa Selvia Saharani | 2506618433 | Modul 2: Batik Custom & Batik Story, autentikasi, navbar, notifikasi, pengaturan |
| Ahyan Timuardi | 2506547203 | Modul 3: Marketplace & Drop-Off Point |
| Rani Faizah A | 2506624013 | Modul 4: Donasi Kain/Pakaian & Impact Tracker |
<<<<<<< Updated upstream
| M. Rezky Syahputra | 2506614006 | Modul 5: Upcycling Request & Points/Reward |
=======
| M. Rezky Syahputra | 2506614006 | Modul 5: Upcycling Request dan Points & Rewards |
>>>>>>> Stashed changes

## Modul

Alur ReBatik: **Donasi** kain atau pakaian, **Ajukan** upcycling, **Rancang** batik custom,
**Belanja** produk di marketplace, lalu **Kumpulkan** poin untuk ditukar voucher. Poin yang
didapat dari donasi dan upcycling kembali dipakai untuk belanja produk hasil upcycling.

| Modul | Nama Modul | Fungsinya | Penanggung Jawab |
|:-----:|-----------|-----------|------------------|
| 1 | Landing Page & Profil | Memperkenalkan ReBatik dan permasalahan limbah tekstil. Profil menampilkan data pengguna, riwayat donasi, pesanan, dan kontribusi pribadi. | Ausy Dhafa Adhitama |
| 2 | Batik Custom & Batik Story | Batik Story: sejarah, asal-usul, filosofi, dan makna motif. Batik Custom: desain berdasarkan gender, style, dan color palette, rekomendasi sesuai tone warna, diterapkan ke model pakaian, lalu dipesan | Alisa Selvia Saharani |
| 3 | Marketplace & Drop-Off Point | Menjelajahi dan membeli produk hasil upcycling, serta menemukan 52 lokasi pengumpulan kain/pakaian bekas | Ahyan Timuardi |
| 4 | Donasi Kain/Pakaian & Impact Tracker | Menerima pengajuan donasi beserta foto, kategori, kondisi, dan deskripsi barang. Impact Tracker menampilkan statistik donasi dan upcycling komunitas. | Rani Faizah A |
| 5 | Upcycling Request & Points/Reward | Mengajukan pengolahan kain menjadi produk baru, memantau status, mengumpulkan poin, dan menukarnya dengan voucher diskon Marketplace | M. Rezky Syahputra |

**Di luar modul (dikerjakan Alisa Selvia Saharani):** autentikasi Sign In & Sign Up,
navbar/drawer, notifikasi aktivitas pengguna, dan halaman pengaturan akun.

> **Satu akun, satu kali isi.** Aplikasi memakai akun, peran, dan notifikasi yang sama dengan
> web. Di mobile, data akun hanya dibaca dari API, sehingga tidak perlu diisi dua kali.


## Alur pengguna

Tiga contoh perjalanan di dalam aplikasi (ilustrasi).

**Donatur: dari lemari ke tangan pengrajin**

1. Membuka *Drop-Off Point* dan mencari titik pengumpulan terdekat berdasarkan kota.
2. Mengisi form *Donasi* dengan foto, jenis, kondisi, dan jumlah barang.
3. Memantau status donasi dari *Profil*, lalu menerima poin setelah donasi selesai.
4. Menukar poin di *Points & Reward* menjadi voucher diskon.

**Pecinta batik: dari inspirasi ke pesanan**

1. Membaca *Batik Story* untuk mengenal makna motif yang disukai.
2. Menyusun desain di *Batik Custom*: memilih gender, style, dan color palette.
3. Menerima rekomendasi motif, menyimpan desain, lalu memesannya.

**Pemilik kain favorit: dari kain jadi produk**

1. Mengajukan *Upcycling Request* dengan memilih jenis kain dan produk yang diinginkan.
2. Mengikuti status pengajuan, mulai dari peninjauan, persetujuan harga, produksi, sampai selesai.
3. Mengonfirmasi penerimaan produk dan mengumpulkan poin.

## Peran pengguna

ReBatik mengenal empat peran: Guest, Eco-Member, Artisan, dan Admin. Aplikasi mobile berfokus pada
**Guest** dan **Eco-Member**. Pengelolaan Artisan dan Admin tetap dilakukan di web karena
menyangkut operasional platform.

| Aksi | Guest | Eco-Member |
|------|:-----:|:----------:|
| Membaca Landing Page dan melihat daftar Batik Story | ✓ | ✓ |
| Membuka isi Batik Story dan menyukai motif | | ✓ |
| Melihat Impact Tracker (ringkasan umum) | ✓ | ✓ |
| Melihat Drop-Off Point dan menjelajahi Marketplace | ✓ | ✓ |
| Merancang, menyimpan, dan memesan Batik Custom | | ✓ |
| Membeli produk, memakai keranjang, dan melacak pesanan | | ✓ |
| Mendonasikan kain atau pakaian | | ✓ |
| Mengajukan dan memantau upcycling | | ✓ |
| Mengumpulkan dan menukar poin | | ✓ |
| Mengelola profil, notifikasi, dan pengaturan | | ✓ |

Pengguna hanya dapat melihat dan mengubah data miliknya sendiri.

## Arsitektur

Setiap modul Flutter menggunakan Django REST Framework (DRF) sebagai target integrasi untuk
membaca atau mengubah data server. Backend menjalankan aturan bisnis yang sama untuk web dan
mobile. Diagram berikut menggambarkan arsitektur yang dituju.

```mermaid
flowchart LR
    A[Aplikasi Flutter] -- JSON lewat HTTPS --> B[Django REST API di PWS]
    B --> C[(Database)]
    B --> D[Cloudinary: foto unggahan]
    B --> E[API Wilayah Indonesia: emsifa]
```

Autentikasi memakai **session Django dengan perlindungan CSRF**, sama seperti web:

```mermaid
sequenceDiagram
    participant App as Aplikasi Flutter
    participant API as Django REST API
    App->>API: GET /api/v1/auth/csrf/
    API-->>App: cookie csrftoken
    App->>API: POST /api/v1/auth/login/
    API-->>App: cookie sessionid, data user, dan peran
    App->>API: POST atau PATCH dengan header X-CSRFToken
    API-->>App: respons JSON
```

Data wilayah untuk form alamat diambil dari API Wilayah Indonesia (emsifa) melalui backend, yang
menyimpan cache agar aplikasi tidak bergantung langsung pada layanan eksternal.

## Referensi API

Alamat dasar PWS adalah `https://alisa-selvia-rebatik.pws.cs.ui.ac.id`. Rute yang sudah terdaftar dapat dilihat di [konfigurasi URL backend](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/ee3fb86cd41a3159f45d68a66600938919ef62b0/config/urls.py).

Label  menandai rancangan metode dan rute untuk aplikasi mobile. Ganti parameter seperti `<int:pk>` dengan ID angka dan `<uuid:pk>` dengan UUID.

### Modul 1 — Landing Page & Profil (Ausy Dhafa Adhitama)

**Landing Page**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/landing/`  | Mengambil konten pengenalan ReBatik dan informasi limbah tekstil untuk beranda. |

**Profil pengguna**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET, POST, PATCH | `/api/v1/profile/` | Melihat profil sendiri (`GET`), membuat profil (`POST`), atau memperbarui sebagian datanya (`PATCH`). |
| GET | `/api/v1/profile/overview/`  | Melihat ringkasan donasi dan upcycling pribadi, berat kain terverifikasi, saldo poin, transaksi poin terbaru, dan pesanan batik custom terbaru. |

Dari profil, riwayat lengkap pesanan batik custom memakai `GET /api/v1/batik-custom/orders/`, aktivitas upcycling memakai `GET /api/v1/upcycling/requests/`, dan transaksi poin memakai `GET /api/v1/rewards/history/`. Pengaturan notifikasi memakai `GET` dan `PATCH` pada `/api/v1/profile/settings/`. [Alur halaman profil](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/ee3fb86cd41a3159f45d68a66600938919ef62b0/profiles/views.py)

### Modul 2 — Batik Custom & Batik Story (Alisa Selvia Saharani)

**Batik Story**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET, POST | `/api/v1/batik-story/motifs/` | Mencari cerita dengan `q`, menyaring daerah dengan `asal`, dan mengurutkan nama dengan `sort`. Staf dapat menambah motif. |
| GET, PUT, PATCH, DELETE | `/api/v1/batik-story/motifs/<uuid:motif_id>/` | Membaca detail cerita. Staf dapat mengubah atau menghapus motif. |
| POST | `/api/v1/batik-story/motifs/<uuid:motif_id>/favorite/` | Menambahkan motif ke favorit pengguna atau mengeluarkannya dari favorit. |
| GET | `/api/v1/batik-story/origins/` | Mengambil pilihan daerah asal untuk filter motif. |

**Batik Custom**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/batik-custom/styles/` | Melihat pilihan gaya, dengan filter gender opsional. |
| GET | `/api/v1/batik-custom/palettes/` | Melihat pilihan palet warna. |
| GET | `/api/v1/batik-custom/motifs/` | Mengambil rekomendasi dari hasil kuis. Gunakan `style` dan `palette` untuk ID pilihan serta `preference` untuk preferensi busana. |
| GET | `/api/v1/batik-custom/motifs/<int:motif_id>/` | Melihat detail satu motif rekomendasi. |
| GET | `/api/v1/batik-custom/product-options/` | Melihat pilihan produk untuk desain custom. |
| GET, POST | `/api/v1/batik-custom/designs/` | Mencari desain sendiri dengan `q`, menyaringnya dengan `layout`, atau menyimpan desain baru. |
| GET, PUT, PATCH, DELETE | `/api/v1/batik-custom/designs/<int:design_id>/` | Membaca, mengubah, atau menghapus satu desain sendiri. |
| GET, POST | `/api/v1/batik-custom/orders/` | Melihat riwayat pesanan sendiri atau membuat pesanan batik custom. Pesanan membawa `delivery_method` (`KURIR` atau `DROP_OFF`) dan `dropoff_point` (id titik dari `/api/v1/marketplace/dropoff-points/`). |
| GET | `/api/v1/batik-custom/orders/<int:order_id>/` | Melihat rincian satu pesanan custom milik pengguna. |

### Modul 3 — Marketplace & Drop-Off Point (Ahyan Timuardi)

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET, POST | `/api/v1/marketplace/products/` | Menelusuri katalog dengan filter `q`, `category`, dan `sort`. Pengrajin atau staf dapat menambah produk. |
| GET, PUT, PATCH, DELETE | `/api/v1/marketplace/products/<int:pk>/` | Melihat detail produk. Pengrajin atau staf dapat mengubah atau menyembunyikannya. |
| POST | `/api/v1/marketplace/products/<int:pk>/restore/` | Menampilkan kembali produk yang disembunyikan (pengrajin atau staf). |
| GET | `/api/v1/marketplace/categories/` | Mengambil pilihan kategori untuk filter produk. |
| GET, POST | `/api/v1/marketplace/orders/` | Melihat riwayat pesanan dengan filter `status` atau membeli satu produk dengan pilihan kurir atau titik pengambilan serta kode voucher opsional. |
| GET | `/api/v1/marketplace/orders/<uuid:pk>/` | Melihat rincian pembayaran, metode pengiriman, riwayat status, dan apakah pesanan masih bisa dibatalkan. |
| POST | `/api/v1/marketplace/orders/<uuid:pk>/cancel/` | Membatalkan pesanan sendiri yang masih berstatus `PENDING` dan mengembalikan stok serta voucher yang digunakan. |
| GET | `/api/v1/marketplace/vouchers/` | Melihat voucher milik pengguna yang dapat dipakai saat checkout. |
| GET | `/api/v1/marketplace/dropoff-points/` | Mencari titik pengumpulan dengan filter kota (`city`) atau kata kunci (`q`). |
| GET | `/api/v1/marketplace/dropoff-points/cities/` | Melihat pilihan kota yang memiliki titik pengumpulan. |
| GET | `/api/v1/marketplace/dropoff-points/<int:pk>/` | Melihat detail titik pengumpulan berdasarkan ID angka. |

**API publik eksternal — Wilayah Indonesia (Emsifa)**

Emsifa menyediakan data wilayah administratif untuk pilihan alamat. Berikut endpoint publik pada versi v2, dengan alamat dasar `https://www.emsifa.com/api-wilayah-indonesia/v2`. [Dokumentasi Emsifa](https://www.emsifa.com/api-wilayah-indonesia/)

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/provinces.json` | Mengambil daftar provinsi. |
| GET | `/regencies/{province_id}.json` | Mengambil kabupaten dan kota di provinsi yang dipilih. |
| GET | `/districts/{regency_id}.json` | Mengambil kecamatan di kabupaten atau kota yang dipilih. |
| GET | `/villages/{district_id}.json` | Mengambil desa dan kelurahan di kecamatan yang dipilih. |

Layanan wilayah Django di `/marketplace/api/regions/` saat ini memanggil dua endpoint Emsifa pada jalur `/api/`, yaitu `provinces.json` dan `regencies/{province_id}.json`. Daftar 52 titik pengumpulan berasal dari data lokasi ReBatik sendiri. [Implementasi layanan wilayah](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/ee3fb86cd41a3159f45d68a66600938919ef62b0/marketplace/views.py) · [Data Drop-Off Point ReBatik](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/ee3fb86cd41a3159f45d68a66600938919ef62b0/marketplace/data/dropoff_points.json)

### Modul 4 — Donasi Kain/Pakaian & Impact Tracker (Rani Faizah A)

**Donasi kain dan pakaian**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/donasi/`  | Melihat riwayat donasi sendiri dan mencari dengan parameter `q`, misalnya menurut nama barang atau kota. |
| POST | `/api/v1/donasi/`  | Mengajukan donasi beserta foto melalui `multipart/form-data`. |
| GET | `/api/v1/donasi/options/`  | Mengambil pilihan jenis donasi, kategori pakaian, kondisi barang, dan metode penyerahan untuk formulir. |
| GET | `/api/v1/donasi/<int:pk>/`  | Membuka satu donasi milik pengguna untuk melihat barang, jumlah, dan status konfirmasinya. |

**Impact Tracker**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/impact-tracker/`  | Melihat statistik komunitas, jumlah pengajuan per tahap donasi dan upcycling, grafik donasi bulanan, serta aktivitas terbaru. Pengguna yang masuk juga mendapat ringkasan upcycling pribadi. |

Parameter `period` mengatur rentang grafik donasi. Pilih `6` atau `12` bulan, atau `all` untuk seluruh riwayat. Periode bawaan adalah 12 bulan. [Perhitungan Impact Tracker](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/ee3fb86cd41a3159f45d68a66600938919ef62b0/impact_tracker/services.py)

### Modul 5 — Upcycling Request & Points/Reward (M. Rezky Syahputra)

**Permintaan upcycling**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET, POST | `/api/v1/upcycling/requests/` | Melihat daftar permintaan sendiri atau mengajukan pengolahan kain. |
| GET | `/api/v1/upcycling/requests/?q=...`  | Menambahkan pencarian dan filter pada daftar yang sudah ada. Filter mengikuti web: `status`, `category`, rentang tanggal `from` dan `to`, serta urutan `order`. |
| GET, PATCH | `/api/v1/upcycling/requests/<uuid:pk>/` | Melihat detail permintaan sendiri atau mengubahnya selama menunggu penugasan pengrajin. |
| POST | `/api/v1/upcycling/requests/<uuid:pk>/fabric-handoff/` | Mengirim rencana penyerahan kain kepada pengrajin. |
| POST | `/api/v1/upcycling/requests/<uuid:pk>/approve-quote/` | Menyetujui penawaran harga pengolahan. |
| POST | `/api/v1/upcycling/requests/<uuid:pk>/product-delivery/` | Mengirim detail pengiriman produk dan memulai tahap produksi. |
| POST | `/api/v1/upcycling/requests/<uuid:pk>/confirm-completion/` | Mengonfirmasi penyelesaian permintaan dan mencatat poin pengguna. |
| POST | `/api/v1/upcycling/requests/<uuid:pk>/cancel/` | Membatalkan permintaan pada tahap yang diizinkan atau menolak penawaran yang tertunda. |
| GET | `/api/v1/upcycling/artisan/requests/` | Pengrajin melihat permintaan yang ditugaskan kepadanya. |
| POST | `/api/v1/upcycling/requests/<uuid:pk>/artisan-action/` | Pengrajin meninjau permintaan, mencatat penerimaan dan hasil inspeksi kain, atau menandai produk siap. |
| GET | `/api/v1/upcycling/admin/requests/` | Staf melihat antrean permintaan dan pilihan pengrajin. |
| POST | `/api/v1/upcycling/admin/requests/<uuid:pk>/assign-artisan/` | Staf menugaskan pengrajin pada satu permintaan. |

**Poin dan voucher**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/rewards/overview/` | Melihat saldo, progres level berdasarkan total poin yang pernah diperoleh, kontribusi donasi dan upcycling, transaksi terbaru, serta pilihan voucher. |
| GET | `/api/v1/rewards/history/` | Melihat riwayat poin per halaman. Filter `type` menerima `all`, `in`, atau `out`. |
| GET | `/api/v1/rewards/catalog/` | Melihat katalog voucher yang tersedia untuk ditukar. |
| POST | `/api/v1/rewards/catalog/<int:reward_id>/redeem/` | Menukar poin dengan satu voucher dan menerima saldo poin terbaru. |
| GET | `/api/v1/rewards/vouchers/` | Melihat voucher yang telah ditukarkan oleh pengguna. |
| GET, POST | `/api/v1/rewards/admin/vouchers/` | Staf dengan izin terkait dapat melihat daftar voucher atau menambah voucher. |
| GET, PATCH | `/api/v1/rewards/admin/vouchers/<int:pk>/` | Staf dengan izin terkait dapat melihat atau memperbarui satu voucher. |

### Autentikasi & Manajemen Akun (Alisa Selvia Saharani)

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/auth/csrf/` | Mengambil token CSRF dan menetapkan cookie `csrftoken`. |
| POST | `/api/v1/auth/register/` | Mendaftarkan akun dengan `username`, `password1`, dan `password2`. Jika berhasil, pengguna langsung masuk dan menerima token CSRF baru. |
| POST | `/api/v1/auth/login/` | Masuk dengan `username` dan `password`, membuat sesi, dan memperoleh token CSRF baru. |
| POST | `/api/v1/auth/logout/` | Mengakhiri sesi pengguna. |
| GET | `/api/v1/auth/me/` | Memeriksa status login dan membaca identitas serta peran pengguna yang sedang masuk. |

Setelah login atau registrasi, simpan cookie sesi. Untuk permintaan yang mengubah data dalam sesi itu, kirim cookie beserta token CSRF terbaru melalui header `X-CSRFToken`. Untuk mengubah nama tampilan, bio, atau foto, gunakan `PATCH /api/v1/profile/` pada Modul 1. [Implementasi autentikasi](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/ee3fb86cd41a3159f45d68a66600938919ef62b0/main/api_views.py)

### Notifikasi & Pengaturan (Alisa Selvia Saharani)

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/auth/notifications/` | Melihat notifikasi sendiri. Gunakan `?unread=true` untuk menampilkan yang belum dibaca. |
| POST | `/api/v1/auth/notifications/<int:pk>/read/` | Menandai satu notifikasi sebagai sudah dibaca. |
| POST | `/api/v1/auth/notifications/read-all/` | Menandai semua notifikasi pengguna sebagai sudah dibaca. |
| GET, PATCH | `/api/v1/profile/settings/` | Melihat atau mengubah preferensi akun pengguna yang sedang masuk. |

## Menjalankan

```bash
git clone <url-repository> rebatik-mobile
cd rebatik-mobile

flutter pub get
flutter run --dart-define-from-file=env.example.json
flutter run -d chrome --dart-define-from-file=env.example.json
```

`env.example.json` berisi alamat PWS untuk menjalankan aplikasi. Untuk memakai konfigurasi
sendiri, salin file itu ke `env.json`, ubah nilainya, lalu ganti argumen menjadi
`--dart-define-from-file=env.json`. File `env.json` lokal diabaikan Git. Isi
`GOOGLE_SERVER_CLIENT_ID` dengan OAuth Web Client ID dari tim hanya bila perlu mencoba Google
Sign-In. Simpan Client Secret di sisi server.

Untuk backend lokal, gunakan `http://127.0.0.1:8000` di Chrome atau
`http://10.0.2.2:8000` dari emulator Android. Gunakan alamat HTTPS PWS untuk demo atau rilis.

| Perintah | Kegunaan |
|----------|----------|
| `flutter analyze` | Memeriksa kualitas kode |
| `flutter test` | Menjalankan tes dengan respons API tiruan (alamat dasar tiruan diatur otomatis di `test/flutter_test_config.dart`) |
| `flutter build apk --release --dart-define-from-file=env.json` | Membangun APK rilis dengan konfigurasi tim |

## Troubleshooting & Masalah Umum

| Gejala / Pesan Error | Kemungkinan Penyebab | Solusi |
|---|---|---|
| `flutter: command not found` | Jalur folder `flutter/bin` belum terdaftar pada variabel `PATH`. | Masukkan jalur lengkap folder `flutter/bin` ke System/User Environment Variables `PATH`, simpan, lalu buka sesi terminal baru. |
| `Some Android licenses not accepted` | Lisensi komponen SDK Android belum disetujui. | Jalankan `flutter doctor --android-licenses` di terminal dan ketik `y` pada setiap pertanyaan. |
| `Visual Studio not installed` | Deteksi toolchain Windows C++. | Boleh diabaikan dengan aman jika target eksekusi adalah Android atau Web (Google Chrome). |
| `Error: The method '...' isn't defined for the class 'MyHomePage'` | Ada kurung kurawal `{}` yang salah tutup atau penempatan method di luar kelas. | Periksa kembali struktur kurung kurawal pada berkas `menu.dart`. Pastikan method `build` berada di dalam cakupan blok `class MyHomePage`. |
| `Undefined name 'MyHomePage'` di `main.dart` | Berkas `menu.dart` belum diimpor ke `main.dart`. | Tambahkan baris `import 'package:myportofolio_mobile/menu.dart';` di bagian paling atas `main.dart`. |
| Proses `flutter run` terhenti lama pada *Running Gradle task ‘assembleDebug’…* | Pertama kali mengunduh file wrapper Gradle dan dependensi Android. | Biarkan proses selesai atau pakai perintah Chrome di bagian Menjalankan untuk mengecek tampilan. |

## Tautan

| | |
|---|---|
| **Desain UI/UX** | [Figma ReBatik-Mobile](https://www.figma.com/team_invite/redeem/xncR93E4zlnRJtCDqu4D7p?t=LXe1ZVPkQu6McFi1-21) |
| **Website dan sumber data** | [alisa-selvia-rebatik.pws.cs.ui.ac.id](https://alisa-selvia-rebatik.pws.cs.ui.ac.id/) |
| **APK** | Menyusul menjelang pengumpulan akhir |