import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/gear_product.dart';
import '../models/rental_record.dart';

abstract interface class GearRepository {
  Future<List<GearProduct>> getProducts();
  Future<List<RentalRecord>> getRentals();
  Future<int> saveProduct(GearProduct product);
  Future<void> deleteProduct(int id);
  Future<int> createRental({
    required GearProduct product,
    required String renterName,
    required int quantity,
    required int days,
  });
  Future<void> markReturned(int rentalId);
}

class SqliteGearRepository implements GearRepository {
  Future<Database>? _database;

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final databasePath = path.join(await getDatabasesPath(), 'gearin.db');
    return openDatabase(
      databasePath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            price_per_day INTEGER NOT NULL,
            total_stock INTEGER NOT NULL CHECK(total_stock >= 0)
          )
        ''');
        await database.execute('''
          CREATE TABLE rentals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_id INTEGER NOT NULL,
            product_name TEXT NOT NULL,
            renter_name TEXT NOT NULL,
            quantity INTEGER NOT NULL CHECK(quantity > 0),
            days INTEGER NOT NULL CHECK(days > 0),
            start_date TEXT NOT NULL,
            due_date TEXT NOT NULL,
            is_returned INTEGER NOT NULL DEFAULT 0
          )
        ''');
        final batch = database.batch();
        for (final product in _starterProducts) {
          batch.insert('products', product.toMap());
        }
        await batch.commit(noResult: true);
      },
    );
  }

  @override
  Future<List<GearProduct>> getProducts() async {
    final rows = await (await database).query(
      'products',
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(GearProduct.fromMap).toList();
  }

  @override
  Future<List<RentalRecord>> getRentals() async {
    final rows = await (await database).query(
      'rentals',
      orderBy: 'start_date DESC, id DESC',
    );
    return rows.map(RentalRecord.fromMap).toList();
  }

  @override
  Future<int> saveProduct(GearProduct product) async {
    final connection = await database;
    if (product.id == null) {
      return connection.insert('products', product.toMap());
    }
    await connection.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
    return product.id!;
  }

  // Alat yang masih dipinjam tidak boleh dihapus
  @override
  Future<void> deleteProduct(int id) async {
    final connection = await database;
    final activeRows = await connection.rawQuery(
      'SELECT COUNT(*) AS count FROM rentals WHERE product_id = ? AND is_returned = 0',
      [id],
    );
    if ((activeRows.first['count'] as int) > 0) {
      throw StateError('Alat masih dipinjam dan belum dapat dihapus.');
    }
    await connection.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> createRental({
    required GearProduct product,
    required String renterName,
    required int quantity,
    required int days,
  }) async {
    final connection = await database;
    return connection.transaction((transaction) async {
      final activeRows = await transaction.rawQuery(
        'SELECT COALESCE(SUM(quantity), 0) AS quantity FROM rentals WHERE product_id = ? AND is_returned = 0',
        [product.id],
      );
      final activeQuantity = activeRows.first['quantity'] as int;
      if (quantity > product.totalStock - activeQuantity) {
        throw StateError('Stok berubah. Jumlah yang tersedia tidak cukup.');
      }

      final startDate = DateTime.now();
      final rental = RentalRecord(
        productId: product.id!,
        productName: product.name,
        renterName: renterName,
        quantity: quantity,
        days: days,
        startDate: startDate,
        dueDate: startDate.add(Duration(days: days)),
        isReturned: false,
      );
      return transaction.insert('rentals', rental.toMap());
    });
  }

  @override
  Future<void> markReturned(int rentalId) async {
    await (await database).update(
      'rentals',
      {'is_returned': 1},
      where: 'id = ?',
      whereArgs: [rentalId],
    );
  }
}

const _starterProducts = [
  GearProduct(
    name: 'Toolkit Set Lengkap',
    category: 'Toolkit',
    description: 'Satu koper perkakas untuk servis ringan dan perbaikan rumah.',
    pricePerDay: 25000,
    totalStock: 4,
  ),
  GearProduct(
    name: 'Bor Listrik',
    category: 'Power Tools',
    description: 'Bor bertenaga untuk melubangi kayu, besi, dan tembok.',
    pricePerDay: 35000,
    totalStock: 3,
  ),
  GearProduct(
    name: 'Kompresor',
    category: 'Mesin',
    description: 'Kompresor 25 liter untuk mengecat dan membersihkan komponen.',
    pricePerDay: 75000,
    totalStock: 2,
  ),
  GearProduct(
    name: 'Mesin Las',
    category: 'Mesin',
    description: 'Mesin las inverter untuk pekerjaan rangka besi dan pagar.',
    pricePerDay: 100000,
    totalStock: 2,
  ),
  GearProduct(
    name: 'Genset',
    category: 'Mesin',
    description: 'Genset portable untuk acara kampus, komunitas, dan proyek.',
    pricePerDay: 150000,
    totalStock: 2,
  ),
  GearProduct(
    name: 'Gerinda Tangan',
    category: 'Power Tools',
    description: 'Untuk memotong besi dan menghaluskan sambungan las.',
    pricePerDay: 35000,
    totalStock: 2,
  ),
  GearProduct(
    name: 'Set Alat Ukur',
    category: 'Alat Ukur',
    description: 'Peralatan ukur untuk tugas teknik dan pekerjaan presisi.',
    pricePerDay: 15000,
    totalStock: 3,
  ),
];
