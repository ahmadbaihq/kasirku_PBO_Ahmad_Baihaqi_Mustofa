import 'package:flutter/material.dart';

import '../models/models.dart';
import '../utils/formatters.dart';

class DetailProdukScreen extends StatelessWidget {
  const DetailProdukScreen({
    required this.produk,
    required this.keranjang,
    required this.onKeranjangBerubah,
    super.key,
  });

  final Produk produk;
  final Keranjang keranjang;
  final VoidCallback onKeranjangBerubah;

  @override
  Widget build(BuildContext context) {
    final pajak = produk.hitungPajak();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 42,
            child: Icon(
              produk is ProdukMakanan ? Icons.restaurant : Icons.local_drink,
              size: 38,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            produk.nama,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            produk.kategori,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _InfoRow(label: 'Kode produk', value: produk.kode),
          _InfoRow(label: 'Harga', value: formatRupiah(produk.harga)),
          _InfoRow(label: 'Stok', value: '${produk.stok}'),
          _InfoRow(label: 'Pajak contoh', value: formatRupiah(pajak)),
          if (produk case final ProdukMinuman minuman)
            _InfoRow(
              label: 'Penyajian',
              value: minuman.dingin ? 'Dingin' : 'Tidak ditandai dingin',
            ),
          if (produk.catatan != null)
            _InfoRow(label: 'Catatan', value: produk.catatan!),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: produk.stok <= 0
                ? null
                : () {
                    keranjang.tambah(produk);
                    onKeranjangBerubah();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${produk.nama} ditambahkan ke keranjang'),
                      ),
                    );
                    Navigator.of(context).pop();
                  },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Tambah ke Keranjang'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
