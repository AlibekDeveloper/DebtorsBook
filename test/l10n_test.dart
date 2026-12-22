import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<String> keys(String file) {
  final map = jsonDecode(File('lib/l10n/$file').readAsStringSync())
      as Map<String, dynamic>;
  return map.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  final uz = keys('app_uz.arb');
  for (final other in ['app_uz_Cyrl.arb', 'app_ru.arb']) {
    test('$other has every key of app_uz.arb', () {
      expect(uz.difference(keys(other)), isEmpty);
    });
    test('$other has no extra keys', () {
      expect(keys(other).difference(uz), isEmpty);
    });
  }
}
