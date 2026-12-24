import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wrapper aman untuk penyimpanan kunci/sesi di perangkat.
class SecureStorage {
  SecureStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _activeProfileIdKey = 'active_profile_id';
  static const _biometricPrefix = 'biometric_enabled_';

  Future<String?> readActiveProfileId() async {
    return _storage.read(key: _activeProfileIdKey);
  }

  Future<void> saveActiveProfileId(String profileId) async {
    await _storage.write(key: _activeProfileIdKey, value: profileId);
  }

  Future<void> clearActiveProfileId() async {
    await _storage.delete(key: _activeProfileIdKey);
  }

  Future<bool> isBiometricEnabled(String profileId) async {
    final value = await _storage.read(key: '$_biometricPrefix$profileId');
    return value == 'true';
  }

  Future<void> setBiometricEnabled(String profileId, bool enabled) async {
    await _storage.write(
      key: '$_biometricPrefix$profileId',
      value: enabled.toString(),
    );
  }
}

final secureStorageProvider = Provider<SecureStorage>((ref) {
  const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  return SecureStorage(storage);
});