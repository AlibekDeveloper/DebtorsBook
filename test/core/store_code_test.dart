import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/core/store_code.dart';

void main() {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  test('generated code has 6 chars from the alphabet', () {
    final random = Random(42);
    for (var i = 0; i < 200; i++) {
      final code = generateStoreCode(random);
      expect(code.length, 6);
      for (final ch in code.split('')) {
        expect(alphabet.contains(ch), isTrue, reason: 'bad char $ch in $code');
      }
      expect(isValidStoreCode(code), isTrue);
    }
  });

  test('isValidStoreCode rejects wrong length and ambiguous chars', () {
    expect(isValidStoreCode('abc'), isFalse);
    expect(isValidStoreCode('ABCDE0'), isFalse);
    expect(isValidStoreCode('ABCDE1'), isFalse);
    expect(isValidStoreCode('ABCDEFG'), isFalse);
  });

  test('normalizeStoreCode trims and uppercases', () {
    expect(normalizeStoreCode(' ab3k9z '), 'AB3K9Z');
  });
}
