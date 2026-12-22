import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qarzdorlar/features/settings/settings_screen.dart';

import '../../fixtures.dart';
import '../../helpers.dart';

void main() {
  testWidgets('shows store code and copies it', (tester) async {
    final f = await Fixture.create();
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    await pumpLocalized(tester, const SettingsScreen(), overrides: f.overrides);

    expect(find.text('ABC234'), findsOneWidget);
    await tester.tap(find.byKey(const Key('copyCodeButton')));
    await tester.pumpAndSettle();
    expect(copied, 'ABC234');
    expect(find.text('Kod nusxalandi'), findsOneWidget);
  });

  testWidgets('lists store members', (tester) async {
    final f = await Fixture.create();
    await f.db.doc('stores/s1/members/u2').set({'name': 'Vali', 'email': 'v@x.uz'});
    await pumpLocalized(tester, const SettingsScreen(), overrides: f.overrides);
    await tester.scrollUntilVisible(find.text('Vali'), 100,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Vali'), findsOneWidget);
  });

  testWidgets('choosing Russian saves locale to user doc', (tester) async {
    final f = await Fixture.create();
    await pumpLocalized(tester, const SettingsScreen(), overrides: f.overrides);
    await tester.tap(find.byKey(const Key('languageTile')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский').last);
    await tester.pumpAndSettle();
    final user = await f.db.doc('users/u1').get();
    expect(user.data()!['locale'], 'ru');
  });

  testWidgets('saving reminder template stores it', (tester) async {
    final f = await Fixture.create();
    await pumpLocalized(tester, const SettingsScreen(), overrides: f.overrides);
    await tester.scrollUntilVisible(
        find.byKey(const Key('reminderTemplateField')), 100,
        scrollable: find.byType(Scrollable).first);
    await tester.enterText(
        find.byKey(const Key('reminderTemplateField')), 'Salom [ism]');
    await tester.tap(find.byKey(const Key('saveTemplateButton')));
    await tester.pumpAndSettle();
    final store = await f.db.doc('stores/s1').get();
    expect(store.data()!['reminderTemplate'], 'Salom [ism]');
  });
}
