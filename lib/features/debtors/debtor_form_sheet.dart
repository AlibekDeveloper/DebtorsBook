import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fire_and_forget.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Bottom sheet to add a debtor or edit [existing]. Returns the debtor id.
Future<String?> showDebtorForm(BuildContext context, {Debtor? existing}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DebtorForm(existing: existing),
    );

class _DebtorForm extends ConsumerStatefulWidget {
  const _DebtorForm({this.existing});
  final Debtor? existing;

  @override
  ConsumerState<_DebtorForm> createState() => _DebtorFormState();
}

class _DebtorFormState extends ConsumerState<_DebtorForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _phone = TextEditingController(text: widget.existing?.phone);
  late final _note = TextEditingController(text: widget.existing?.note);
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final storeId = ref.read(activeStoreIdProvider);
    final uid = ref.read(authStateProvider).value?.uid;
    if (storeId == null || uid == null) return;
    setState(() => _busy = true);
    final repo = ref.read(debtorRepositoryProvider);
    final navigator = Navigator.of(context);
    final String id;
    if (widget.existing == null) {
      id = repo.newDebtorId(storeId);
      fireAndForget(repo.addDebtor(storeId,
          id: id,
          name: _name.text,
          phone: _phone.text,
          note: _note.text,
          uid: uid));
    } else {
      id = widget.existing!.id;
      fireAndForget(repo.updateDebtor(storeId, id,
          name: _name.text, phone: _phone.text, note: _note.text));
    }
    navigator.pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.existing == null ? l.addDebtor : l.editDebtor,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('debtorNameField'),
              controller: _name,
              autofocus: widget.existing == null,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l.name),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l.fieldRequired : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('debtorPhoneField'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                  labelText: l.phone, hintText: '+998 90 123 45 67'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              decoration: InputDecoration(labelText: l.note),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('saveDebtorButton'),
              onPressed: _busy ? null : _save,
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
