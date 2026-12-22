import '../../data/models.dart';

enum DebtorSort { amount, activity, name }

/// Filters and sorts debtors for the main list.
/// Archived debtors are shown only (and exclusively) when [showArchived].
List<Debtor> filterDebtors(
  List<Debtor> debtors, {
  String query = '',
  DebtorSort sort = DebtorSort.amount,
  bool onlyWithDebt = false,
  bool showArchived = false,
}) {
  final q = query.trim().toLowerCase();
  final qDigits = q.replaceAll(RegExp(r'\D'), '');
  final result = debtors.where((d) {
    if (d.archived != showArchived) return false;
    if (onlyWithDebt && d.balance <= 0) return false;
    if (q.isEmpty) return true;
    if (d.name.toLowerCase().contains(q)) return true;
    if (qDigits.isNotEmpty && qDigits.length == q.replaceAll(' ', '').length) {
      final phoneDigits = (d.phone ?? '').replaceAll(RegExp(r'\D'), '');
      return phoneDigits.contains(qDigits);
    }
    return false;
  }).toList();

  switch (sort) {
    case DebtorSort.amount:
      result.sort((a, b) => b.balance.compareTo(a.balance));
    case DebtorSort.activity:
      final epoch = DateTime.fromMillisecondsSinceEpoch(0);
      result.sort((a, b) =>
          (b.lastActivityAt ?? epoch).compareTo(a.lastActivityAt ?? epoch));
    case DebtorSort.name:
      result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }
  return result;
}

/// Sum of positive balances of active debtors.
int totalOutstanding(List<Debtor> debtors) => debtors
    .where((d) => !d.archived && d.balance > 0)
    .fold(0, (sum, d) => sum + d.balance);
