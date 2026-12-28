import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gear_product.dart';
import '../providers/admin_auth_provider.dart';
import '../providers/gear_provider.dart';
import '../utils/formatters.dart';
import 'product_form_screen.dart';
import 'rental_form_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final GearProduct product;

  @override
  Widget build(BuildContext context) {
    return Consumer<GearProvider>(
      builder: (context, gear, child) {
        final isAdmin = context.watch<AdminAuthProvider>().isAuthenticated;
        final currentProduct = gear.products.firstWhere(
          (item) => item.id == product.id,
          orElse: () => product,
        );
        final availableStock = gear.availableStock(currentProduct);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail alat'),
            actions: isAdmin
                ? [
                    IconButton(
                      tooltip: 'Ubah alat',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ProductFormScreen(product: currentProduct),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Hapus alat',
                      onPressed: () =>
                          _confirmDelete(context, gear, currentProduct),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ]
                : null,
          ),
          bottomNavigationBar: isAdmin
              ? SafeArea(
                  minimum: const EdgeInsets.all(20),
                  child: FilledButton.icon(
                    onPressed: availableStock == 0
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => RentalFormScreen(
                                product: currentProduct,
                                availableStock: availableStock,
                              ),
                            ),
                          ),
                    icon: const Icon(Icons.assignment_outlined),
                    label: Text(
                      availableStock > 0
                          ? 'Catat peminjaman'
                          : 'Stok sedang habis',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              Container(
                height: 190,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EED8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.handyman_outlined,
                  size: 78,
                  color: const Color(0xFF35452B),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                currentProduct.category.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFF70776E),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                currentProduct.name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                currentProduct.description,
                style: const TextStyle(color: Color(0xFF626A60), height: 1.5),
              ),
              const SizedBox(height: 22),
              _DetailRow(
                label: 'Harga sewa',
                value: '${formatRupiah(currentProduct.pricePerDay)} / hari',
              ),
              _DetailRow(
                label: 'Stok tersedia',
                value: '$availableStock dari ${currentProduct.totalStock} unit',
              ),
              _DetailRow(
                label: 'Sedang dipinjam',
                value: '${currentProduct.totalStock - availableStock} unit',
              ),
              if (gear.errorMessage != null) ...[
                const SizedBox(height: 14),
                Text(
                  gear.errorMessage!,
                  style: const TextStyle(color: Color(0xFFB05B3C)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    GearProvider gear,
    GearProduct product,
  ) async {
    final auth = context.read<AdminAuthProvider>();
    if (!auth.isAuthenticated) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus alat?'),
        content: Text('Data ${product.name} akan dihapus dari katalog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || product.id == null || !auth.isAuthenticated) {
      return;
    }
    try {
      await gear.deleteProduct(product.id!);
      if (context.mounted) Navigator.pop(context);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF70776E)),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
