// Contoh generics: tipe T ditentukan saat Kotak digunakan.
class Kotak<T> {
  final T isi;

  Kotak(this.isi);

  void tampilkan() {
    print('Isi kotak: $isi (tipe: $T)');
  }
}
