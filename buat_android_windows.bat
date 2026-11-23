@echo off
setlocal
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter tidak ditemukan. Tambahkan Flutter SDK ke PATH terlebih dahulu.
  pause
  exit /b 1
)
if not exist pubspec.yaml (
  echo Jalankan file ini dari folder root proyek yang berisi pubspec.yaml.
  pause
  exit /b 1
)
if not exist android (
  echo Membuat platform Android...
  flutter create --platforms=android --org com.kasirku .
  if errorlevel 1 (
    echo Gagal membuat platform Android.
    pause
    exit /b 1
  )
) else (
  echo Folder android sudah tersedia, dilewati.
)
flutter pub get
if errorlevel 1 (
  echo pub get gagal. Periksa pesan error di atas.
  pause
  exit /b 1
)
echo Selesai. Buka folder proyek ini di Android Studio lalu jalankan flutter run.
pause
