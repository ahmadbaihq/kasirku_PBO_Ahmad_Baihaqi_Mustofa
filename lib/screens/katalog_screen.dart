import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/katalog_service.dart';
import '../widgets/produk_card.dart';
import 'detail_produk_screen.dart';
import 'form_produk_screen.dart';

class KatalogScreen extends StatefulWidget {
  const KatalogScreen({
    required this.katalogService,
    required this.keranjang,
    required this.onKeranjangBerubah,
    super.key,
  });

  final KatalogService katalogService;
  final Keranjang keranjang;
  final VoidCallback onKeranjangBerubah;

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  String _kategoriDipilih = 'Semua';

  Future<void> _bukaForm({Produk? produk}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FormProdukScreen(
          katalogService: widget.katalogService,
          produk: produk,
        ),
      ),
    );
  }

  Future<void> _hapusProduk(Produk produk) async {
    if (widget.keranjang.jumlahPerProduk.containsKey(produk.kode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk yang ada di keranjang tidak dapat dihapus.'),
        ),
      );
      return;
    }

    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('Produk "${produk.nama}" akan dihapus dari katalog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (setuju != true || !mounted) return;

    try {
      await widget.katalogService.hapusProduk(produk.kode);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus produk: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.katalogService,
      builder: (context, _) {
        final kategoriLain = widget.katalogService.kategoriUnik.toList()
          ..sort();
        final kategori = ['Semua', ...kategoriLain];
        if (!kategori.contains(_kategoriDipilih)) {
          _kategoriDipilih = 'Semua';
        }

        final produkList =
            widget.katalogService.filterByKategori(_kategoriDipilih);

        return Scaffold(
          appBar: AppBar(
            title: const Text('KasirKu Mini'),
            actions: [
              IconButton(
                tooltip: 'Tambah produk',
                onPressed: () => _bukaForm(),
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: DropdownButtonFormField<String>(
                  key: ValueKey(_kategoriDipilih),
                  initialValue: _kategoriDipilih,
                  decoration: const InputDecoration(
                    labelText: 'Filter kategori',
                    prefixIcon: Icon(Icons.filter_list),
                  ),
                  items: kategori
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _kategoriDipilih = value);
                    }
                  },
                ),
              ),
              Expanded(
                child: produkList.isEmpty
                    ? const Center(
                        child: Text('Belum ada produk pada kategori ini.'),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.92,
                        ),
                        itemCount: produkList.length,
                        itemBuilder: (context, index) {
                          final produk = produkList[index];
                          return ProdukCard(
                            produk: produk,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => DetailProdukScreen(
                                    produk: produk,
                                    keranjang: widget.keranjang,
                                    onKeranjangBerubah:
                                        widget.onKeranjangBerubah,
                                  ),
                                ),
                              );
                            },
                            onEdit: () {
                              if (widget.keranjang.jumlahPerProduk
                                  .containsKey(produk.kode)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Keluarkan produk dari keranjang sebelum mengubahnya.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              _bukaForm(produk: produk);
                            },
                            onDelete: () => _hapusProduk(produk),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
