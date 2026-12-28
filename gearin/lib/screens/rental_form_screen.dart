import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gear_product.dart';
import '../providers/admin_auth_provider.dart';
import '../providers/gear_provider.dart';
import '../utils/formatters.dart';
import '../widgets/admin_required_view.dart';

class RentalFormScreen extends StatefulWidget {
  const RentalFormScreen({
    super.key,
    required this.product,
    required this.availableStock,
  });

  final GearProduct product;
  final int availableStock;

  @override
  State<RentalFormScreen> createState() => _RentalFormScreenState();
}

class _RentalFormScreenState extends State<RentalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _renterController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _daysController = TextEditingController(text: '1');

  @override
  void dispose() {
    _renterController.dispose();
    _quantityController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AdminAuthProvider>().isAuthenticated) {
      return const AdminRequiredView(title: 'Catat peminjaman');
    }
    final gear = context.watch<GearProvider>();
    final currentStock = gear.availableStock(widget.product);
    return Scaffold(
      appBar: AppBar(title: const Text('Catat peminjaman')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.handyman_outlined),
                title: Text(widget.product.name),
                subtitle: Text(
                  '$currentStock unit tersedia · ${formatRupiah(widget.product.pricePerDay)} / hari',
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _renterController,
              decoration: const InputDecoration(
                labelText: 'Nama peminjam',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama peminjam wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: 'Jumlah unit',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) => setState(() {}),
              validator: (value) {
                final quantity = int.tryParse(value ?? '');
                if (quantity == null || quantity < 1) {
                  return 'Jumlah minimal 1 unit.';
                }
                if (quantity > currentStock) {
                  return 'Stok yang tersedia hanya $currentStock unit.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _daysController,
              decoration: const InputDecoration(
                labelText: 'Lama sewa (hari)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) => setState(() {}),
              validator: (value) {
                final days = int.tryParse(value ?? '');
                return days == null || days < 1
                    ? 'Lama sewa minimal 1 hari.'
                    : null;
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Total biaya: ${formatRupiah(widget.product.pricePerDay * (int.tryParse(_quantityController.text) ?? 0) * (int.tryParse(_daysController.text) ?? 0))}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: gear.isBusy || currentStock == 0 ? null : _submit,
              icon: gear.isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(gear.isBusy ? 'Menyimpan...' : 'Simpan peminjaman'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!context.read<AdminAuthProvider>().isAuthenticated) return;
    if (!_formKey.currentState!.validate()) return;
    try {
      await context.read<GearProvider>().createRental(
        product: widget.product,
        renterName: _renterController.text.trim(),
        quantity: int.parse(_quantityController.text),
        days: int.parse(_daysController.text),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}
