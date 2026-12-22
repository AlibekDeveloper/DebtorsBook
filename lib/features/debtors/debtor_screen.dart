import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fire_and_forget.dart';
import '../../core/money.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../reminder/reminder_sheet.dart';
import 'debtor_form_sheet.dart';
import 'debtor_providers.dart';

class DebtorScreen extends ConsumerWidget {
  const DebtorScreen({super.key, required this.debtorId});

  final String debtorId;

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Entry entry) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteEntryTitle),
        content: Text(l.deleteEntryMessage),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.delete)),
        ],
      ),
    );
    if (ok == true) {
      fireAndForget(ref.read(entryRepositoryProvider).deleteEntry(entry));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final debtor = ref.watch(debtorProvider(debtorId)).value;
    final entries = ref.watch(entriesProvider(debtorId)).value ?? const [];
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (debtor == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()));
    }

    final storeId = ref.read(activeStoreIdProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(debtor.name),
        actions: [
          IconButton(
            tooltip: l.editDebtor,
            icon: const Icon(Icons.edit),
            onPressed: () => showDebtorForm(context, existing: debtor),
          ),
          IconButton(
            tooltip: debtor.archived ? l.unarchive : l.archive,
            icon: Icon(debtor.archived ? Icons.unarchive : Icons.archive),
            onPressed: storeId == null
                ? null
                : () => fireAndForget(ref
                    .read(debtorRepositoryProvider)
                    .setArchived(storeId, debtor.id, !debtor.archived)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (debtor.archived)
            Chip(avatar: const Icon(Icons.archive), label: Text(l.archived)),
          Text(l.balance, textAlign: TextAlign.center),
          Text(
            formatSum(debtor.balance),
            textAlign: TextAlign.center,
            style: textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: debtor.balance > 0 ? scheme.error : scheme.primary,
            ),
          ),
          if (debtor.balance < 0)
            Text(l.storeOwesCustomer,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.primary)),
          if (debtor.phone != null || debtor.note != null) ...[
            const SizedBox(height: 8),
            if (debtor.phone != null)
              Text(debtor.phone!, textAlign: TextAlign.center),
            if (debtor.note != null)
              Text(debtor.note!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: FilledButton(
                key: const Key('addDebtButton'),
                style: FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError),
                onPressed: () =>
                    context.push('/debtor/$debtorId/entry?type=debt'),
                child: Text(l.addDebt),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('addPaymentButton'),
                onPressed: () =>
                    context.push('/debtor/$debtorId/entry?type=payment'),
                child: Text(l.addPayment),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.notifications_active),
            label: Text(l.remind),
            onPressed: () => showReminderSheet(context, debtor),
          ),
          const SizedBox(height: 24),
          Text(l.history, style: textTheme.titleMedium),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(l.noEntries, textAlign: TextAlign.center),
            ),
          for (final e in entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: e.type == EntryType.debt
                    ? scheme.errorContainer
                    : scheme.primaryContainer,
                child: Icon(e.type == EntryType.debt ? Icons.add : Icons.remove),
              ),
              title: Text(
                  '${e.type == EntryType.debt ? '+' : '−'}${formatSum(e.amount)}'),
              subtitle: Text([
                DateFormat('dd.MM.yyyy HH:mm').format(e.date),
                if (e.note != null) e.note!,
                l.byUser(e.createdByName),
              ].join('\n')),
              isThreeLine: true,
              trailing: IconButton(
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref, e),
              ),
            ),
        ],
      ),
    );
  }
}
