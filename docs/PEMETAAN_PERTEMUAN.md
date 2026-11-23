# Pemetaan Pertemuan 0–16

Dokumen ini menunjukkan hubungan materi modul praktikum dengan file proyek.

| Pertemuan | Fokus | Implementasi proyek |
|---|---|---|
| 0 | Persiapan lingkungan | `pubspec.yaml`, skrip generate platform Android, README |
| 1 | Variabel dasar Dart | Field bertipe `String`, `double`, `int`, `bool` pada model |
| 2 | Class dan constructor | `Produk`, `ProdukMakanan`, `ProdukMinuman` |
| 3 | Parameter method | `tampilkanInfo`, `tambahStok`, `aturDiskon`, `cetakStruk` |
| 4 | Relasi objek dan collections | `Kasir`, `Keranjang`, `Transaksi`, `ItemTransaksi`, `List`, `Map`, `Set` |
| 5 | Abstraksi dan enkapsulasi | `abstract class Produk`, `_harga`, `_stok`, getter/setter |
| 6 | Inheritance dan mixin | `ProdukMakanan`, `ProdukMinuman`, `BisaDiskon`, `ProdukPromo` |
| 7 | Polimorfisme dan implicit interface | `hitungPajak()` dan `Transaksi implements BisaDicetak` |
| 8 | UTS/checkpoint model domain | Unit test model pada `test/models_test.dart` |
| 9 | Dart libraries dan dependency | Barrel file `models.dart`, `pubspec.yaml`, pemisahan folder |
| 10 | Exception dan null safety | `exceptions.dart`, `String?`, `DateTime?`, `late` pada database |
| 11–12 | UI dan event handling | Katalog, detail, keranjang, riwayat, form produk |
| 13–14 | Git dan dokumentasi | `.gitignore`, README, panduan Git pada dokumen ini |
| 15 | SQLite persistence | `database_service.dart`, `katalog_service.dart` |
| 16 | UAS/Definition of Done | Checklist akhir di bawah |

## Checklist evaluasi

- [ ] `flutter analyze` tidak menghasilkan error.
- [ ] `flutter test` lulus.
- [ ] `flutter run` berhasil pada emulator atau perangkat Android.
- [ ] Produk dapat ditambah, dibaca, diubah, dan dihapus.
- [ ] Produk dan transaksi tetap tersimpan setelah aplikasi ditutup total.
- [ ] Checkout mengurangi stok dan menyimpan transaksi.
- [ ] Checkout menolak keranjang kosong dan jumlah yang melebihi stok.
- [ ] Pajak makanan dan minuman menunjukkan hasil berbeda.
- [ ] Riwayat transaksi tetap menyimpan nama dan harga saat transaksi, meskipun data produk kemudian berubah.
- [ ] Mahasiswa dapat menunjukkan file dan menjelaskan konsep OOP yang diterapkan.

## Contoh skenario UTS

Tambahkan subclass `ProdukAlatTulis extends Produk` dengan pajak contoh 4%, lalu masukkan objeknya bersama produk makanan dan minuman ke dalam `List<Produk>`. Jalankan loop yang sama untuk membuktikan polimorfisme.

## Contoh alur demo UAS

1. Buka katalog dan tampilkan produk.
2. Buka detail produk dan jelaskan perbedaan hasil `hitungPajak()`.
3. Tambahkan produk ke keranjang.
4. Uji checkout normal.
5. Uji checkout dengan jumlah melebihi stok.
6. Buka riwayat dan tampilkan struk.
7. Tutup total aplikasi, buka kembali, dan buktikan data masih tersimpan.
8. Tunjukkan model OOP, relasi objek, database, dan struktur Git.
