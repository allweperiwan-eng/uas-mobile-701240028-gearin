# GEARIN

Aplikasi inventaris dan peminjaman alat bengkel, lanjutan dari blog https://gearinbengkel.blogspot.com/

## Masalah
Stok dan peminjaman alat bengkel perlu dicatat dengan rapi.

## Identitas
- Nama: Syifa Khairina
- NIM: 701240028
- Kelas: 5A Sistem Informasi

## Teknologi
Flutter, Dart, Provider, SQLite (sqflite)
## Fitur
- Pengunjung dapat melihat katalog, detail alat, stok tersedia, serta mencari dan memfilter alat tanpa login.
- Admin mengatur PIN admin pada penggunaan pertama perangkat, lalu login untuk menambah, mengubah, dan menghapus alat.
- Admin mencatat peminjaman dan menandai pengembalian alat.
- Data tersimpan di SQLite
- PIN admin disimpan pada secure storage perangkat; akses admin hanya berlaku selama sesi aplikasi.

> GEARIN menggunakan PIN lokal untuk satu perangkat, bukan autentikasi server. Atur PIN admin sebelum perangkat digunakan pengunjung. Untuk banyak perangkat atau akses jarak jauh, aplikasi memerlukan autentikasi dan penyimpanan berbasis server.
## Screenshot
<img src="screenshots/1.jpeg" width="200">
<img src="screenshots/2.jpeg" width="200">
<img src="screenshots/3.jpeg" width="200">
<img src="screenshots/4.jpeg" width="200">
<img src="screenshots/5.jpeg" width="200">
<img src="screenshots/6.jpeg" width="200">

## Video Demo
[Tonton video demo GEARIN](https://drive.google.com/drive/folders/1r_DWwXPqA_-F2k5tm5apX7BPN7rr9lYK)

## Cara Menjalankan
1. Clone repositori ini
2. Jalankan `flutter pub get`
3. Hubungkan HP Android atau buka emulator
4. Jalankan `flutter run`

Pengunjung dapat langsung melihat katalog tanpa login. Pada penggunaan
pertama, admin memilih ikon admin, membuat PIN 6 angka, lalu menggunakan PIN
tersebut untuk membuka fitur pengelolaan. PIN tersimpan aman di perangkat dan
admin akan keluar saat sesi aplikasi dimulai ulang. Ini adalah akses admin lokal
untuk satu perangkat, bukan autentikasi server.

## Unduh APK
[Download GEARIN v1.0.0](https://github.com/allweperiwan-eng/uas-mobile-701240028-gearin/releases/download/v1.0.0/GEARIN_701240028_v1.0.0.apk)
## Sumber Paket
- [provider](https://pub.dev/packages/provider)
- [sqflite](https://pub.dev/packages/sqflite)
- [path](https://pub.dev/packages/path)
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
- Ikon: Material Icons bawaan Flutter