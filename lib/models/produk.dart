import 'exceptions.dart';

abstract class Produk {
  final String kode;
  String nama;
  String kategori;

  double _harga;
  int _stok;
  bool tersedia;

  String? catatan;
  DateTime? waktuRestockTerakhir;

  Produk(
    this.kode,
    this.nama,
    this.kategori,
    double harga,
    int stok, {
    this.catatan,
    this.waktuRestockTerakhir,
  })  : _harga = harga,
        _stok = stok,
        tersedia = stok > 0 {
    if (kode.trim().isEmpty) {
      throw ArgumentError('Kode produk tidak boleh kosong');
    }
    if (harga < 0) {
      throw ArgumentError('Harga tidak boleh negatif');
    }
    if (stok < 0) {
      throw ArgumentError('Stok tidak boleh negatif');
    }
  }

  Produk.baru(String kode, String nama, String kategori, double harga)
      : this(kode, nama, kategori, harga, 0);

  Produk.restok(
    String kode,
    String nama,
    String kategori,
    double harga,
    int stokAwal,
  ) : this(kode, nama, kategori, harga, stokAwal);

  double get harga => _harga;

  set harga(double nilai) {
    if (nilai < 0) {
      throw ArgumentError('Harga tidak boleh negatif');
    }
    _harga = nilai;
  }

  int get stok => _stok;

  String tampilkanInfo(String prefix) =>
      '$prefix$nama - Rp${harga.toStringAsFixed(0)}';

  void tambahStok(int jumlah, [String? catatanBaru]) {
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah restok harus lebih dari 0');
    }
    _stok += jumlah;
    tersedia = _stok > 0;
    waktuRestockTerakhir = DateTime.now();
    if (catatanBaru != null) {
      catatan = catatanBaru;
    }
  }

  void kurangiStok(int jumlah) {
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah pengurangan stok harus lebih dari 0');
    }
    if (jumlah > _stok) {
      throw StokTidakCukupException(
        'Stok $nama tidak cukup (tersedia: $_stok, diminta: $jumlah)',
      );
    }
    _stok -= jumlah;
    tersedia = _stok > 0;
  }

  void aturDiskon({required double persen, String? alasan}) {
    if (persen < 0 || persen > 100) {
      throw ArgumentError('Persentase diskon harus antara 0 dan 100');
    }
    _harga = _harga - (_harga * persen / 100);
    if (alasan != null) {
      catatan = alasan;
    }
  }

  String cetakStruk({bool includeDiskon = false}) {
    final buffer = StringBuffer()
      ..writeln('$nama ($kategori)')
      ..writeln('Harga: Rp${harga.toStringAsFixed(0)}')
      ..writeln('Stok tersisa: $stok');
    if (includeDiskon && catatan != null) {
      buffer.writeln('Catatan: $catatan');
    }
    return buffer.toString();
  }

  double hitungPajak();
}
