import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/core/phone.dart';

void main() {
  test('9-digit local number with spaces', () {
    expect(normalizePhone('90 123 45 67'), '+998901234567');
  });
  test('12 digits starting with 998', () {
    expect(normalizePhone('998901234567'), '+998901234567');
  });
  test('already international with punctuation', () {
    expect(normalizePhone('+998 (90) 123-45-67'), '+998901234567');
  });
  test('too short is null', () {
    expect(normalizePhone('123'), isNull);
  });
  test('empty is null', () {
    expect(normalizePhone(''), isNull);
  });
  test('letters are null', () {
    expect(normalizePhone('abc'), isNull);
  });
}
