import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/money.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import 'debtor_form_sheet.dart';
import 'debtor_providers.dart';
import 'debtors_filter.dart';

class DebtorsScreen extends ConsumerStatefulWidget {
  const DebtorsScreen({super.key});

  @override
  ConsumerState<DebtorsScreen> createState() => _DebtorsScreenState();
}

class _DebtorsScreenState extends ConsumerState<DebtorsScreen> {
  String _query = '';
  DebtorSort _sort = DebtorSort.amount;
  bool _onlyWithDebt = false;
  bool _showArchived = false;

  Future<void> _addDebtor() async {
    final id = await showDebtorForm(context);
    if (id != null && mounted) context.push('/debtor/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = ref.watch(currentStoreProvider).value;
    final debtorsAsync = ref.watch(debtorsProvider);
    final all = debtorsAsync.value ?? const <Debtor>[];
    final visible = filterDebtors(all,
        query: _query,
        sort: _sort,
        onlyWithDebt: _onlyWithDebt,
        showArchived: _showArchived);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () => context.push('/store'),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(
                child: Text(store?.name ?? l.appTitle,
                    overflow: TextOverflow.ellipsis)),
            const Icon(Icons.arrow_drop_down),
          ]),
        ),
        actions: [
          IconButton(
              tooltip: l.reports,
              icon: const Icon(Icons.bar_chart),
              onPressed: () => context.push('/reports')),
          IconButton(
              tooltip: l.settings,
              icon: const Icon(Icons.settings),
              onPressed: () => context.push('/settings')),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addDebtorButton'),
        onPressed: _addDebtor,
        icon: const Icon(Icons.person_add),
        label: Text(l.addDebtor),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l.totalDebt,
                      style: TextStyle(color: scheme.onPrimaryContainer)),
                  Flexible(
                    child: Text(formatSum(totalOutstanding(all)),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              key: const Key('searchField'),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.search,
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              FilterChip(
                key: const Key('onlyWithDebtChip'),
                label: Text(l.onlyWithDebt),
                selected: _onlyWithDebt,
                onSelected: (v) => setState(() => _onlyWithDebt = v),
              ),
              const SizedBox(width: 8),
              FilterChip(
                key: const Key('archivedChip'),
                label: Text(l.showArchived),
                selected: _showArchived,
                onSelected: (v) => setState(() => _showArchived = v),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<DebtorSort>(
                initialValue: _sort,
                onSelected: (v) => setState(() => _sort = v),
                itemBuilder: (_) => [
                  PopupMenuItem(
                      value: DebtorSort.amount, child: Text(l.sortByAmount)),
                  PopupMenuItem(
                      value: DebtorSort.activity,
                      child: Text(l.sortByActivity)),
                  PopupMenuItem(
                      value: DebtorSort.name, child: Text(l.sortByName)),
                ],
                child: Chip(
                  avatar: const Icon(Icons.sort, size: 18),
                  label: Text(switch (_sort) {
                    DebtorSort.amount => l.sortByAmount,
                    DebtorSort.activity => l.sortByActivity,
                    DebtorSort.name => l.sortByName,
                  }),
                ),
              ),
            ]),
          ),
          Expanded(
            child: debtorsAsync.hasError
                ? Center(child: Text(l.error(debtorsAsync.error.toString())))
                : visible.isEmpty
                    ? Center(
                        child: debtorsAsync.isLoading
                            ? const CircularProgressIndicator()
                            : Text(l.noDebtors))
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) => _DebtorTile(visible[i]),
                      ),
          ),
        ],
      ),
    );
  }
}

class _DebtorTile extends StatelessWidget {
  const _DebtorTile(this.debtor);
  final Debtor debtor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = debtor.lastActivityAt;
    final subtitle = [
      if (debtor.phone != null) debtor.phone!,
      if (last != null) DateFormat('dd.MM.yyyy').format(last),
    ].join(' · ');
    return ListTile(
      title: Text(debtor.name),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: Text(
        formatAmount(debtor.balance),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: debtor.balance > 0
                  ? scheme.error
                  : debtor.balance < 0
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
            ),
      ),
      onTap: () => context.push('/debtor/${debtor.id}'),
    );
  }
}
