import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/data/models.dart';
import 'package:qarzdorlar/features/reports/report.dart';

Debtor debtor(String id, int balance, {bool archived = false}) => Debtor(
      id: id,
      storeId: 's1',
      name: 'D$id',
      balance: balance,
      archived: archived,
    );

Entry entry(EntryType type, int amount, DateTime date) => Entry(
      id: '${type.name}$amount',
      storeId: 's1',
      debtorId: 'd',
      type: type,
      amount: amount,
      date: date,
      createdBy: 'u1',
      createdByName: 'Ali',
    );

void main() {
  final from = DateTime(2026, 12, 1);
  final to = DateTime(2027, 1, 1);

  test('lent and repaid sum only entries in range', () {
    final r = buildReport(
      entries: [
        entry(EntryType.debt, 100, DateTime(2026, 11, 30)),
        entry(EntryType.debt, 200, DateTime(2026, 12, 1)),
        entry(EntryType.debt, 300, DateTime(2026, 12, 15)),
        entry(EntryType.payment, 50, DateTime(2026, 12, 20)),
        entry(EntryType.payment, 70, DateTime(2027, 1, 1)),
      ],
      debtors: const [],
      from: from,
      to: to,
    );
    expect(r.lent, 500);
    expect(r.repaid, 50);
  });

  test('outstanding and top exclude archived and non-positive balances', () {
    final r = buildReport(
      entries: const [],
      debtors: [
        debtor('1', 500),
        debtor('2', 1500),
        debtor('3', -200),
        debtor('4', 0),
        debtor('5', 9999, archived: true),
      ],
      from: from,
      to: to,
    );
    expect(r.totalOutstanding, 2000);
    expect(r.topDebtors.map((d) => d.id).toList(), ['2', '1']);
  });

  test('top is limited', () {
    final r = buildReport(
      entries: const [],
      debtors: [for (var i = 1; i <= 15; i++) debtor('$i', i * 10)],
      from: from,
      to: to,
      top: 3,
    );
    expect(r.topDebtors.map((d) => d.balance).toList(), [150, 140, 130]);
  });
}
