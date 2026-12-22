import '../../data/models.dart';

class Report {
  const Report({
    required this.lent,
    required this.repaid,
    required this.totalOutstanding,
    required this.topDebtors,
    required this.from,
    required this.to,
  });

  /// Sum of debts recorded in the period.
  final int lent;

  /// Sum of payments recorded in the period.
  final int repaid;

  /// Sum of positive balances of active (not archived) debtors right now.
  final int totalOutstanding;
  final List<Debtor> topDebtors;
  final DateTime from;

  /// Exclusive end of the period.
  final DateTime to;
}

Report buildReport({
  required List<Entry> entries,
  required List<Debtor> debtors,
  required DateTime from,
  required DateTime to,
  int top = 10,
}) {
  var lent = 0;
  var repaid = 0;
  for (final e in entries) {
    if (e.date.isBefore(from) || !e.date.isBefore(to)) continue;
    if (e.type == EntryType.debt) {
      lent += e.amount;
    } else {
      repaid += e.amount;
    }
  }
  final owing = debtors.where((d) => !d.archived && d.balance > 0).toList()
    ..sort((a, b) => b.balance.compareTo(a.balance));
  return Report(
    lent: lent,
    repaid: repaid,
    totalOutstanding: owing.fold(0, (sum, d) => sum + d.balance),
    topDebtors: owing.take(top).toList(),
    from: from,
    to: to,
  );
}
