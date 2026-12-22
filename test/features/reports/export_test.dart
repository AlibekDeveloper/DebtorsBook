import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/data/models.dart';
import 'package:qarzdorlar/features/reports/export_excel.dart';
import 'package:qarzdorlar/features/reports/export_pdf.dart';
import 'package:qarzdorlar/features/reports/report.dart';
import 'package:qarzdorlar/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final debtors = [
    const Debtor(
        id: '1',
        storeId: 's1',
        name: 'Oʻgʻiloy Қодирова',
        phone: '+998901234567',
        balance: 1200000),
    const Debtor(id: '2', storeId: 's1', name: 'Aziz', balance: 300000),
  ];
  final report = buildReport(
    entries: const [],
    debtors: debtors,
    from: DateTime(2026, 12, 1),
    to: DateTime(2027, 1, 1),
  );

  for (final locale in const [Locale('uz'), Locale('ru')]) {
    test('excel has summary and debtors sheets ($locale)', () async {
      final l = await AppLocalizations.delegate.load(locale);
      final bytes = buildExcel(report, debtors, l);
      expect(bytes, isNotEmpty);
      final excel = Excel.decodeBytes(bytes);
      expect(excel.tables.length, 2);
      final sheet = excel.tables.values.elementAt(1);
      final cells = sheet.rows
          .expand((r) => r)
          .map((c) => c?.value?.toString() ?? '')
          .toList();
      expect(cells, contains('Oʻgʻiloy Қодирова'));
    });
  }

  test('pdf is generated with Cyrillic and oʻ names', () async {
    final l = await AppLocalizations.delegate.load(const Locale('uz'));
    final bytes = await buildPdf(report, l, storeName: 'Baraka');
    expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
  });
}
