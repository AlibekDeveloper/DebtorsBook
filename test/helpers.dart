import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qarzdorlar/core/locale_controller.dart';

/// Pumps [child] inside a localized MaterialApp and ProviderScope.
Future<void> pumpLocalized(
  WidgetTester tester,
  Widget child, {
  List overrides = const [],
  Locale locale = const Locale('uz'),
}) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [...overrides],
    child: MaterialApp(
      locale: locale,
      // The ink_sparkle shader is compiled only for Vulkan on this host,
      // which the test renderer cannot load; ripples avoid it.
      theme: ThemeData(splashFactory: InkRipple.splashFactory),
      supportedLocales: appLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: child,
    ),
  ));
  await tester.pumpAndSettle();
}
