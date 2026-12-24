import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Utilitas hashing PIN.
///
/// Alur keamanan:
/// 1. Saat user set PIN: generate salt acak -> hash = SHA-256(salt:pin) -> simpan keduanya
/// 2. Saat user unlock: ambil salt dari DB -> recompute hash -> compare
class PinHasher {
  PinHasher._();

  /// Panjang salt dalam byte (base64 -> ~24 char).
  static const int _saltLength = 16;

  /// Generate salt kriptografis acak.
  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  /// Hash PIN dengan salt.
  static String hash(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  /// Verifikasi PIN dengan constant-time comparison.
  static bool verify(String pin, String salt, String expectedHash) {
    final actualHash = hash(pin, salt);
    if (actualHash.length != expectedHash.length) return false;

    var result = 0;
    for (var i = 0; i < actualHash.length; i++) {
      result |= actualHash.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return result == 0;
  }
}