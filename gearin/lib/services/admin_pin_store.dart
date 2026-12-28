import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class AdminPinStore {
  Future<bool> hasPin();
  Future<void> savePin(String pin);
  Future<bool> verifyPin(String pin);
}

class SecureAdminPinStore implements AdminPinStore {
  SecureAdminPinStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _pinKey = 'gearin.admin.pin';
  final FlutterSecureStorage _storage;

  @override
  Future<bool> hasPin() async => await _storage.read(key: _pinKey) != null;

  @override
  Future<void> savePin(String pin) => _storage.write(key: _pinKey, value: pin);

  @override
  Future<bool> verifyPin(String pin) async =>
      await _storage.read(key: _pinKey) == pin;
}
