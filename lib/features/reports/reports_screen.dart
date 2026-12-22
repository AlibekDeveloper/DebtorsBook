import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../debtors/debtor_providers.dart';
import 'export_excel.dart';
import 'export_pdf.dart';
import 'report.dart';
import 'share_file.dart';

enum ReportPeriod { today, week, month, custom }

/// Start (inclusive) and end (exclusive) of a preset period ending today.
(DateTime, DateTime) periodRange(ReportPeriod period, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final end = today.add(const Duration(days: 1));
  return switch (period) {
    ReportPeriod.today => (today, end),
    ReportPeriod.week => (today.subtract(const Duration(days: 6)), end),
    ReportPeriod.month || ReportPeriod.custom => (DateTime(now.year, now.month), end),
  };
}

final _periodEntriesProvider =
    FutureProvider.autoDispose.family<List<Entry>, (DateTime, DateTime)>((ref, range) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId == null) return const [];
  return ref
      .watch(entryRepositoryProvider)
      .entriesBetween(storeId, range.$1, range.$2);
});

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.month;
  late (DateTime, DateTime) _range = periodRange(_period, DateTime.now());

  Future<void> _select(ReportPeriod period) async {
    if (period == ReportPeriod.custom) {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
        initialDateRange: DateTimeRange(
            start: _range.$1, end: _range.$2.subtract(const Duration(days: 1))),
      );
      if (picked == null) return;
      setState(() {
        _period = period;
        _range = (picked.start, picked.end.add(const Duration(days: 1)));
      });
      return;
    }
    setState(() {
      _period = period;
      _range = periodRange(period, DateTime.now());
    });
  }

  Future<void> _export(Report report, List<Debtor> debtors, bool pdf) async {
    final l = AppLocalizations.of(context);
    final storeName = ref.read(currentStoreProvider).value?.name ?? '';
    final stamp =
        '${_range.$1.toIso8601String().substring(0, 10)}_${_range.$2.toIso8601String().substring(0, 10)}';
    if (pdf) {
      final bytes = await buildPdf(report, l, storeName: storeName);
      await shareFile(bytes, 'qarzdorlar_$stamp.pdf');
    } else {
      await shareFile(buildExcel(report, debtors, l), 'qarzdorlar_$stamp.xlsx');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final debtors = ref.watch(debtorsProvider).value ?? const <Debtor>[];
    final entriesAsync = ref.watch(_periodEntriesProvider(_range));
    final report = buildReport(
      entries: entriesAsync.value ?? const [],
      debtors: debtors,
      from: _range.$1,
      to: _range.$2,
    );

    Widget chip(ReportPeriod p, String label) => ChoiceChip(
          key: Key('period${p.name[0].toUpperCase()}${p.name.substring(1)}'),
          label: Text(label),
          selected: _period == p,
          onSelected: (_) => _select(p),
        );

    Widget stat(String label, int value, Key key, Color? color) => Card(
          child: ListTile(
            title: Text(label),
            trailing: Text(formatSum(value),
                key: key,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold, color: color)),
          ),
        );

    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.reports)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            chip(ReportPeriod.today, l.periodToday),
            chip(ReportPeriod.week, l.periodWeek),
            chip(ReportPeriod.month, l.periodMonth),
            chip(ReportPeriod.custom, l.periodCustom),
          ]),
          const SizedBox(height: 8),
          Text('${l.period}: ${periodLabel(report)}'),
          const SizedBox(height: 8),
          if (entriesAsync.isLoading) const LinearProgressIndicator(),
          if (entriesAsync.hasError)
            Text(l.error(entriesAsync.error.toString()),
                style: TextStyle(color: scheme.error)),
          stat(l.lent, report.lent, const Key('lentValue'), scheme.error),
          stat(l.repaid, report.repaid, const Key('repaidValue'), scheme.primary),
          stat(l.outstanding, report.totalOutstanding,
              const Key('outstandingValue'), null),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.table_chart),
                label: Text(l.exportExcel),
                onPressed: () => _export(report, debtors, false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(l.exportPdf),
                onPressed: () => _export(report, debtors, true),
              ),
            ),
          ]),
          const SizedBox(height: 24),
          if (report.topDebtors.isNotEmpty) ...[
            Text(l.topDebtors, style: Theme.of(context).textTheme.titleMedium),
            for (final d in report.topDebtors)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(d.name),
                subtitle: d.phone == null ? null : Text(d.phone!),
                trailing: Text(formatSum(d.balance)),
              ),
          ],
        ],
      ),
    );
  }
}
