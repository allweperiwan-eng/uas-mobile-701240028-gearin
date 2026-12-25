import 'package:flutter/foundation.dart';

import '../models/gear_product.dart';
import '../models/rental_record.dart';
import '../services/gear_repository.dart';

class GearProvider extends ChangeNotifier {
  GearProvider({GearRepository? repository})
    : _repository = repository ?? SqliteGearRepository();

  final GearRepository _repository;
  List<GearProduct> _products = [];
  List<RentalRecord> _rentals = [];
  bool _isLoading = true;
  bool _isBusy = false;
  String? _errorMessage;

  List<GearProduct> get products => List.unmodifiable(_products);
  List<RentalRecord> get rentals => List.unmodifiable(_rentals);
  bool get isLoading => _isLoading;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _loadData();
      _isLoading = false;
    } catch (error) {
      _isLoading = false;
      _errorMessage = 'Data gagal dimuat. Periksa penyimpanan lalu coba lagi.';
    }
    notifyListeners();
  }

  // Stok tersedia = total stok dikurangi yang masih dipinjam
  int availableStock(GearProduct product) {
    final rented = _rentals
        .where((rental) => rental.productId == product.id && !rental.isReturned)
        .fold<int>(0, (total, rental) => total + rental.quantity);
    return product.totalStock - rented;
  }

  Future<void> saveProduct(GearProduct product) async {
    await _runAction(() async {
      await _repository.saveProduct(product);
      await _loadData();
    });
  }

  Future<void> deleteProduct(int id) async {
    await _runAction(() async {
      await _repository.deleteProduct(id);
      await _loadData();
    });
  }

  Future<void> createRental({
    required GearProduct product,
    required String renterName,
    required int quantity,
    required int days,
  }) async {
    await _runAction(() async {
      await _repository.createRental(
        product: product,
        renterName: renterName,
        quantity: quantity,
        days: days,
      );
      await _loadData();
    });
  }

  Future<void> markReturned(int rentalId) async {
    await _runAction(() async {
      await _repository.markReturned(rentalId);
      await _loadData();
    });
  }

  Future<void> _runAction(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
    } catch (error) {
      _errorMessage = error is StateError
          ? error.message.toString()
          : 'Perubahan gagal disimpan. Coba lagi.';
      rethrow;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> _loadData() async {
    final result = await Future.wait([
      _repository.getProducts(),
      _repository.getRentals(),
    ]);
    _products = result[0] as List<GearProduct>;
    _rentals = result[1] as List<RentalRecord>;
  }
}
