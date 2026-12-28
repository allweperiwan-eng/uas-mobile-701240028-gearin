import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/rental_record.dart';
import '../providers/admin_auth_provider.dart';
import '../providers/gear_provider.dart';
import '../utils/formatters.dart';
import '../widgets/admin_required_view.dart';

class RentalHistoryScreen extends StatelessWidget {
  const RentalHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AdminAuthProvider>().isAuthenticated) {
      return const AdminRequiredView(title: 'Peminjaman');
    }
    return Consumer<GearProvider>(
      builder: (context, gear, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Peminjaman'),
            actions: [
              IconButton(
                tooltip: 'Muat ulang riwayat',
                onPressed: gear.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: _buildBody(context, gear),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, GearProvider gear) {
    if (gear.isLoading && gear.rentals.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (gear.errorMessage != null && gear.rentals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(gear.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: gear.load,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (gear.rentals.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.assignment_outlined,
                size: 44,
                color: Color(0xFF858B82),
              ),
              SizedBox(height: 12),
              Text(
                'Belum ada peminjaman.',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 4),
              Text('Peminjaman alat akan muncul di halaman ini.'),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: gear.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: gear.rentals.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final rental = gear.rentals[index];
          return _RentalCard(
            rental: rental,
            onReturn: rental.isReturned
                ? null
                : () => _confirmReturn(context, gear, rental),
          );
        },
      ),
    );
  }

  Future<void> _confirmReturn(
    BuildContext context,
    GearProvider gear,
    RentalRecord rental,
  ) async {
    final auth = context.read<AdminAuthProvider>();
    if (!auth.isAuthenticated) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi pengembalian'),
        content: Text(
          '${rental.productName} dari ${rental.renterName} sudah dikembalikan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Belum'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sudah dikembalikan'),
          ),
        ],
      ),
    );
    if (confirmed != true || rental.id == null || !auth.isAuthenticated) {
      return;
    }
    try {
      await gear.markReturned(rental.id!);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}

class _RentalCard extends StatelessWidget {
  const _RentalCard({required this.rental, required this.onReturn});

  final RentalRecord rental;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    final isLate =
        !rental.isReturned && rental.dueDate.isBefore(DateTime.now());
    final status = rental.isReturned
        ? 'Dikembalikan'
        : isLate
        ? 'Terlambat'
        : 'Dipinjam';
    final statusColor = rental.isReturned
        ? const Color(0xFF3D773D)
        : isLate
        ? const Color(0xFFB05B3C)
        : const Color(0xFF52657A);

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5E8E0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    rental.productName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Peminjam: ${rental.renterName} · ${rental.quantity} unit'),
            const SizedBox(height: 4),
            Text(
              'Mulai ${formatDate(rental.startDate)} · Kembali ${formatDate(rental.dueDate)}',
            ),
            if (onReturn != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onReturn,
                  icon: const Icon(Icons.assignment_return_outlined),
                  label: const Text('Tandai dikembalikan'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
