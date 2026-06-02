// lib/core/services/secure_storage_service.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

class SecureStorageService {
  final _storage = const FlutterSecureStorage();
  static const _pinKey = 'user_pin';
  static const _biometricKey = 'biometric_enabled';
  static const _biometricPromptedKey = 'biometric_prompted';

  Future<void> setPin(String pin) async {
    await _storage.write(key: _pinKey, value: pin);
  }

  Future<String?> getPin() async {
    return await _storage.read(key: _pinKey);
  }

  Future<bool> hasPin() async {
    final pin = await getPin();
    return pin != null && pin.isNotEmpty;
  }

  Future<void> deletePin() async {
    await _storage.delete(key: _pinKey);
    await _storage.delete(key: _biometricKey);
    await _storage.delete(key: _biometricPromptedKey);
  }

  Future<bool> verifyPin(String pin) async {
    final storedPin = await getPin();
    return storedPin == pin;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: _biometricKey, value: enabled ? '1' : '0');
  }

  Future<bool> isBiometricEnabled() async {
    return await _storage.read(key: _biometricKey) == '1';
  }

  Future<void> setBiometricPrompted(bool prompted) async {
    await _storage.write(key: _biometricPromptedKey, value: prompted ? '1' : '0');
  }

  Future<bool> wasBiometricPrompted() async {
    return await _storage.read(key: _biometricPromptedKey) == '1';
  }
}