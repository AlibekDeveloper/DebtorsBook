import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/core/app_environment.dart';

void main() {
  test('only the prod flavor uses the production project', () {
    expect(environmentFor('prod'), AppEnvironment.prod);
  });

  test('demo, unknown and missing flavors never reach production', () {
    expect(environmentFor('demo'), AppEnvironment.demo);
    expect(environmentFor('Prod '), AppEnvironment.demo);
    expect(environmentFor(null), AppEnvironment.demo);
  });
}
