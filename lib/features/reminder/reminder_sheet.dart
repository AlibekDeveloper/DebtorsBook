import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/locale_controller.dart';
import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import 'reminder.dart';

Future<void> showReminderSheet(BuildContext context, Debtor debtor) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _ReminderSheet(debtor),
    );

class _ReminderSheet extends ConsumerWidget {
  const _ReminderSheet(this.debtor);
  final Debtor debtor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final store = ref.watch(currentStoreProvider).value;
    final template = store?.reminderTemplate ??
        defaultReminderTemplate(localeTag(Localizations.localeOf(context)));
    final text = renderReminder(template,
        name: debtor.name, store: store?.name ?? '', amount: debtor.balance);
    final sms = smsUri(debtor.phone, text);
    final tel = telUri(debtor.phone);

    return SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Card(
            child: Padding(
                padding: const EdgeInsets.all(12), child: Text(text)),
          ),
        ),
        if (sms == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l.noPhone,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ListTile(
          leading: const Icon(Icons.sms),
          title: Text(l.remindSms),
          enabled: sms != null,
          onTap: () => launchUrl(sms!),
        ),
        ListTile(
          leading: const Icon(Icons.send),
          title: Text(l.remindShare),
          onTap: () => SharePlus.instance.share(ShareParams(text: text)),
        ),
        ListTile(
          leading: const Icon(Icons.call),
          title: Text(l.remindCall),
          enabled: tel != null,
          onTap: () => launchUrl(tel!),
        ),
      ]),
    );
  }
}
