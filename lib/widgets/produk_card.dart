import 'package:flutter/material.dart';

import '../models/models.dart';
import '../utils/formatters.dart';

class ProdukCard extends StatelessWidget {
  const ProdukCard({
    required this.produk,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Produk produk;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    child: Icon(
                      produk is ProdukMakanan
                          ? Icons.restaurant
                          : Icons.local_drink,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Ubah produk'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Hapus produk'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                produk.nama,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                produk.kategori,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              Text(
                formatRupiah(produk.harga),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Stok: ${produk.stok}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Icon(
                    produk.tersedia ? Icons.check_circle : Icons.cancel,
                    size: 16,
                    color: produk.tersedia ? Colors.green : Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
