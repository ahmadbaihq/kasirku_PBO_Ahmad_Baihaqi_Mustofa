import 'package:flutter_test/flutter_test.dart';
import 'package:kasirku_mini/models/models.dart';

void main() {
  group('Model Produk dan OOP', () {
    test('polimorfisme menghasilkan pajak berbeda', () {
      final List<Produk> katalog = [
        ProdukMakanan.restok('MKN001', 'Nasi Goreng', 15000, 10),
        ProdukMinuman.restok('MNM001', 'Es Teh', 5000, 20),
      ];

      expect(katalog[0].hitungPajak(), 1500);
      expect(katalog[1].hitungPajak(), 300);
    });

    test('mixin diskon menghitung harga promo', () {
      final promo = ProdukPromo(
        'PRM001',
        'Paket Hemat',
        'Makanan',
        20000,
        5,
        persenPromo: 10,
      );

      expect(promo.hargaPromo, 18000);
    });

    test('enkapsulasi menolak harga negatif melalui setter', () {
      final produk =
          ProdukMakanan.restok('MKN001', 'Nasi Goreng', 15000, 10);

      expect(
        () => produk.harga = -1000,
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('Keranjang dan Transaksi', () {
    test('checkout mengurangi stok dan membuat snapshot transaksi', () {
      final produk =
          ProdukMakanan.restok('MKN001', 'Nasi Goreng', 15000, 10);
      final keranjang = Keranjang()..tambah(produk, jumlah: 2);

      final transaksi = keranjang.checkout();

      expect(transaksi.totalHarga, 30000);
      expect(produk.stok, 8);
      expect(keranjang.isEmpty, isTrue);
      expect(transaksi.items.first.namaSaatTransaksi, 'Nasi Goreng');
      expect(transaksi.items.first.hargaSaatTransaksi, 15000);
    });

    test('checkout menolak jumlah yang melebihi stok', () {
      final produk =
          ProdukMakanan.restok('MKN001', 'Nasi Goreng', 15000, 2);
      final keranjang = Keranjang()..tambah(produk, jumlah: 5);

      expect(
        () => keranjang.checkout(),
        throwsA(isA<StokTidakCukupException>()),
      );
      expect(produk.stok, 2);
      expect(keranjang.isEmpty, isFalse);
    });

    test('checkout menolak keranjang kosong', () {
      expect(
        () => Keranjang().checkout(),
        throwsA(isA<KeranjangKosongException>()),
      );
    });
  });
}
