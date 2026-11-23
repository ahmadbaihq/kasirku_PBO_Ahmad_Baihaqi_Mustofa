import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/katalog_service.dart';
import '../utils/formatters.dart';

class KeranjangScreen extends StatefulWidget {
  const KeranjangScreen({
    required this.katalogService,
    required this.keranjang,
    required this.onCheckoutBerhasil,
    super.key,
  });

  final KatalogService katalogService;
  final Keranjang keranjang;
  final ValueChanged<Transaksi> onCheckoutBerhasil;

  @override
  State<KeranjangScreen> createState() => _KeranjangScreenState();
}

class _KeranjangScreenState extends State<KeranjangScreen> {
  final Kasir _kasir = Kasir('Kasir 1');
  bool _memprosesCheckout = false;

  void _ubahJumlah(Produk produk, int jumlah) {
    setState(() => widget.keranjang.ubahJumlah(produk, jumlah));
  }

  Future<void> _checkout() async {
    if (_memprosesCheckout) return;

    setState(() => _memprosesCheckout = true);
    try {
      // Asosiasi Kasir -> Keranjang terjadi melalui parameter method.
      final transaksi = _kasir.layani(widget.keranjang);

      // Simpan transaksi dan kurangi stok secara atomik di SQLite.
      await widget.katalogService.simpanCheckout(
        transaksi,
        widget.keranjang,
      );

      if (!mounted) return;
      widget.onCheckoutBerhasil(transaksi);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Checkout berhasil: ${transaksi.idTransaksi}'),
        ),
      );
    } on StokTidakCukupException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.pesan)),
      );
    } on KeranjangKosongException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.pesan)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Checkout gagal: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _memprosesCheckout = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keranjang = widget.keranjang;
    final produkList = keranjang.isi;

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: produkList.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 56),
                  SizedBox(height: 12),
                  Text('Keranjang masih kosong'),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: produkList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final produk = produkList[index];
                final jumlah =
                    keranjang.jumlahPerProduk[produk.kode] ?? 0;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          child: Icon(Icons.shopping_bag_outlined),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                produk.nama,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(formatRupiah(produk.harga)),
                              Text(
                                'Subtotal: ${formatRupiah(produk.harga * jumlah)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _ubahJumlah(produk, jumlah - 1),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('$jumlah'),
                        IconButton(
                          onPressed: () => _ubahJumlah(produk, jumlah + 1),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          onPressed: () => _ubahJumlah(produk, 0),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Total sementara')),
                  Text(
                    formatRupiah(keranjang.totalHarga),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: keranjang.isEmpty || _memprosesCheckout
                      ? null
                      : _checkout,
                  icon: _memprosesCheckout
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.point_of_sale),
                  label: const Text('Checkout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
