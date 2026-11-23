import 'bisa_dicetak.dart';
import 'item_transaksi.dart';
import 'produk.dart';

class Transaksi implements BisaDicetak {
  final String idTransaksi;
  final DateTime waktu;
  final List<ItemTransaksi> _items = [];

  Transaksi(
    this.idTransaksi, {
    DateTime? waktu,
  }) : waktu = waktu ?? DateTime.now();

  Transaksi.dariDatabase(
    this.idTransaksi, {
    required this.waktu,
    required List<ItemTransaksi> items,
  }) {
    _items.addAll(items);
  }

  void tambahItem(Produk produk, int jumlah) {
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah item transaksi harus lebih dari 0');
    }
    _items.add(ItemTransaksi(produk, jumlah));
  }

  List<ItemTransaksi> get items => List.unmodifiable(_items);

  double get totalHarga =>
      _items.fold(0.0, (total, item) => total + item.subtotal);

  @override
  String cetakStruk() {
    final buffer = StringBuffer()
      ..writeln('=== STRUK: $idTransaksi ===')
      ..writeln('Waktu: ${waktu.toLocal()}')
      ..writeln('--------------------------------');
    for (final item in _items) {
      buffer.writeln(
        '${item.namaSaatTransaksi} x${item.jumlah} = '
        'Rp${item.subtotal.toStringAsFixed(0)}',
      );
    }
    buffer
      ..writeln('--------------------------------')
      ..writeln('TOTAL: Rp${totalHarga.toStringAsFixed(0)}');
    return buffer.toString();
  }
}
