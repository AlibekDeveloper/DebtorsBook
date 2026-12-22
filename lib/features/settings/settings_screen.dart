import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fire_and_forget.dart';
import '../../core/locale_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../reminder/reminder.dart';

final _membersProvider = StreamProvider((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId == null) return Stream.value(const []);
  return ref.watch(storeRepositoryProvider).watchMembers(storeId);
});

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _template = TextEditingController();
  bool _templateLoaded = false;

  @override
  void dispose() {
    _template.dispose();
    super.dispose();
  }

  Future<void> _chooseLanguage() async {
    final current = localeTag(Localizations.localeOf(context));
    final tag = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context).language),
        children: [
          for (final locale in appLocales)
            ListTile(
              title: Text(lookupAppLocalizations(locale).languageName),
              trailing: localeTag(locale) == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, localeTag(locale)),
            ),
        ],
      ),
    );
    final uid = ref.read(authStateProvider).value?.uid;
    if (tag != null && uid != null) {
      fireAndForget(ref.read(userRepositoryProvider).setLocale(uid, tag));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final store = ref.watch(currentStoreProvider).value;
    final members = ref.watch(_membersProvider).value ?? const [];
    final tag = localeTag(Localizations.localeOf(context));
    if (store != null && !_templateLoaded) {
      _templateLoaded = true;
      _template.text = store.reminderTemplate ?? defaultReminderTemplate(tag);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (store != null)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.storefront),
                title: Text(store.name),
                subtitle: Row(children: [
                  Text('${l.storeCode}: '),
                  SelectableText(store.code,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, letterSpacing: 2)),
                ]),
                trailing: IconButton(
                  key: const Key('copyCodeButton'),
                  tooltip: l.copy,
                  icon: const Icon(Icons.copy),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await Clipboard.setData(ClipboardData(text: store.code));
                    messenger.showSnackBar(SnackBar(content: Text(l.codeCopied)));
                  },
                ),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text(l.switchStore),
            onTap: () => context.go('/store'),
          ),
          ListTile(
            key: const Key('languageTile'),
            leading: const Icon(Icons.language),
            title: Text(l.language),
            subtitle: Text(l.languageName),
            onTap: _chooseLanguage,
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l.members, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final m in members)
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(m.name),
              subtitle: Text(m.email),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.reminderTemplate,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                key: const Key('reminderTemplateField'),
                controller: _template,
                maxLines: 3,
                decoration: InputDecoration(helperText: l.reminderTemplateHint),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                key: const Key('saveTemplateButton'),
                onPressed: store == null
                    ? null
                    : () {
                        final text = _template.text.trim();
                        fireAndForget(ref
                            .read(storeRepositoryProvider)
                            .updateReminderTemplate(store.id,
                                text == defaultReminderTemplate(tag) ? null : text));
                        FocusScope.of(context).unfocus();
                      },
                child: Text(l.save),
              ),
            ]),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l.logout),
            onTap: () => ref.read(authProvider).signOut(),
          ),
        ],
      ),
    );
  }
}
