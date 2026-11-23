import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/katalog_service.dart';
import '../utils/formatters.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({
    required this.katalogService,
    super.key,
  });

  final KatalogService katalogService;

  void _tampilkanStruk(BuildContext context, Transaksi transaksi) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detail Transaksi'),
        content: SingleChildScrollView(
          child: SelectableText(transaksi.cetakStruk()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: FutureBuilder<List<Transaksi>>(
        future: katalogService.riwayat(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memuat riwayat: ${snapshot.error}'),
              ),
            );
          }

          final riwayat = snapshot.data ?? [];
          if (riwayat.isEmpty) {
            return const Center(child: Text('Belum ada transaksi.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: riwayat.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final transaksi = riwayat[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.receipt_long),
                  ),
                  title: Text(transaksi.idTransaksi),
                  subtitle: Text(
                    '${formatTanggal(transaksi.waktu)}'
                    ' • ${transaksi.items.length} jenis produk',
                  ),
                  trailing: Text(
                    formatRupiah(transaksi.totalHarga),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () => _tampilkanStruk(context, transaksi),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
