import 'produk.dart';
import 'produk_minuman.dart';

class ItemTransaksi {
  final Produk produk;
  final int jumlah;
  final String namaSaatTransaksi;
  final String kategoriSaatTransaksi;
  final String jenisSaatTransaksi;
  final double hargaSaatTransaksi;

  ItemTransaksi(this.produk, this.jumlah)
      : namaSaatTransaksi = produk.nama,
        kategoriSaatTransaksi = produk.kategori,
        jenisSaatTransaksi = produk is ProdukMinuman ? 'minuman' : 'makanan',
        hargaSaatTransaksi = produk.harga;

  ItemTransaksi.dariSnapshot({
    required this.produk,
    required this.jumlah,
    required this.namaSaatTransaksi,
    required this.kategoriSaatTransaksi,
    required this.jenisSaatTransaksi,
    required this.hargaSaatTransaksi,
  });

  double get subtotal => hargaSaatTransaksi * jumlah;
}
