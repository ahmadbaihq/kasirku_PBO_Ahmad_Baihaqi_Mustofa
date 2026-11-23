import 'produk.dart';

class ProdukMakanan extends Produk {
  ProdukMakanan(
    super.kode,
    super.nama,
    super.kategori,
    super.harga,
    super.stok,
  );

  ProdukMakanan.baru(String kode, String nama, double harga)
      : super.baru(kode, nama, 'Makanan', harga);

  ProdukMakanan.restok(
    String kode,
    String nama,
    double harga,
    int stokAwal,
  ) : super.restok(kode, nama, 'Makanan', harga, stokAwal);

  @override
  double hitungPajak() => harga * 0.10;
}
