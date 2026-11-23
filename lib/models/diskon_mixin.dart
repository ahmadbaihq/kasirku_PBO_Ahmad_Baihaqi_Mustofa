import 'produk_makanan.dart';

mixin BisaDiskon {
  double terapkanDiskon(double harga, double persenDiskon) {
    if (persenDiskon < 0 || persenDiskon > 100) {
      throw ArgumentError('Diskon harus antara 0 dan 100 persen');
    }
    return harga - (harga * persenDiskon / 100);
  }
}

class ProdukPromo extends ProdukMakanan with BisaDiskon {
  final double persenPromo;

  ProdukPromo(
    super.kode,
    super.nama,
    super.kategori,
    super.harga,
    super.stok, {
    required this.persenPromo,
  });

  double get hargaPromo => terapkanDiskon(harga, persenPromo);
}
