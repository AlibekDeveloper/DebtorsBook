import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qarzdorlar/core/locale_controller.dart';
import 'package:qarzdorlar/l10n/app_localizations.dart';

void main() {
  final cases = {
    'uz': 'Qarzdorlar',
    'uz_Cyrl': 'Қарздорлар',
    'ru': 'Qarzdorlar',
  };

  cases.forEach((tag, title) {
    testWidgets('app title in $tag', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: localeFromTag(tag),
        supportedLocales: appLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Builder(
          builder: (context) => Text(AppLocalizations.of(context).appTitle),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
    });
  });

  test('localeFromTag and localeTag round-trip', () {
    for (final tag in ['uz', 'uz_Cyrl', 'ru']) {
      expect(localeTag(localeFromTag(tag)), tag);
    }
    expect(localeTag(localeFromTag('xx')), 'uz');
  });
}
