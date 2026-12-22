import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/data/debtor_repository.dart';
import 'package:qarzdorlar/data/entry_repository.dart';
import 'package:qarzdorlar/data/models.dart';

void main() {
  late FakeFirebaseFirestore db;
  late DebtorRepository debtors;
  late EntryRepository entries;
  late String debtorId;

  Future<int> balance() async =>
      (await debtors.watchDebtor('s1', debtorId).first)!.balance;

  Future<void> add(EntryType type, int amount, {DateTime? date}) =>
      entries.addEntry(
        storeId: 's1',
        debtorId: debtorId,
        type: type,
        amount: amount,
        note: 'test',
        date: date ?? DateTime(2026, 12, 1),
        uid: 'u1',
        userName: 'Ali',
      );

  setUp(() async {
    db = FakeFirebaseFirestore();
    debtors = DebtorRepository(db);
    entries = EntryRepository(db);
    debtorId = await debtors.addDebtor('s1', name: 'Aziz', uid: 'u1');
  });

  test('debt then payment updates balance', () async {
    await add(EntryType.debt, 100000);
    await add(EntryType.payment, 30000);
    expect(await balance(), 70000);
  });

  test('overpayment makes balance negative', () async {
    await add(EntryType.debt, 100000);
    await add(EntryType.payment, 150000);
    expect(await balance(), -50000);
  });

  test('deleteEntry reverts its effect on balance', () async {
    await add(EntryType.debt, 100000);
    await add(EntryType.payment, 150000);
    final list = await entries.watchEntries('s1', debtorId).first;
    final payment = list.firstWhere((e) => e.type == EntryType.payment);
    await entries.deleteEntry(payment);
    expect(await balance(), 100000);
    expect((await entries.watchEntries('s1', debtorId).first).length, 1);
  });

  test('entry stores author, store and debtor ids', () async {
    await add(EntryType.debt, 5000);
    final e = (await entries.watchEntries('s1', debtorId).first).single;
    expect(e.createdBy, 'u1');
    expect(e.createdByName, 'Ali');
    expect(e.storeId, 's1');
    expect(e.debtorId, debtorId);
    expect(e.amount, 5000);
    expect(e.signedAmount, 5000);
    expect(e.note, 'test');
  });

  test('payment signedAmount is negative', () async {
    await add(EntryType.payment, 5000);
    final e = (await entries.watchEntries('s1', debtorId).first).single;
    expect(e.signedAmount, -5000);
  });

  test('addEntry rejects zero or negative amounts', () async {
    expect(() => add(EntryType.debt, 0), throwsArgumentError);
    expect(() => add(EntryType.debt, -10), throwsArgumentError);
    expect(await balance(), 0);
  });

  test('watchEntries sorted by date descending', () async {
    await add(EntryType.debt, 1, date: DateTime(2026, 1, 1));
    await add(EntryType.debt, 2, date: DateTime(2026, 3, 1));
    await add(EntryType.debt, 3, date: DateTime(2026, 2, 1));
    final list = await entries.watchEntries('s1', debtorId).first;
    expect(list.map((e) => e.amount).toList(), [2, 3, 1]);
  });

  test('entriesBetween filters by store and date range', () async {
    await add(EntryType.debt, 1, date: DateTime(2026, 11, 30));
    await add(EntryType.debt, 2, date: DateTime(2026, 12, 5));
    await add(EntryType.payment, 3, date: DateTime(2026, 12, 31, 23));
    await add(EntryType.debt, 4, date: DateTime(2027, 1, 1));
    final other = await debtors.addDebtor('s2', name: 'X', uid: 'u1');
    await entries.addEntry(
        storeId: 's2',
        debtorId: other,
        type: EntryType.debt,
        amount: 99,
        date: DateTime(2026, 12, 10),
        uid: 'u1',
        userName: 'Ali');

    final list = await entries.entriesBetween(
        's1', DateTime(2026, 12, 1), DateTime(2027, 1, 1));
    expect(list.map((e) => e.amount).toSet(), {2, 3});
  });

  test('addEntry updates lastActivityAt', () async {
    final before = (await debtors.watchDebtor('s1', debtorId).first)!;
    await add(EntryType.debt, 10);
    final after = (await debtors.watchDebtor('s1', debtorId).first)!;
    expect(after.lastActivityAt, isNotNull);
    expect(
        !after.lastActivityAt!.isBefore(before.lastActivityAt ?? DateTime(0)),
        isTrue);
  });
}
