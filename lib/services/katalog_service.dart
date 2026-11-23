import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'database_service.dart';

class KatalogService extends ChangeNotifier {
  KatalogService({DatabaseService? databaseService})
      : _db = databaseService ?? DatabaseService.instance;

  final DatabaseService _db;
  final List<Produk> _katalog = [];
  final Set<String> _kategoriUnik = {};

  List<Produk> get katalog => List.unmodifiable(_katalog);
  Set<String> get kategoriUnik => Set.unmodifiable(_kategoriUnik);

  void _setKatalog(List<Produk> data) {
    _katalog
      ..clear()
      ..addAll(data);
    _kategoriUnik
      ..clear()
      ..addAll(_katalog.map((produk) => produk.kategori));
  }

  Future<void> muatDariDatabase() async {
    var daftar = await _db.getAllProduk();

    if (daftar.isEmpty) {
      await _db.insertProduk(
        ProdukMakanan.restok('MKN001', 'Nasi Goreng', 15000, 20),
      );
      await _db.insertProduk(
        ProdukMinuman.restok(
          'MNM001',
          'Es Teh Manis',
          5000,
          30,
          dingin: true,
        ),
      );
      daftar = await _db.getAllProduk();
    }

    _setKatalog(daftar);
    notifyListeners();
  }

  Future<void> tambahProduk(Produk produk) async {
    await _db.insertProduk(produk);
    _katalog.add(produk);
    _kategoriUnik.add(produk.kategori);
    notifyListeners();
  }

  Future<void> ubahProduk(Produk produk) async {
    await _db.updateProduk(produk);
    final index = _katalog.indexWhere((item) => item.kode == produk.kode);
    if (index >= 0) {
      _katalog[index] = produk;
    }
    _kategoriUnik
      ..clear()
      ..addAll(_katalog.map((item) => item.kategori));
    notifyListeners();
  }

  Future<void> hapusProduk(String kode) async {
    await _db.deleteProduk(kode);
    _katalog.removeWhere((item) => item.kode == kode);
    _kategoriUnik
      ..clear()
      ..addAll(_katalog.map((item) => item.kategori));
    notifyListeners();
  }

  List<Produk> filterByKategori(String? kategori) {
    if (kategori == null || kategori == 'Semua') {
      return katalog;
    }
    return _katalog.where((produk) => produk.kategori == kategori).toList();
  }

  Future<void> simpanCheckout(
    Transaksi transaksi,
    Keranjang keranjang,
  ) async {
    await _db.simpanCheckout(transaksi);
    keranjang.konfirmasiCheckout();
    final daftarTerbaru = await _db.getAllProduk();
    _setKatalog(daftarTerbaru);
    notifyListeners();
  }

  Future<List<Transaksi>> riwayat() => _db.getAllTransaksi();
}
