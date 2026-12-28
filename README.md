# Ditonton

Aplikasi katalog film dan serial TV untuk proyek Flutter Expert Dicoding. Menggunakan starter project Ditonton.

## Menjalankan dan menguji

Gunakan Flutter 3.50.4. Siapkan API key TMDB milik Anda dan berikan saat menjalankan aplikasi. Pengujian menggunakan respons tiruan dan tidak memerlukan API key.

```sh
flutter pub get
flutter analyze --no-fatal-infos
flutter test --coverage
flutter run --dart-define=TMDB_API_KEY=YOUR_API_KEY
```

Fitur film menggunakan Cubit dari `flutter_bloc` untuk beranda, rincian, pencarian, dan watchlist. Dari drawer pilih **TV Series** untuk melihat kategori, pencarian, rincian, rekomendasi, dan watchlist serial. Katalog film dan TV menggunakan satu klien HTTPS yang membatasi trust anchor ke Amazon Root CA 1 dan hanya menerima URL API TMDB. Poster memakai CDN TMDB.

## CI

[![Flutter CI](https://github.com/ronaldiputra09/ditonton-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/ronaldiputra09/ditonton-flutter/actions/workflows/ci.yml)

Workflow [Flutter CI](.github/workflows/ci.yml) berjalan saat push dan pull request. Workflow menjalankan analisis statis dan semua pengujian serta menyimpan laporan coverage sebagai artefak.

## Firebase pada Android

Daftarkan aplikasi Android dengan application ID `com.dicoding.ditonton` pada proyek Firebase yang mengaktifkan Google Analytics. Letakkan konfigurasi Android proyek tersebut di `android/app/google-services.json`. Gradle menerapkan plugin Google Services dan Crashlytics ketika konfigurasi tersedia.

```sh
flutter run --dart-define=ENABLE_FIREBASE=true --dart-define=TMDB_API_KEY=YOUR_API_KEY
```

Firebase merekam pembukaan aplikasi dan navigasi. Crashlytics menangani error Flutter dan error asinkron yang tidak ditangani. Untuk memverifikasi telemetri, jalankan aplikasi dengan konfigurasi Firebase aktif dan periksa Analytics DebugView serta Crashlytics di konsol Firebase.

This product uses the TMDB API but is not endorsed or certified by TMDB.
