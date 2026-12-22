import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qarzdorlar/features/reports/reports_screen.dart';

import '../../fixtures.dart';
import '../../helpers.dart';

void main() {
  test('periodRange today/week/month', () {
    final now = DateTime(2026, 12, 22, 15, 30);
    final today = periodRange(ReportPeriod.today, now);
    expect(today.$1, DateTime(2026, 12, 22));
    expect(today.$2, DateTime(2026, 12, 23));
    final week = periodRange(ReportPeriod.week, now);
    expect(week.$1, DateTime(2026, 12, 16));
    expect(week.$2, DateTime(2026, 12, 23));
    final month = periodRange(ReportPeriod.month, now);
    expect(month.$1, DateTime(2026, 12, 1));
    expect(month.$2, DateTime(2026, 12, 23));
  });

  testWidgets('period chips change totals', (tester) async {
    final f = await Fixture.create();
    final id = await f.addDebtor('Aziz', balance: 300);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 0, 1);
    Future<void> entry(int amount, DateTime date) =>
        f.db.collection('stores/s1/debtors/$id/entries').add({
          'storeId': 's1',
          'debtorId': id,
          'type': 'debt',
          'amount': amount,
          'date': date,
          'createdBy': 'u1',
          'createdByName': 'Ali',
        });
    await entry(100, today);
    await entry(200, today.subtract(const Duration(days: 3)));

    await pumpLocalized(tester, const ReportsScreen(), overrides: f.overrides);
    await tester.tap(find.byKey(const Key('periodToday')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lentValue')), findsOneWidget);
    expect(
        tester.widget<Text>(find.byKey(const Key('lentValue'))).data, "100 so'm");

    await tester.tap(find.byKey(const Key('periodWeek')));
    await tester.pumpAndSettle();
    expect(
        tester.widget<Text>(find.byKey(const Key('lentValue'))).data, "300 so'm");
    expect(tester.widget<Text>(find.byKey(const Key('outstandingValue'))).data,
        "300 so'm");
  });

  testWidgets('reopening reports shows entries added meanwhile',
      (tester) async {
    final f = await Fixture.create();
    final id = await f.addDebtor('Aziz');
    final show = ValueNotifier(true);
    await pumpLocalized(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: show,
          builder: (_, v, _) => v ? const ReportsScreen() : const SizedBox(),
        ),
        overrides: f.overrides);
    expect(tester.widget<Text>(find.byKey(const Key('lentValue'))).data,
        "0 so'm");

    show.value = false;
    await tester.pumpAndSettle();
    await f.db.collection('stores/s1/debtors/$id/entries').add({
      'storeId': 's1',
      'debtorId': id,
      'type': 'debt',
      'amount': 700,
      'date': DateTime.now(),
      'createdBy': 'u1',
      'createdByName': 'Ali',
    });
    show.value = true;
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('lentValue'))).data,
        "700 so'm");
  });
}
