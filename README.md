# PBO PROJECT -AHMAD BAIHAQI MUSTOFA
# KasirKu Mini — Flutter + SQLite

Aplikasi kasir mobile sederhana untuk warung/kios kecil. Proyek ini disusun mengikuti alur dan konsep dalam **Modul Praktikum Pemrograman Berorientasi Objek – Membangun KasirKu Mini dengan Flutter di Android Studio**.

## Isi proyek

- Model domain: `Produk`, `ProdukMakanan`, `ProdukMinuman`, `ProdukPromo`, `Keranjang`, `Transaksi`, `ItemTransaksi`, dan `Kasir`.
- Konsep OOP: abstraksi, enkapsulasi, inheritance, overriding, polimorfisme, mixin, implicit interface, dan generics.
- Relasi objek: asosiasi, agregasi, dan komposisi.
- Exception handling dan null safety.
- UI Flutter: katalog, detail produk, keranjang/checkout, riwayat transaksi, serta formulir tambah/edit produk.
- SQLite lokal: produk dan transaksi tersimpan setelah aplikasi ditutup.
- Git/README dan unit test model.

## Persiapan

Pastikan komputer sudah memiliki:
1. Flutter SDK stable dan Dart SDK.
2. Android Studio.
3. Plugin Flutter dan Dart di Android Studio.
4. Android SDK serta emulator atau HP Android dengan USB Debugging.

Periksa instalasi:

```bash
flutter doctor -v
```

## Membuat platform Android

Folder `android/` sengaja tidak disertakan sebagai hasil generate yang terikat versi Flutter/Gradle di komputer tertentu. Buat platform Android satu kali dari root proyek:

```bash
flutter create --platforms=android --org com.kasirku .
```

Di Windows, Anda juga dapat menjalankan `buat_android_windows.bat`.

## Menjalankan aplikasi

Dari terminal Android Studio pada folder proyek:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Buka folder `kasirku_mini` (folder yang berisi `pubspec.yaml`) melalui Android Studio. Jangan hanya membuka folder `lib`.

## Alur aplikasi

1. Katalog: melihat produk, memfilter kategori, menambah, mengubah, dan menghapus produk.
2. Detail produk: melihat harga, stok, dan pajak; menambahkan produk ke keranjang.
3. Keranjang: mengubah kuantitas, menghapus item, dan checkout.
4. Riwayat: melihat transaksi tersimpan dan membuka detail struk.

Aplikasi akan mengisi dua data contoh (Nasi Goreng dan Es Teh Manis) hanya jika tabel produk masih kosong.

## Struktur folder

```text
lib/
  main.dart
  models/
    bisa_dicetak.dart
    diskon_mixin.dart
    exceptions.dart
    item_transaksi.dart
    kasir.dart
    keranjang.dart
    kotak.dart
    models.dart
    produk.dart
    produk_makanan.dart
    produk_minuman.dart
    transaksi.dart
  screens/
    detail_produk_screen.dart
    form_produk_screen.dart
    home_screen.dart
    katalog_screen.dart
    keranjang_screen.dart
    riwayat_screen.dart
  services/
    database_service.dart
    katalog_service.dart
  utils/
    formatters.dart
  widgets/
    produk_card.dart
test/
  models_test.dart
```

## Pemetaan konsep praktikum

| Materi | Implementasi |
|---|---|
| Variabel dan tipe data | Field pada model produk dan transaksi |
| Class dan constructor | `Produk`, `ProdukMakanan`, `ProdukMinuman` |
| Named/optional parameters | Constructor dan method model |
| Generics | `Kotak<T>`, `List<Produk>`, `Map<String, int>`, `Set<String>` |
| Asosiasi | `Kasir.layani(Keranjang)` |
| Agregasi | `Keranjang` menyimpan referensi `Produk` |
| Komposisi | `Transaksi` membuat dan mengelola `ItemTransaksi` |
| Abstraksi | `abstract class Produk` |
| Enkapsulasi | `_harga`, `_stok`, getter, setter, dan validasi |
| Inheritance | `ProdukMakanan` dan `ProdukMinuman extends Produk` |
| Mixin | `ProdukPromo with BisaDiskon` |
| Polimorfisme | `hitungPajak()` di-override per jenis produk |
| Implicit interface | `Transaksi implements BisaDicetak` |
| Exception | `StokTidakCukupException`, `KeranjangKosongException` |
| Null safety | `String?`, `DateTime?`, `??`, dan `late` |
| UI & event handling | Widget Flutter pada folder `screens/` dan `widgets/` |
| Persistence | `DatabaseService` menggunakan SQLite |
| Git & dokumentasi | `.gitignore` dan README ini |

## Catatan integrasi dan konsistensi

Beberapa contoh pada modul merupakan potongan kode bertahap dan belum membentuk satu aplikasi utuh jika ditempel sekaligus. Pada proyek ini bagian yang diperlukan untuk integrasi dilengkapi, khususnya:
- `Transaksi.waktu` dan snapshot nama/harga/kategori/jenis pada `ItemTransaksi`, agar riwayat tetap benar walaupun harga atau nama produk berubah.
- Checkout menyimpan transaksi dan mengurangi stok di dalam satu transaksi SQLite, lalu memperbarui state aplikasi setelah penyimpanan berhasil.
- Operasi tambah, baca, ubah, dan hapus produk disediakan agar pengelolaan data lebih lengkap.
- Listener/state UI dikelola melalui service dan widget Flutter.

Perbaikan tersebut mempertahankan tujuan dan konsep pembelajaran modul; bukan klaim bahwa setiap baris kode pada contoh bertahap modul disalin tanpa perubahan.

## Batasan

- Database disimpan lokal pada perangkat Android, tanpa backend/API dan tanpa sinkronisasi antarperangkat.
- Pajak makanan 10% dan minuman 6% mengikuti angka contoh dalam modul praktikum; angka tersebut adalah aturan demonstrasi, bukan ketentuan perpajakan umum.
- Sebelum digunakan untuk transaksi bisnis nyata, aturan pajak, keamanan, backup, audit, dan kebutuhan operasional perlu ditinjau kembali.
