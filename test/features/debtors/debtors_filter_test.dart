import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/data/models.dart';
import 'package:qarzdorlar/features/debtors/debtors_filter.dart';

Debtor d(String name, int balance,
        {String? phone, bool archived = false, DateTime? last}) =>
    Debtor(
        id: name,
        storeId: 's1',
        name: name,
        phone: phone,
        balance: balance,
        archived: archived,
        lastActivityAt: last);

void main() {
  final all = [
    d('Aziz', 500, phone: '+998901234567', last: DateTime(2026, 1, 3)),
    d('Bobur', 1500, last: DateTime(2026, 1, 1)),
    d('Dilnoza', 0, last: DateTime(2026, 1, 5)),
    d('Eski', 900, archived: true),
  ];

  test('sorts by amount descending and hides archived', () {
    final r = filterDebtors(all, sort: DebtorSort.amount);
    expect(r.map((e) => e.name), ['Bobur', 'Aziz', 'Dilnoza']);
  });

  test('sorts by last activity newest first', () {
    final r = filterDebtors(all, sort: DebtorSort.activity);
    expect(r.map((e) => e.name), ['Dilnoza', 'Aziz', 'Bobur']);
  });

  test('sorts by name, case-insensitive', () {
    final r = filterDebtors([d('bek', 1), d('Ali', 1)], sort: DebtorSort.name);
    expect(r.map((e) => e.name), ['Ali', 'bek']);
  });

  test('search by name substring, case-insensitive', () {
    final r = filterDebtors(all, query: 'azi');
    expect(r.map((e) => e.name), ['Aziz']);
  });

  test('search by phone digits ignores formatting', () {
    expect(filterDebtors(all, query: '123 45').map((e) => e.name), ['Aziz']);
  });

  test('onlyWithDebt hides zero and negative balances', () {
    final r = filterDebtors([...all, d('Minus', -100)], onlyWithDebt: true);
    expect(r.map((e) => e.name).toSet(), {'Aziz', 'Bobur'});
  });

  test('showArchived lists only archived', () {
    final r = filterDebtors(all, showArchived: true);
    expect(r.map((e) => e.name), ['Eski']);
  });

  test('totalOutstanding sums positive active balances', () {
    expect(totalOutstanding([...all, d('Minus', -100)]), 2000);
  });
}
