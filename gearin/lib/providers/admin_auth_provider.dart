import 'package:flutter/foundation.dart';

import '../services/admin_pin_store.dart';

class AdminAuthProvider extends ChangeNotifier {
  AdminAuthProvider({AdminPinStore? pinStore})
    : _pinStore = pinStore ?? SecureAdminPinStore();

  final AdminPinStore _pinStore;
  bool _isInitialized = false;
  bool _hasPin = false;
  bool _isAuthenticated = false;
  String? _errorMessage;

  bool get isInitialized => _isInitialized;
  bool get hasPin => _hasPin;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    try {
      _hasPin = await _pinStore.hasPin();
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Akses admin gagal dimuat: $error';
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setupPin(String pin) async {
    if (!_isInitialized) {
      throw StateError('Akses admin belum siap. Coba lagi.');
    }
    if (_hasPin) {
      throw StateError('PIN admin sudah dibuat.');
    }
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw ArgumentError.value(pin, 'pin', 'PIN harus terdiri dari 6 angka.');
    }

    await _pinStore.savePin(pin);
    _hasPin = true;
    _isAuthenticated = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login(String pin) async {
    if (!_isInitialized || !_hasPin) {
      throw StateError('PIN admin belum tersedia.');
    }
    if (!await _pinStore.verifyPin(pin)) return false;
    _isAuthenticated = true;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void logout() {
    if (!_isAuthenticated) return;
    _isAuthenticated = false;
    notifyListeners();
  }
}
