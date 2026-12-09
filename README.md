<p align="center">
  <img src="assets/images/readme/coverReadMe.webp" alt="ReBatik Mobile" width="100%">
</p>

<div align="center">

# ReBatik Mobile

Klien mobile Flutter untuk ReBatik: platform upcycling yang mengubah pakaian dan kain tak terpakai
menjadi karya baru bernuansa batik Nusantara.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Django REST Framework](https://img.shields.io/badge/Django_REST-092E20?logo=django&logoColor=white)
![Material 3](https://img.shields.io/badge/Material_3-teal)

[Tentang](#tentang) · [Modul](#modul) · [Alur Pengguna](#alur-pengguna) · [Arsitektur](#arsitektur) · [API](#referensi-api) · [Menjalankan](#menjalankan) · [Tim](#tim) · [Troubleshooting](#troubleshooting--masalah-umum) · [AI Disclosure](#ai-disclosure-pengungkapan-penggunaan-ai)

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
| "Bajuku masih bagus, sayang kalau dibuang." | Donasi Kain/Pakaian mengumpulkan foto, kategori, kondisi, dan deskripsi barang. Statusnya dapat dipantau di Riwayat Donasi Saya. |
| "Aku punya kain favorit, bisa dijadikan tas atau pouch?" | Upcycling Request menerima pengajuan dan menampilkan statusnya. Poin dari permintaan yang selesai bisa ditukar menjadi voucher diskon di Points & Rewards. |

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
| Rani Faizah A | 2506624013 | Modul 4: Donasi Kain/Pakaian & Impact Tracker + Editing Video |
| M. Rezky Syahputra | 2506614006 | Modul 5: Upcycling Request dan Points & Rewards |

## Modul

Alur ReBatik: **Donasi** kain atau pakaian, **Ajukan** upcycling, **Rancang** batik custom,
**Belanja** produk di marketplace, lalu **Kumpulkan** poin untuk ditukar voucher. Poin yang
didapat dari donasi dan upcycling kembali dipakai untuk belanja produk hasil upcycling.

| Modul | Nama Modul | Fungsinya | Penanggung Jawab |
|:-----:|-----------|-----------|------------------|
| 1 | Landing Page & Profil | Beranda menampilkan pengenalan ReBatik untuk Guest serta saldo poin dan produk Marketplace untuk Eco-Member. Halaman Profil mobile masih dalam pengembangan. | Ausy Dhafa Adhitama |
| 2 | Batik Custom & Batik Story | Batik Story: sejarah, asal-usul, filosofi, dan makna motif. Batik Custom: desain berdasarkan gender, style, dan color palette, rekomendasi sesuai tone warna, diterapkan ke model pakaian, lalu dipesan | Alisa Selvia Saharani |
| 3 | Marketplace & Drop-Off Point | Menjelajahi dan membeli produk hasil upcycling, serta menemukan lokasi pengumpulan kain atau pakaian bekas. | Ahyan Timuardi |
| 4 | Donasi Kain/Pakaian & Impact Tracker | Menerima pengajuan donasi beserta foto, kategori, kondisi, dan deskripsi barang. Impact Tracker menampilkan statistik donasi dan upcycling komunitas. | Rani Faizah A |
| 5 | Upcycling Request dan Points & Rewards | Mengajukan pengolahan kain menjadi produk baru, memantau status, melihat saldo dan riwayat poin, serta menukar poin menjadi voucher diskon Marketplace. | M. Rezky Syahputra |

**Di luar modul (dikerjakan Alisa Selvia Saharani):** autentikasi Sign In & Sign Up,
navbar/drawer, notifikasi aktivitas pengguna, dan halaman pengaturan akun.

Akun dan peran pengguna berasal dari backend yang sama dengan ReBatik web. Preferensi di
layar Pengaturan Notifikasi mobile saat ini disimpan sementara selama aplikasi berjalan.

Tarik ke bawah dari bagian atas halaman untuk memuat ulang data di Home Eco-Member, Points &
Rewards, Impact Tracker, serta daftar dan detail permintaan Upcycling.


## Alur pengguna

Tiga contoh perjalanan di dalam aplikasi (ilustrasi).

**Donatur: dari lemari ke tangan pengrajin**

1. Membuka *Drop-Off Point* dan mencari titik pengumpulan terdekat berdasarkan kota.
2. Mengisi form *Donasi* dengan foto, jenis, kondisi, dan jumlah barang.
3. Memantau status di **Donasi → Riwayat Donasi Saya**, lalu menerima poin ketika donasi diverifikasi.
4. Menukar poin di **Points & Rewards**, lalu memilih kode di **Voucher Points & Rewards** saat checkout Marketplace dengan akun yang sama.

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
| Melihat notifikasi akun dan mengakses pengaturan | | ✓ |

Riwayat donasi, permintaan upcycling, pesanan, dan voucher mengikuti akun yang sedang masuk.

## Arsitektur

Flutter membaca dan mengubah data melalui API Django. Backend menjalankan aturan bisnis yang
sama untuk web dan mobile.

```mermaid
flowchart LR
    A[Aplikasi Flutter] -- JSON lewat HTTPS --> B[Django REST API di PWS]
    B --> C[(Database)]
    B --> D[Cloudinary: foto unggahan]
    B --> E[API Wilayah Indonesia: emsifa]
```

Autentikasi memakai sesi Django dengan perlindungan CSRF. Diagram ini mengikuti alur login mobile.

```mermaid
sequenceDiagram
    participant App as Aplikasi Flutter
    participant API as Django REST API
    App->>API: POST /api/v1/auth/login/
    API-->>App: cookie sesi, data pengguna, dan token CSRF
    App->>API: POST atau PATCH dengan cookie sesi dan header X-CSRFToken
    API-->>App: respons JSON
```

Data wilayah untuk form alamat diambil dari API Wilayah Indonesia (emsifa) melalui backend, yang
menyimpan cache agar aplikasi tidak bergantung langsung pada layanan eksternal.

## Referensi API

Alamat dasar PWS adalah `https://alisa-selvia-rebatik.pws.cs.ui.ac.id`. Rute yang terdaftar dapat dilihat di [konfigurasi URL backend](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/main/config/urls.py).

Referensi ini juga memuat rute backend untuk staf, pengrajin, dan fitur yang belum terhubung ke
layar mobile. Ganti `<int:pk>` dengan ID angka dan `<uuid:pk>` dengan UUID.

### Modul 1 — Landing Page & Profil (Ausy Dhafa Adhitama)

**Landing Page**

Konten pengenalan pada beranda berasal dari widget Flutter. Home Eco-Member mengambil saldo dari
`GET /api/v1/rewards/overview/` dan produk dari `GET /api/v1/marketplace/products/`.

**Profil pengguna**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET, POST, PATCH | `/api/v1/profile/` | Melihat profil sendiri (`GET`), membuat profil (`POST`), atau memperbarui sebagian datanya (`PATCH`). |
| GET | `/api/v1/profile/overview/` | Mengambil informasi akun, profil, ringkasan aktivitas, dan riwayat terbaru pengguna. |

Halaman Profil mobile menampilkan informasi akun, ringkasan aktivitas, dan riwayat pengguna. Pengguna juga dapat melengkapi atau memperbarui profil beserta foto profilnya.

[Rute API Profil](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/main/profiles/api_urls.py)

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
| POST | `/api/v1/batik-custom/orders/<int:order_id>/cancel/` | Membatalkan pesanan batik custom sendiri selama statusnya mengizinkan. |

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

Layanan wilayah Django di `/marketplace/api/regions/` mengambil provinsi serta kabupaten dan kota dari Emsifa. Titik pengumpulan berasal dari data lokasi ReBatik. [Implementasi layanan wilayah](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/main/marketplace/views.py) · [Data Drop-Off Point ReBatik](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/main/marketplace/data/dropoff_points.json)

### Modul 4 — Donasi Kain/Pakaian & Impact Tracker (Rani Faizah A)

**Donasi kain dan pakaian**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/donasi/` | Melihat riwayat donasi sendiri dan mencari dengan parameter `q`, misalnya menurut nama barang atau kota. |
| POST | `/api/v1/donasi/` | Mengajukan donasi beserta foto melalui `multipart/form-data`. |

Pilihan formulir dan rincian pada kartu riwayat ditampilkan dari data yang tersedia di aplikasi
dan respons daftar donasi. [Rute API Donasi](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/main/donasi/api_urls.py)

**Impact Tracker**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/impact-tracker/summary/` | Melihat statistik komunitas, jumlah pengajuan per tahap donasi dan upcycling, grafik donasi bulanan, serta aktivitas terbaru. Pengguna yang masuk juga mendapat ringkasan upcycling pribadi. |

Parameter `period` mengatur rentang grafik donasi. Pilih `6` atau `12` bulan, atau `all` untuk seluruh riwayat. Periode bawaan adalah 12 bulan. [Perhitungan Impact Tracker](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/main/impact_tracker/services.py)

### Modul 5 — Upcycling Request dan Points & Rewards (M. Rezky Syahputra)

**Permintaan upcycling**

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET, POST | `/api/v1/upcycling/requests/` | Melihat daftar permintaan sendiri atau mengajukan pengolahan kain. |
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

Pencarian, filter status atau kategori, dan pengurutan daftar Upcycling dilakukan di aplikasi
setelah daftar permintaan dimuat.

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

Voucher yang belum digunakan dapat dipilih saat checkout Marketplace dengan akun yang sama.
Untuk keranjang berisi beberapa produk, aplikasi menerapkan potongan ke satu produk dengan
subtotal terbesar. Potongan maksimal sebesar subtotal produk tersebut.

### Autentikasi & Manajemen Akun (Alisa Selvia Saharani)

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/auth/csrf/` | Mengambil token CSRF dan menetapkan cookie `csrftoken`. |
| POST | `/api/v1/auth/register/` | Mendaftarkan akun dengan `username`, `email`, `password1`, dan `password2`. Jika berhasil, pengguna langsung masuk dan menerima token CSRF baru. |
| POST | `/api/v1/auth/login/` | Masuk dengan nama pengguna atau email melalui field `username`, serta `password`. Server membuat sesi dan mengembalikan token CSRF baru. |
| POST | `/api/v1/auth/logout/` | Mengakhiri sesi di backend. Tombol Keluar di mobile saat ini membersihkan sesi lokal. |
| GET | `/api/v1/auth/me/` | Memeriksa status login dan membaca identitas serta peran pengguna yang sedang masuk. |
| POST | `/api/v1/auth/google/` | Masuk dengan token ID dari Google. |
| POST | `/api/v1/auth/password-reset/` | Meminta kode reset kata sandi melalui email. |
| POST | `/api/v1/auth/password-reset/confirm/` | Memverifikasi kode reset dan menyimpan kata sandi baru. |
| POST | `/api/v1/auth/delete-account/` | Menghapus akun pengguna yang sedang masuk. |

Setelah login atau registrasi, aplikasi menyimpan cookie sesi dan memakai token CSRF terbaru
dalam header `X-CSRFToken` untuk permintaan yang mengubah data.
[Rute API autentikasi](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik/blob/main/main/api_urls.py)

### Notifikasi & Pengaturan (Alisa Selvia Saharani)

| Metode | Endpoint | Fungsi |
|---|---|---|
| GET | `/api/v1/auth/notifications/` | Melihat notifikasi sendiri. Gunakan `?unread=true` untuk menampilkan yang belum dibaca. |
| POST | `/api/v1/auth/notifications/<int:pk>/read/` | Menandai satu notifikasi sebagai sudah dibaca. |
| POST | `/api/v1/auth/notifications/read-all/` | Menandai semua notifikasi pengguna sebagai sudah dibaca. |
| GET, PATCH | `/api/v1/profile/settings/` | Melihat atau mengubah preferensi akun di backend. Layar Pengaturan Notifikasi mobile saat ini menyimpan preferensi di memori. |

## Menjalankan

Gunakan Flutter dengan versi Dart yang memenuhi batas di [pubspec.yaml](pubspec.yaml).

```bash
git clone https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik-Mobile.git rebatik-mobile
cd rebatik-mobile

flutter doctor
flutter pub get
flutter devices
```

| Target | Perintah |
|--------|----------|
| HP Android atau emulator | `flutter run -d DEVICE_ID --dart-define-from-file=env.example.json` |
| Chrome | `flutter run -d chrome --dart-define-from-file=env.example.json` |

Untuk HP Android, aktifkan USB debugging dan setujui izin debugging di HP. Untuk emulator,
jalankan perangkat virtual dari Android Studio. Ganti `DEVICE_ID` dengan ID dari `flutter devices`.
Saat Flutter Web berjalan di alamat yang berbeda dari backend, login dan permintaan bersesi
bergantung pada konfigurasi CORS dan cookie backend.

`env.example.json` berisi alamat PWS untuk menjalankan aplikasi. Untuk memakai konfigurasi
sendiri, salin file itu ke `env.json`, ubah nilainya, lalu ganti argumen menjadi
`--dart-define-from-file=env.json`. File `env.json` lokal diabaikan Git. Isi
`GOOGLE_SERVER_CLIENT_ID` dengan OAuth Web Client ID dari tim hanya bila perlu mencoba Google
Sign-In. Untuk Android, tim juga perlu mendaftarkan nama paket dan SHA-1 dari sertifikat APK yang
dipakai di Google Cloud. Simpan Client Secret di sisi server.

Untuk backend lokal, isi `API_BASE_URL` dengan `http://127.0.0.1:8000` di Chrome atau
`http://10.0.2.2:8000` dari emulator Android. Dari HP Android, gunakan alamat IP LAN komputer
yang menjalankan Django jika kedua perangkat berada di jaringan yang sama. Gunakan alamat HTTPS
PWS untuk demo atau rilis.

| Perintah | Kegunaan |
|----------|----------|
| `flutter analyze` | Memeriksa kualitas kode |
| `flutter test` | Menjalankan tes dengan respons API tiruan (alamat dasar tiruan diatur otomatis di `test/flutter_test_config.dart`) |
| `flutter build apk --release --dart-define-from-file=env.json` | Membangun APK rilis dengan konfigurasi tim |

Pembuatan APK rilis lokal memerlukan keystore Android dan `android/key.properties` yang sesuai
dengan konfigurasi signing proyek.

## Troubleshooting & Masalah Umum

| Gejala / Pesan Error | Kemungkinan Penyebab | Solusi |
|---|---|---|
| `flutter: command not found` | Jalur folder `flutter/bin` belum terdaftar pada variabel `PATH`. | Masukkan jalur lengkap folder `flutter/bin` ke System/User Environment Variables `PATH`, simpan, lalu buka sesi terminal baru. |
| `Some Android licenses not accepted` | Lisensi komponen SDK Android belum disetujui. | Jalankan `flutter doctor --android-licenses` di terminal dan ketik `y` pada setiap pertanyaan. |
| `Visual Studio not installed` | Deteksi toolchain Windows C++. | Boleh diabaikan dengan aman jika target eksekusi adalah Android atau Web (Google Chrome). |
| Proses `flutter run` terhenti lama pada *Running Gradle task ‘assembleDebug’…* | Pertama kali mengunduh file wrapper Gradle dan dependensi Android. | Biarkan proses selesai atau pakai perintah Chrome di bagian Menjalankan untuk mengecek tampilan. |

## AI Disclosure (Pengungkapan Penggunaan AI)

### 1. Alat AI yang Digunakan

Tim menggunakan AI untuk membantu perancangan, implementasi, debugging, dan dokumentasi
ReBatik Mobile.

| Alat | Penggunaan |
|---|---|
| ChatGPT dan Codex (OpenAI) | Membantu memahami kode Dart dan Flutter, menyusun dan mengubah komponen, meninjau integrasi API Django, menganalisis error, dan menyiapkan tes. |
| Claude (Anthropic) | Membantu mengeksplorasi ide UI/UX dan susunan komponen halaman, termasuk Impact Tracker. |

### 2. Bentuk Penggunaan AI dalam Pengembangan

- **Desain antarmuka.** Membahas alur pengguna dan menyesuaikan rancangan Figma dengan ukuran layar ponsel.
- **Pengembangan Flutter.** Membantu implementasi widget, navigasi, pengelolaan state, validasi formulir, serta tampilan saat data dimuat atau gagal dimuat.
- **Integrasi API.** Membantu mencocokkan route, metode HTTP, dan bentuk respons di Flutter dengan kode backend Django.
- **Debugging dan dokumentasi.** Membantu menelusuri masalah berdasarkan log Flutter dan Gradle, serta menyusun petunjuk menjalankan aplikasi dan referensi API.

### 3. Strategi Penyusunan Prompt

Tim biasanya memberikan konteks seperti potongan kode, struktur folder, desain Figma, tangkapan layar,
atau pesan error. Permintaan dibuat per bagian dengan hasil yang diharapkan, misalnya memperbaiki
layout pada layar sempit atau mencocokkan data voucher dengan respons API. Setelah dicoba, prompt
disesuaikan berdasarkan hasil tampilan, perilaku fitur, atau temuan pengujian.

### 4. Keterbatasan AI dan Penyesuaian Manual

Saran AI terkadang memakai nama widget, route, atau field yang berbeda dari implementasi ReBatik.
Tim mencocokkannya dengan komponen, tema, aset, dan endpoint yang tersedia. Tampilan juga perlu
dilihat langsung karena panjang teks, ukuran layar, dan perilaku scroll dapat berbeda dari rancangan.
Untuk masalah build dan integrasi, tim memeriksa kembali log, dependensi, dan konfigurasi perangkat.

### 5. Verifikasi dan Pengujian

Pemeriksaan dipilih sesuai perubahan. Tim menggunakan `flutter analyze` untuk analisis statis dan
`flutter test` untuk tes widget serta layanan dengan respons API tiruan. Tampilan dan interaksi juga
dicoba dengan menjalankan aplikasi di perangkat atau Chrome sesuai target fitur. Hasil tes dengan
respons tiruan mencakup perilaku klien. Login Google dan integrasi server bergantung pada konfigurasi
lingkungan yang digunakan saat pengujian.

### 6. Transparansi dan Tanggung Jawab Pengembangan

Tim meninjau, menyesuaikan, dan menguji perubahan yang dibantu AI. Keputusan akhir tentang desain,
fungsionalitas, integrasi, dan perubahan yang masuk ke repo menjadi tanggung jawab tim pengembang.

## Tautan

| | |
|---|---|
| **Desain UI/UX** | [Figma ReBatik-Mobile](https://www.figma.com/design/gJW8wpJEUsppeykH2poUdE/Re-Batik-project?node-id=462-8&t=BwVp729D5vIU3IM6-1) |
| **Video promosi** | [Video promosi ReBatik](https://ristek.link/ReBatik) |
| **Website dan sumber data** | [alisa-selvia-rebatik.pws.cs.ui.ac.id](https://alisa-selvia-rebatik.pws.cs.ui.ac.id/) |
| **APK** | Jika versi sudah dipublikasikan, unduh APK di [GitHub Releases](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik-Mobile/releases). Build `main` yang berhasil juga menyediakan artefak `rebatik-release-apk`. [GitHub Actions](https://github.com/pbp-kelas-d-kelompok1-ReBatik/ReBatik-Mobile/actions/workflows/main.yaml) |