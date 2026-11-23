#!/usr/bin/env bash
set -e
if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter tidak ditemukan. Tambahkan Flutter SDK ke PATH terlebih dahulu."
  exit 1
fi
if [ ! -f pubspec.yaml ]; then
  echo "Jalankan skrip ini dari folder root proyek yang berisi pubspec.yaml."
  exit 1
fi
if [ ! -d android ]; then
  flutter create --platforms=android --org com.kasirku .
fi
flutter pub get
echo "Selesai. Buka folder proyek ini di Android Studio lalu jalankan flutter run."
