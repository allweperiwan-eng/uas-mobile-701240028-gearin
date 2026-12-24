import 'package:flutter/material.dart';

import '../models/gear_product.dart';
import '../utils/formatters.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.availableStock,
    required this.onTap,
  });

  final GearProduct product;
  final int availableStock;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inStock = availableStock > 0;
    final statusColor = inStock
        ? const Color(0xFF3D773D)
        : const Color(0xFFB05B3C);

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5E8E0)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE8EED8),
          child: Icon(
            _categoryIcon(product.category),
            color: const Color(0xFF35452B),
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${product.category} · $availableStock/${product.totalStock} tersedia\n'
          '${formatRupiah(product.pricePerDay)} / hari',
          style: TextStyle(color: statusColor),
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

IconData _categoryIcon(String category) {
  return switch (category) {
    'Toolkit' => Icons.handyman_outlined,
    'Power Tools' => Icons.electric_bolt_outlined,
    'Mesin' => Icons.settings_outlined,
    'Alat Ukur' => Icons.straighten_outlined,
    _ => Icons.build_outlined,
  };
}
