import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/katalog_service.dart';

class FormProdukScreen extends StatefulWidget {
  const FormProdukScreen({
    required this.katalogService,
    this.produk,
    super.key,
  });

  final KatalogService katalogService;
  final Produk? produk;

  @override
  State<FormProdukScreen> createState() => _FormProdukScreenState();
}

class _FormProdukScreenState extends State<FormProdukScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kodeController;
  late final TextEditingController _namaController;
  late final TextEditingController _kategoriController;
  late final TextEditingController _hargaController;
  late final TextEditingController _stokController;

  String _jenis = 'makanan';
  bool _dingin = false;
  bool _menyimpan = false;
  String? _error;

  bool get _sedangEdit => widget.produk != null;

  @override
  void initState() {
    super.initState();
    final produk = widget.produk;

    _kodeController = TextEditingController(text: produk?.kode ?? '');
    _namaController = TextEditingController(text: produk?.nama ?? '');
    _kategoriController = TextEditingController(text: produk?.kategori ?? '');
    _hargaController = TextEditingController(
      text: produk == null ? '' : produk.harga.toStringAsFixed(0),
    );
    _stokController = TextEditingController(
      text: produk == null ? '0' : produk.stok.toString(),
    );

    if (produk is ProdukMinuman) {
      _jenis = 'minuman';
      _dingin = produk.dingin;
    } else if (produk is ProdukMakanan) {
      _jenis = 'makanan';
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _kategoriController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  String? _wajibIsi(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi';
    }
    return null;
  }

  String? _validasiHarga(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Harga wajib diisi';
    }
    final harga = double.tryParse(value.replaceAll(',', '.'));
    if (harga == null || harga < 0) {
      return 'Masukkan harga berupa angka >= 0';
    }
    return null;
  }

  String? _validasiStok(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Stok wajib diisi';
    }
    final stok = int.tryParse(value);
    if (stok == null || stok < 0) {
      return 'Masukkan stok berupa bilangan bulat >= 0';
    }
    return null;
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final kode = _kodeController.text.trim();
    final nama = _namaController.text.trim();
    final kategori = _kategoriController.text.trim();
    final harga = double.parse(
      _hargaController.text.trim().replaceAll(',', '.'),
    );
    final stok = int.parse(_stokController.text.trim());

    final Produk produkBaru = _jenis == 'minuman'
        ? ProdukMinuman(
            kode,
            nama,
            kategori,
            harga,
            stok,
            dingin: _dingin,
          )
        : ProdukMakanan(kode, nama, kategori, harga, stok);

    setState(() {
      _menyimpan = true;
      _error = null;
    });

    try {
      if (_sedangEdit) {
        await widget.katalogService.ubahProduk(produkBaru);
      } else {
        await widget.katalogService.tambahProduk(produkBaru);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _menyimpan = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_sedangEdit ? 'Ubah Produk' : 'Tambah Produk'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _kodeController,
              readOnly: _sedangEdit,
              decoration: const InputDecoration(
                labelText: 'Kode produk',
                hintText: 'Contoh: MKN003',
              ),
              validator: _wajibIsi,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama produk'),
              validator: _wajibIsi,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kategoriController,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                hintText: 'Contoh: Makanan Berat',
              ),
              validator: _wajibIsi,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _jenis,
              decoration: const InputDecoration(labelText: 'Jenis produk'),
              items: const [
                DropdownMenuItem(
                  value: 'makanan',
                  child: Text('Makanan'),
                ),
                DropdownMenuItem(
                  value: 'minuman',
                  child: Text('Minuman'),
                ),
              ],
              onChanged: _sedangEdit
                  ? null
                  : (value) {
                      if (value != null) setState(() => _jenis = value);
                    },
            ),
            if (_jenis == 'minuman') ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Disajikan dingin'),
                value: _dingin,
                onChanged: (value) => setState(() => _dingin = value),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _hargaController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Harga (Rp)',
              ),
              validator: _validasiHarga,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stokController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
              validator: _validasiStok,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _menyimpan ? null : _simpan,
              child: _menyimpan
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
