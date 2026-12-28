// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:gearin/main.dart';
import 'package:gearin/models/gear_product.dart';
import 'package:gearin/models/rental_record.dart';
import 'package:gearin/providers/admin_auth_provider.dart';
import 'package:gearin/providers/gear_provider.dart';
import 'package:gearin/services/admin_pin_store.dart';
import 'package:gearin/services/gear_repository.dart';

void main() {
  testWidgets('shows rental catalog and filters by category', (tester) async {
    final provider = await _createProvider();
    addTearDown(provider.dispose);
    await _pumpGearin(tester, provider);

    expect(find.text('GEARIN'), findsOneWidget);
    expect(find.text('Katalog alat'), findsOneWidget);
    expect(find.text('Toolkit Set Lengkap'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Mesin'));
    await tester.pumpAndSettle();

    expect(find.text('Kompresor'), findsOneWidget);
    expect(find.text('Toolkit Set Lengkap'), findsNothing);
  });

  testWidgets('guest can browse but needs admin PIN to manage gear', (
    tester,
  ) async {
    final provider = await _createProvider();
    final auth = await _createAuthProvider();
    addTearDown(provider.dispose);
    addTearDown(auth.dispose);
    await _pumpGearin(tester, provider, auth: auth);

    expect(find.text('Katalog alat'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('Peminjaman'), findsNothing);

    await tester.tap(find.text('Toolkit Set Lengkap'));
    await tester.pumpAndSettle();
    expect(find.text('Detail alat'), findsOneWidget);
    expect(find.byTooltip('Ubah alat'), findsNothing);
    expect(find.byTooltip('Hapus alat'), findsNothing);
    expect(find.text('Catat peminjaman'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Login admin'));
    await tester.pumpAndSettle();
    expect(find.text('Buat PIN admin'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), '123456');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Simpan PIN'));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Peminjaman'), findsOneWidget);
    expect(find.byTooltip('Keluar dari admin'), findsOneWidget);
  });

  testWidgets('admin login rejects an incorrect PIN', (tester) async {
    final provider = await _createProvider();
    final auth = await _createAuthProvider();
    await auth.setupPin('123456');
    auth.logout();
    addTearDown(provider.dispose);
    addTearDown(auth.dispose);
    await _pumpGearin(tester, provider, auth: auth);

    await tester.tap(find.byTooltip('Login admin'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '000000');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('PIN admin tidak sesuai.'), findsOneWidget);
    expect(find.text('Peminjaman'), findsNothing);
  });

  testWidgets('validates required fields on product form', (tester) async {
    final provider = await _createProvider();
    addTearDown(provider.dispose);
    await _pumpGearin(tester, provider);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan alat'));
    await tester.pumpAndSettle();

    expect(find.text('Nama alat wajib diisi.'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi.'), findsOneWidget);
  });

  testWidgets('creates, edits, and deletes an inventory item', (tester) async {
    final provider = await _createProvider();
    addTearDown(provider.dispose);
    await _pumpGearin(tester, provider);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Kunci Inggris');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Kunci untuk perbaikan umum.',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '20000');
    await tester.enterText(find.byType(TextFormField).at(3), '2');
    await tester.tap(find.text('Simpan alat'));
    await tester.pumpAndSettle();

    expect(
      provider.products.any((product) => product.name == 'Kunci Inggris'),
      isTrue,
    );
    await tester.drag(
      find.byWidgetPredicate(
        (widget) =>
            widget is ListView && widget.scrollDirection == Axis.vertical,
      ),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kunci Inggris'), findsOneWidget);
    await tester.tap(find.text('Kunci Inggris'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Kunci Inggris Besar',
    );
    await tester.tap(find.text('Simpan alat'));
    await tester.pumpAndSettle();

    expect(find.text('Kunci Inggris Besar'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Kunci Inggris Besar'), findsNothing);
  });

  testWidgets('creates and returns a rental', (tester) async {
    final provider = await _createProvider();
    addTearDown(provider.dispose);
    await _pumpGearin(tester, provider);

    await tester.tap(find.text('Toolkit Set Lengkap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catat peminjaman'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Budi');
    await tester.enterText(find.byType(TextFormField).at(1), '2');
    await tester.enterText(find.byType(TextFormField).at(2), '3');
    await tester.tap(find.text('Simpan peminjaman'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Peminjaman'));
    await tester.pumpAndSettle();

    expect(find.text('Toolkit Set Lengkap'), findsOneWidget);
    expect(find.textContaining('Budi'), findsOneWidget);
    expect(find.text('Dipinjam'), findsOneWidget);

    await tester.tap(find.text('Tandai dikembalikan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sudah dikembalikan'));
    await tester.pumpAndSettle();

    expect(find.text('Dikembalikan'), findsOneWidget);
  });
}

Future<GearProvider> _createProvider() async {
  final provider = GearProvider(repository: _FakeGearRepository());
  await provider.load();
  return provider;
}

Future<AdminAuthProvider> _createAuthProvider() async {
  final auth = AdminAuthProvider(pinStore: _FakeAdminPinStore());
  await auth.initialize();
  return auth;
}

Future<void> _pumpGearin(
  WidgetTester tester,
  GearProvider provider, {
  AdminAuthProvider? auth,
}) async {
  final adminAuth = auth ?? await _createAuthProvider();
  if (auth == null) await adminAuth.setupPin('123456');
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: provider),
        ChangeNotifierProvider.value(value: adminAuth),
      ],
      child: const GearinApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeAdminPinStore implements AdminPinStore {
  String? _pin;

  @override
  Future<bool> hasPin() async => _pin != null;

  @override
  Future<void> savePin(String pin) async {
    _pin = pin;
  }

  @override
  Future<bool> verifyPin(String pin) async => _pin == pin;
}

class _FakeGearRepository implements GearRepository {
  final List<GearProduct> _products = [
    const GearProduct(
      id: 1,
      name: 'Toolkit Set Lengkap',
      category: 'Toolkit',
      description: 'Perkakas servis umum.',
      pricePerDay: 25000,
      totalStock: 4,
    ),
    const GearProduct(
      id: 2,
      name: 'Kompresor',
      category: 'Mesin',
      description: 'Kompresor untuk kebutuhan bengkel.',
      pricePerDay: 75000,
      totalStock: 2,
    ),
  ];
  final List<RentalRecord> _rentals = [];
  int _nextProductId = 3;
  int _nextRentalId = 1;

  @override
  Future<List<GearProduct>> getProducts() async => List.of(_products);

  @override
  Future<List<RentalRecord>> getRentals() async => List.of(_rentals);

  @override
  Future<int> saveProduct(GearProduct product) async {
    if (product.id == null) {
      final id = _nextProductId++;
      _products.add(product.copyWith(id: id));
      return id;
    }
    final index = _products.indexWhere((item) => item.id == product.id);
    _products[index] = product;
    return product.id!;
  }

  @override
  Future<void> deleteProduct(int id) async {
    _products.removeWhere((product) => product.id == id);
  }

  @override
  Future<int> createRental({
    required GearProduct product,
    required String renterName,
    required int quantity,
    required int days,
  }) async {
    final id = _nextRentalId++;
    final startDate = DateTime.now();
    _rentals.add(
      RentalRecord(
        id: id,
        productId: product.id!,
        productName: product.name,
        renterName: renterName,
        quantity: quantity,
        days: days,
        startDate: startDate,
        dueDate: startDate.add(Duration(days: days)),
        isReturned: false,
      ),
    );
    return id;
  }

  @override
  Future<void> markReturned(int rentalId) async {
    final index = _rentals.indexWhere((rental) => rental.id == rentalId);
    final rental = _rentals[index];
    _rentals[index] = RentalRecord(
      id: rental.id,
      productId: rental.productId,
      productName: rental.productName,
      renterName: rental.renterName,
      quantity: rental.quantity,
      days: rental.days,
      startDate: rental.startDate,
      dueDate: rental.dueDate,
      isReturned: true,
    );
  }
}
