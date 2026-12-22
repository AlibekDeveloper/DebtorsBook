import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qarzdorlar/features/debtors/debtors_screen.dart';

import '../../fixtures.dart';
import '../../helpers.dart';

void main() {
  testWidgets('shows total and debtors sorted by amount', (tester) async {
    final f = await Fixture.create();
    await f.addDebtor('Aziz', balance: 500000);
    await f.addDebtor('Bobur', balance: 1500000);
    await f.addDebtor('Dilnoza');
    await pumpLocalized(tester, const DebtorsScreen(), overrides: f.overrides);

    expect(find.text("2 000 000 so'm"), findsOneWidget);
    final aziz = tester.getTopLeft(find.text('Aziz')).dy;
    final bobur = tester.getTopLeft(find.text('Bobur')).dy;
    expect(bobur < aziz, isTrue);
  });

  testWidgets('search filters by name', (tester) async {
    final f = await Fixture.create();
    await f.addDebtor('Aziz', balance: 1);
    await f.addDebtor('Bobur', balance: 1);
    await pumpLocalized(tester, const DebtorsScreen(), overrides: f.overrides);

    await tester.enterText(find.byKey(const Key('searchField')), 'bob');
    await tester.pumpAndSettle();
    expect(find.text('Aziz'), findsNothing);
    expect(find.text('Bobur'), findsOneWidget);
  });

  testWidgets('only-with-debt filter hides zero balances', (tester) async {
    final f = await Fixture.create();
    await f.addDebtor('Aziz', balance: 100);
    await f.addDebtor('Dilnoza');
    await pumpLocalized(tester, const DebtorsScreen(), overrides: f.overrides);
    expect(find.text('Dilnoza'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onlyWithDebtChip')));
    await tester.pumpAndSettle();
    expect(find.text('Dilnoza'), findsNothing);
    expect(find.text('Aziz'), findsOneWidget);
  });

  testWidgets('empty store shows placeholder', (tester) async {
    final f = await Fixture.create();
    await pumpLocalized(tester, const DebtorsScreen(), overrides: f.overrides);
    expect(find.text('Hozircha qarzdorlar yoʻq'), findsOneWidget);
  });
}
