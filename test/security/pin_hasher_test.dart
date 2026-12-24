import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/core/security/pin_hasher.dart';

void main() {
  group('PinHasher', () {
    test('hash deterministik dengan salt sama', () {
      const salt = 'abc123';
      final h1 = PinHasher.hash('123456', salt);
      final h2 = PinHasher.hash('123456', salt);
      expect(h1, h2);
    });

    test('salt berbeda → hash berbeda', () {
      final h1 = PinHasher.hash('123456', 'saltA');
      final h2 = PinHasher.hash('123456', 'saltB');
      expect(h1, isNot(h2));
    });

    test('verify benar dengan PIN cocok', () {
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hash('123456', salt);
      expect(PinHasher.verify('123456', salt, hash), true);
    });

    test('verify salah dengan PIN beda', () {
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hash('123456', salt);
      expect(PinHasher.verify('654321', salt, hash), false);
    });
  });
}