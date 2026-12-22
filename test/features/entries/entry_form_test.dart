import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qarzdorlar/data/models.dart';
import 'package:qarzdorlar/features/debtors/debtor_screen.dart';
import 'package:qarzdorlar/features/entries/entry_form_screen.dart';

import '../../fixtures.dart';
import '../../helpers.dart';

void main() {
  Future<int> balanceOf(Fixture f, String id) async =>
      ((await f.db.doc('stores/s1/debtors/$id').get()).data()!['balance']
              as num)
          .toInt();

  testWidgets('rejects empty and zero amounts', (tester) async {
    final f = await Fixture.create();
    final id = await f.addDebtor('Aziz');
    await pumpLocalized(
        tester, EntryFormScreen(debtorId: id, type: EntryType.debt),
        overrides: f.overrides);

    await tester.tap(find.byKey(const Key('saveEntryButton')));
    await tester.pumpAndSettle();
    expect(find.text('Summani toʻgʻri kiriting'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('amountField')), '0');
    await tester.tap(find.byKey(const Key('saveEntryButton')));
    await tester.pumpAndSettle();
    expect(find.text('Summani toʻgʻri kiriting'), findsOneWidget);
    expect(await balanceOf(f, id), 0);
  });

  testWidgets('saves amount typed with spaces', (tester) async {
    final f = await Fixture.create();
    final id = await f.addDebtor('Aziz');
    await pumpLocalized(
        tester, EntryFormScreen(debtorId: id, type: EntryType.debt),
        overrides: f.overrides);

    await tester.enterText(find.byKey(const Key('amountField')), '1 200 000');
    await tester.enterText(find.byKey(const Key('noteField')), 'un, shakar');
    await tester.tap(find.byKey(const Key('saveEntryButton')));
    await tester.pumpAndSettle();

    expect(await balanceOf(f, id), 1200000);
    final entries =
        await f.db.collection('stores/s1/debtors/$id/entries').get();
    expect(entries.docs.single.data()['note'], 'un, shakar');
    expect(entries.docs.single.data()['createdByName'], 'Ali');
  });

  testWidgets('overpayment asks for confirmation then saves', (tester) async {
    final f = await Fixture.create();
    final id = await f.addDebtor('Aziz', balance: 100000);
    await pumpLocalized(
        tester, EntryFormScreen(debtorId: id, type: EntryType.payment),
        overrides: f.overrides);

    await tester.enterText(find.byKey(const Key('amountField')), '150000');
    await tester.tap(find.byKey(const Key('saveEntryButton')));
    await tester.pumpAndSettle();
    expect(find.text('Toʻlov qarzdan katta'), findsOneWidget);
    expect(await balanceOf(f, id), 100000);

    await tester.tap(find.text('Davom etish'));
    await tester.pumpAndSettle();
    expect(await balanceOf(f, id), -50000);
  });

  testWidgets('overpayment cancelled does not save', (tester) async {
    final f = await Fixture.create();
    final id = await f.addDebtor('Aziz', balance: 100);
    await pumpLocalized(
        tester, EntryFormScreen(debtorId: id, type: EntryType.payment),
        overrides: f.overrides);
    await tester.enterText(find.byKey(const Key('amountField')), '500');
    await tester.tap(find.byKey(const Key('saveEntryButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bekor qilish'));
    await tester.pumpAndSettle();
    expect(await balanceOf(f, id), 100);
  });

  testWidgets('debtor screen shows history author and negative balance',
      (tester) async {
    final f = await Fixture.create();
    final id = await f.addDebtor('Aziz', balance: -50000);
    await f.db.collection('stores/s1/debtors/$id/entries').add({
      'storeId': 's1',
      'debtorId': id,
      'type': 'payment',
      'amount': 50000,
      'note': 'naqd',
      'date': DateTime(2026, 12, 20),
      'createdBy': 'u1',
      'createdByName': 'Vali',
    });
    await pumpLocalized(tester, DebtorScreen(debtorId: id),
        overrides: f.overrides);

    expect(find.text("-50 000 so'm"), findsOneWidget);
    expect(find.text('Doʻkon xaridorga qarzdor'), findsOneWidget);
    expect(find.textContaining('Yozdi: Vali'), findsOneWidget);
    expect(find.textContaining('naqd'), findsOneWidget);
  });

  testWidgets('double tap on save records only one entry', (tester) async {
    final f = await Fixture.create();
    final id = await f.addDebtor('Aziz');
    await pumpLocalized(
        tester, EntryFormScreen(debtorId: id, type: EntryType.debt),
        overrides: f.overrides);
    await tester.enterText(find.byKey(const Key('amountField')), '1000');
    await tester.tap(find.byKey(const Key('saveEntryButton')));
    await tester.tap(find.byKey(const Key('saveEntryButton')));
    await tester.pumpAndSettle();
    final entries =
        await f.db.collection('stores/s1/debtors/$id/entries').get();
    expect(entries.docs.length, 1);
    expect(await balanceOf(f, id), 1000);
  });
}
