import 'package:excel/excel.dart';
import 'package:intl/intl.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import 'report.dart';

final _dateFormat = DateFormat('dd.MM.yyyy');

String periodLabel(Report r) => '${_dateFormat.format(r.from)} – '
    '${_dateFormat.format(r.to.subtract(const Duration(days: 1)))}';

/// Workbook with a summary sheet and a sheet listing active debtors.
List<int> buildExcel(Report r, List<Debtor> debtors, AppLocalizations l) {
  final excel = Excel.createExcel();
  final defaultSheet = excel.getDefaultSheet()!;
  excel.rename(defaultSheet, l.summary);

  final summary = excel[l.summary];
  summary.appendRow([TextCellValue(l.reportTitle)]);
  summary.appendRow([TextCellValue(l.period), TextCellValue(periodLabel(r))]);
  summary.appendRow([TextCellValue(l.lent), IntCellValue(r.lent)]);
  summary.appendRow([TextCellValue(l.repaid), IntCellValue(r.repaid)]);
  summary.appendRow(
      [TextCellValue(l.outstanding), IntCellValue(r.totalOutstanding)]);

  final sheet = excel[l.debtorsSheet];
  sheet.appendRow([
    TextCellValue(l.name),
    TextCellValue(l.phone),
    TextCellValue(l.balance),
  ]);
  final active = debtors.where((d) => !d.archived).toList()
    ..sort((a, b) => b.balance.compareTo(a.balance));
  for (final d in active) {
    sheet.appendRow([
      TextCellValue(d.name),
      TextCellValue(d.phone ?? ''),
      IntCellValue(d.balance),
    ]);
  }
  return excel.encode()!;
}
