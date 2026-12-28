import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gear_product.dart';
import '../providers/admin_auth_provider.dart';
import '../providers/gear_provider.dart';
import '../widgets/admin_required_view.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  final GearProduct? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  String? _category;

  static const _categories = [
    'Toolkit',
    'Power Tools',
    'Mesin',
    'Alat Ukur',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _priceController = TextEditingController(
      text: product?.pricePerDay.toString() ?? '',
    );
    _stockController = TextEditingController(
      text: product?.totalStock.toString() ?? '',
    );
    _category = product?.category ?? _categories.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AdminAuthProvider>().isAuthenticated) {
      return const AdminRequiredView(title: 'Kelola alat');
    }
    final gear = context.watch<GearProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Tambah alat' : 'Ubah alat'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama alat',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama alat wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _category = value),
              validator: (value) =>
                  value == null ? 'Pilih kategori alat.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 4,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Deskripsi wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Harga sewa per hari (Rp)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                final amount = int.tryParse(value ?? '');
                return amount == null || amount <= 0
                    ? 'Masukkan harga lebih dari 0.'
                    : null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _stockController,
              decoration: const InputDecoration(
                labelText: 'Jumlah stok',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                final stock = int.tryParse(value ?? '');
                return stock == null || stock < 0
                    ? 'Masukkan stok 0 atau lebih.'
                    : null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: gear.isBusy ? null : _save,
              icon: gear.isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(gear.isBusy ? 'Menyimpan...' : 'Simpan alat'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!context.read<AdminAuthProvider>().isAuthenticated) return;
    if (!_formKey.currentState!.validate()) return;
    final product = GearProduct(
      id: widget.product?.id,
      name: _nameController.text.trim(),
      category: _category!,
      description: _descriptionController.text.trim(),
      pricePerDay: int.parse(_priceController.text),
      totalStock: int.parse(_stockController.text),
    );
    try {
      await context.read<GearProvider>().saveProduct(product);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}
