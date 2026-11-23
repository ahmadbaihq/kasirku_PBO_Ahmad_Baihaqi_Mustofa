import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/katalog_service.dart';
import 'katalog_screen.dart';
import 'keranjang_screen.dart';
import 'riwayat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final KatalogService _katalogService;
  final Keranjang _keranjang = Keranjang();

  int _tabTerpilih = 0;
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _katalogService = KatalogService();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      await _katalogService.muatDariDatabase();
    } catch (error) {
      _error = error.toString();
    } finally {
      if (mounted) {
        setState(() => _memuat = false);
      }
    }
  }

  @override
  void dispose() {
    _katalogService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('KasirKu Mini')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                const Text('Data aplikasi gagal dimuat.'),
                const SizedBox(height: 8),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _muatData,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final layar = [
      KatalogScreen(
        katalogService: _katalogService,
        keranjang: _keranjang,
        onKeranjangBerubah: () => setState(() {}),
      ),
      KeranjangScreen(
        katalogService: _katalogService,
        keranjang: _keranjang,
        onCheckoutBerhasil: (_) {
          setState(() => _tabTerpilih = 2);
        },
      ),
      RiwayatScreen(katalogService: _katalogService),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabTerpilih,
        children: layar,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabTerpilih,
        onDestinationSelected: (index) {
          setState(() => _tabTerpilih = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
        ],
      ),
    );
  }
}
