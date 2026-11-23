import 'keranjang.dart';
import 'transaksi.dart';

class Kasir {
  final String nama;

  Kasir(this.nama);

  // Asosiasi: Keranjang hanya digunakan melalui parameter method.
  // Kasir tidak menyimpan Keranjang sebagai field.
  Transaksi layani(Keranjang keranjang) => keranjang.siapkanCheckout();
}
