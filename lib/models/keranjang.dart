import 'exceptions.dart';
import 'produk.dart';
import 'transaksi.dart';

class Keranjang {
  final List<Produk> isi = [];
  final Map<String, int> jumlahPerProduk = {};

  bool get isEmpty => isi.isEmpty;

  void tambah(Produk produk, {int jumlah = 1}) {
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah produk harus lebih dari 0');
    }
    if (!jumlahPerProduk.containsKey(produk.kode)) {
      isi.add(produk);
      jumlahPerProduk[produk.kode] = jumlah;
    } else {
      jumlahPerProduk[produk.kode] = jumlahPerProduk[produk.kode]! + jumlah;
    }
  }

  void ubahJumlah(Produk produk, int jumlah) {
    if (jumlah <= 0) {
      hapus(produk.kode);
      return;
    }
    if (jumlahPerProduk.containsKey(produk.kode)) {
      jumlahPerProduk[produk.kode] = jumlah;
    }
  }

  void hapus(String kodeProduk) {
    isi.removeWhere((produk) => produk.kode == kodeProduk);
    jumlahPerProduk.remove(kodeProduk);
  }

  void kosongkan() {
    isi.clear();
    jumlahPerProduk.clear();
  }

  double get totalHarga {
    return isi.fold(0.0, (total, produk) {
      final jumlah = jumlahPerProduk[produk.kode] ?? 0;
      return total + produk.harga * jumlah;
    });
  }

  Transaksi siapkanCheckout() {
    if (isi.isEmpty) {
      throw KeranjangKosongException(
        'Keranjang masih kosong, tidak bisa checkout',
      );
    }

    for (final produk in isi) {
      final jumlah = jumlahPerProduk[produk.kode] ?? 0;
      if (jumlah <= 0) {
        throw ArgumentError('Jumlah ${produk.nama} tidak valid');
      }
      if (jumlah > produk.stok) {
        throw StokTidakCukupException(
          'Stok ${produk.nama} tidak cukup '
          '(tersedia: ${produk.stok}, diminta: $jumlah)',
        );
      }
    }

    final transaksi = Transaksi(
      'TRX${DateTime.now().microsecondsSinceEpoch}',
    );
    for (final produk in isi) {
      transaksi.tambahItem(
        produk,
        jumlahPerProduk[produk.kode] ?? 0,
      );
    }
    return transaksi;
  }

  // Dipanggil setelah checkout berhasil tersimpan ke SQLite.
  void konfirmasiCheckout() {
    for (final produk in isi) {
      produk.kurangiStok(jumlahPerProduk[produk.kode] ?? 0);
    }
    kosongkan();
  }

  // Versi domain murni untuk latihan konsep tanpa database.
  Transaksi checkout() {
    final transaksi = siapkanCheckout();
    konfirmasiCheckout();
    return transaksi;
  }
}
