# Arsitektur KasirKu Mini

## Pembagian tanggung jawab

```text
UI (screens/widgets)
       |
       v
KatalogService (aturan alur aplikasi dan state katalog)
       |
       v
DatabaseService (akses SQLite)
       |
       v
SQLite lokal pada perangkat
```

### `models/`
Menyimpan objek domain dan aturan bisnis dasar:
- `Produk` menjadi abstraksi produk.
- `ProdukMakanan` dan `ProdukMinuman` mewarisi `Produk`.
- `Keranjang` mengagregasi referensi objek produk.
- `Transaksi` mengomposisikan `ItemTransaksi`.
- `Kasir` menggunakan `Keranjang` melalui parameter method.
- `BisaDicetak` menjadi kontrak yang diimplementasikan `Transaksi`.
- `BisaDiskon` menjadi mixin kemampuan diskon.

### `services/`
- `DatabaseService` mengelola tabel produk, transaksi, dan item transaksi.
- `KatalogService` menjadi penghubung UI, model, dan database.

### `screens/` dan `widgets/`
Menangani tampilan, navigasi, input pengguna, serta pemanggilan service. SQL tidak ditulis langsung di widget.

## Keputusan konsistensi data

Checkout dijalankan dalam satu transaksi SQLite: stok diperbarui, header transaksi disimpan, lalu seluruh detail transaksi disimpan. Jika satu operasi gagal, SQLite melakukan rollback. State keranjang baru dikosongkan setelah penyimpanan database berhasil.

`ItemTransaksi` menyimpan snapshot nama, kategori, jenis, dan harga saat transaksi. Dengan demikian, struk lama tidak berubah ketika nama atau harga produk di katalog diubah.

## Batas arsitektur

Aplikasi ini merupakan aplikasi praktikum lokal satu perangkat. Belum ada autentikasi, backend, sinkronisasi multi-perangkat, backup cloud, pencatatan shift kasir, atau audit log. Fitur tersebut tidak ditambahkan agar ruang lingkup tetap sesuai modul.
