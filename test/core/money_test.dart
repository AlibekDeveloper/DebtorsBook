import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/core/money.dart';

void main() {
  group('formatSum', () {
    test('groups thousands with spaces and adds so\'m', () {
      expect(formatSum(1250000), "1 250 000 so'm");
    });
    test('zero', () {
      expect(formatSum(0), "0 so'm");
    });
    test('negative keeps minus sign', () {
      expect(formatSum(-50000), "-50 000 so'm");
    });
  });

  group('formatAmount', () {
    test('no currency suffix', () {
      expect(formatAmount(1250000), '1 250 000');
      expect(formatAmount(999), '999');
    });
  });

  group('parseAmount', () {
    test('accepts spaces as separators', () {
      expect(parseAmount('1 200 000'), 1200000);
    });
    test('accepts commas and dots as separators', () {
      expect(parseAmount('1,200,000'), 1200000);
      expect(parseAmount('1.200.000'), 1200000);
    });
    test('leading zeros', () {
      expect(parseAmount('007'), 7);
    });
    test('empty is null', () {
      expect(parseAmount(''), isNull);
      expect(parseAmount('   '), isNull);
    });
    test('zero is null', () {
      expect(parseAmount('0'), isNull);
    });
    test('non-digit is null', () {
      expect(parseAmount('12a'), isNull);
      expect(parseAmount('-5'), isNull);
    });
  });
}
