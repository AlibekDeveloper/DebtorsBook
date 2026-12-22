import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/money.dart';
import '../../l10n/app_localizations.dart';
import 'export_excel.dart' show periodLabel;
import 'report.dart';

/// PDF report. Embeds Noto Sans so Cyrillic and oʻ/gʻ render correctly.
Future<Uint8List> buildPdf(Report r, AppLocalizations l,
    {required String storeName}) async {
  final regular =
      pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Regular.ttf'));
  final bold =
      pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSans-Bold.ttf'));
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
    title: l.reportTitle,
  );

  pw.Widget row(String label, String value) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [pw.Text(label), pw.Text(value)],
        ),
      );

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    build: (context) => [
      pw.Text(l.reportTitle,
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      pw.Text(storeName),
      pw.Text('${l.period}: ${periodLabel(r)}'),
      pw.Divider(),
      row(l.lent, formatSum(r.lent)),
      row(l.repaid, formatSum(r.repaid)),
      row(l.outstanding, formatSum(r.totalOutstanding)),
      pw.SizedBox(height: 16),
      if (r.topDebtors.isNotEmpty) ...[
        pw.Text(l.topDebtors,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          headers: [l.name, l.phone, l.balance],
          data: [
            for (final d in r.topDebtors)
              [d.name, d.phone ?? '', formatSum(d.balance)]
          ],
          cellAlignments: {2: pw.Alignment.centerRight},
        ),
      ],
    ],
  ));
  return doc.save();
}
