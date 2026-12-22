import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/amount_input.dart';
import '../../core/fire_and_forget.dart';
import '../../core/money.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../debtors/debtor_providers.dart';

class EntryFormScreen extends ConsumerStatefulWidget {
  const EntryFormScreen({super.key, required this.debtorId, required this.type});

  final String debtorId;
  final EntryType type;

  @override
  ConsumerState<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends ConsumerState<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    final now = DateTime.now();
    setState(() => _date = DateUtils.isSameDay(picked, now)
        ? now
        : DateTime(picked.year, picked.month, picked.day, 12));
  }

  Future<void> _save() async {
    if (_saving) return;
    _saving = true;
    // After a successful save the form stays locked: it is closing anyway.
    final saved = await _doSave();
    if (!saved && mounted) setState(() => _saving = false);
  }

  /// Returns true when the entry was recorded.
  Future<bool> _doSave() async {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return false;
    final amount = parseAmount(_amount.text)!;
    final storeId = ref.read(activeStoreIdProvider);
    final uid = ref.read(authStateProvider).value?.uid;
    if (storeId == null || uid == null) return false;

    if (widget.type == EntryType.payment) {
      final balance = ref.read(debtorProvider(widget.debtorId)).value?.balance ?? 0;
      final extra = amount - (balance > 0 ? balance : 0);
      if (extra > 0) {
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l.overpayTitle),
            content: Text(l.overpayMessage(formatAmount(extra))),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l.cancel)),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l.continueAction)),
            ],
          ),
        );
        if (ok != true || !mounted) return false;
      }
    }

    fireAndForget(ref.read(entryRepositoryProvider).addEntry(
          storeId: storeId,
          debtorId: widget.debtorId,
          type: widget.type,
          amount: amount,
          note: _note.text,
          date: _date,
          uid: uid,
          userName: ref.read(currentUserNameProvider),
        ));
    if (mounted) await Navigator.of(context).maybePop();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final debtor = ref.watch(debtorProvider(widget.debtorId)).value;
    final isDebt = widget.type == EntryType.debt;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(isDebt ? l.debt : l.payment),
        backgroundColor: isDebt ? scheme.errorContainer : scheme.primaryContainer,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (debtor != null) ...[
              Text(debtor.name, style: Theme.of(context).textTheme.titleLarge),
              Text('${l.balance}: ${formatSum(debtor.balance)}'),
              const SizedBox(height: 16),
            ],
            TextFormField(
              key: const Key('amountField'),
              controller: _amount,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [AmountInputFormatter()],
              style: Theme.of(context).textTheme.headlineSmall,
              decoration: InputDecoration(labelText: l.amount, suffixText: "so'm"),
              validator: (v) => parseAmount(v ?? '') == null ? l.invalidAmount : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('noteField'),
              controller: _note,
              decoration: InputDecoration(labelText: l.note),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(l.date),
              subtitle: Text(DateFormat('dd.MM.yyyy').format(_date)),
              onTap: _pickDate,
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('saveEntryButton'),
              onPressed: _save,
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
