import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gear_product.dart';
import '../providers/gear_provider.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _category = 'Semua';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GearProvider>(
      builder: (context, gear, child) {
        final categories = [
          'Semua',
          ...gear.products.map((item) => item.category).toSet(),
        ];
        final visibleProducts = gear.products.where((product) {
          final matchesCategory =
              _category == 'Semua' || product.category == _category;
          final query = _query.toLowerCase();
          final matchesQuery =
              product.name.toLowerCase().contains(query) ||
              product.category.toLowerCase().contains(query);
          return matchesCategory && matchesQuery;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'GEARIN',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            actions: [
              IconButton(
                tooltip: 'Muat ulang katalog',
                onPressed: gear.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const ProductFormScreen(),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Tambah alat'),
          ),
          body: _buildBody(gear, categories, visibleProducts),
        );
      },
    );
  }

  Widget _buildBody(
    GearProvider gear,
    List<String> categories,
    List<GearProduct> visibleProducts,
  ) {
    if (gear.isLoading && gear.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (gear.errorMessage != null && gear.products.isEmpty) {
      return _ErrorState(message: gear.errorMessage!, onRetry: gear.load);
    }

    return Column(
      children: [
        const _CatalogBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'Cari nama atau kategori alat',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              return ChoiceChip(
                label: Text(category),
                selected: category == _category,
                showCheckmark: false,
                selectedColor: const Color(0xFFC9EF55),
                onSelected: (_) => setState(() => _category = category),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Katalog alat',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              Text('${visibleProducts.length} alat'),
            ],
          ),
        ),
        if (gear.errorMessage != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              gear.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        Expanded(
          child: visibleProducts.isEmpty
              ? const _EmptyState()
              : RefreshIndicator(
                  onRefresh: gear.load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                    itemCount: visibleProducts.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final product = visibleProducts[index];
                      return ProductCard(
                        product: product,
                        availableStock: gear.availableStock(product),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _CatalogBanner extends StatelessWidget {
  const _CatalogBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF202923),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ONE STOP FOR YOUR GEAR',
            style: TextStyle(
              color: Color(0xFFC9EF55),
              fontWeight: FontWeight.w800,
              fontSize: 10,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Butuh alat? Sewa di GEARIN.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Pilih alat, catat peminjaman, pantau pengembaliannya.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 42,
              color: Color(0xFF858B82),
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada alat di katalog.',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text('Tambahkan alat pertama untuk mulai mengelola inventaris.'),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42, color: Color(0xFFB05B3C)),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
