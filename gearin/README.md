# GEARIN

GEARIN adalah aplikasi inventori dan pencatatan peminjaman alat. Aplikasi ini
membantu pemilik alat mencatat barang yang tersedia, melihat siapa yang meminjam,
dan memperbarui status saat barang dikembalikan.

## Identitas

- Nama: Syifa Khairina
- NIM: 701240028
- Kelas: SI 5A
- Mata kuliah: Pemrograman Mobile (SIF65005)

## Fitur

- Melihat katalog alat beserta kategori, harga sewa, dan stok tersedia.
- Mencari alat dan memfilter katalog berdasarkan kategori.
- Menambah, melihat detail, mengubah, dan menghapus data alat.
- Memvalidasi data alat dan peminjaman sebelum disimpan.
- Mencatat peminjaman dengan nama peminjam, jumlah unit, dan lama sewa.
- Melihat riwayat peminjaman dan menandai alat yang sudah dikembalikan.
- Menyimpan data secara lokal menggunakan SQLite.

## Screenshot

Sesuai ketentuan UAS, bagian ini perlu dilengkapi dengan minimal lima screenshot
layar aplikasi dalam folder `screenshots/`. Screenshot belum ditambahkan.

## Teknologi

- Flutter 3.x dan Dart 3.x
- Material 3
- SQLite melalui [`sqflite`](https://pub.dev/packages/sqflite)
- State management: [`provider`](https://pub.dev/packages/provider)
- Pengolahan path database: [`path`](https://pub.dev/packages/path)

## Menjalankan proyek

Pastikan Flutter 3.x dan Dart 3.x sudah terpasang, lalu jalankan:

```shell
flutter pub get
flutter run
```

Data disimpan di database lokal pada perangkat. Tidak diperlukan konfigurasi
Firebase atau REST API.

Untuk menjalankan pengujian dan pemeriksaan statis:

```shell
flutter test
flutter analyze
```

## Unduhan dan video

- Repository: `uas-mobile-701240028-gearin` (tautan publik belum tersedia)
- APK release: sudah dibuat lokal sebagai
  `build/app/outputs/flutter-apk/GEARIN_701240028_v1.0.0.apk`, belum diunggah ke GitHub Releases
- Video penjelasan: belum diunggah

## Penggunaan AI

Copilot digunakan sebagai alat bantu untuk meninjau dan mengembangkan sebagian
kode serta pengujian. Mahasiswa tetap bertanggung jawab memahami dan mampu
menjelaskan seluruh kode yang dikumpulkan. Rincian bagian yang dibantu AI perlu
dicocokkan dengan riwayat pengerjaan sebelum laporan akhir diserahkan.
