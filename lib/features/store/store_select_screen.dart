import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fire_and_forget.dart';
import '../../data/store_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../auth/auth_errors.dart';

class StoreSelectScreen extends ConsumerStatefulWidget {
  const StoreSelectScreen({super.key});

  @override
  ConsumerState<StoreSelectScreen> createState() => _StoreSelectScreenState();
}

class _StoreSelectScreenState extends ConsumerState<StoreSelectScreen> {
  final _storeName = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _storeName.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(String uid, String name, String email) action) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(user.uid, ref.read(currentUserNameProvider), user.email ?? '');
      if (mounted) context.go('/');
    } on StoreNotFoundException {
      if (mounted) setState(() => _error = AppLocalizations.of(context).storeNotFound);
    } catch (e) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).error(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _create() {
    final l = AppLocalizations.of(context);
    if (validateRequired(l, _storeName.text) != null) {
      setState(() => _error = '${l.storeName}: ${l.fieldRequired}');
      return;
    }
    _run((uid, name, email) => ref.read(storeRepositoryProvider).createStore(
        uid: uid, userName: name, email: email, name: _storeName.text));
  }

  void _join() {
    _run((uid, name, email) => ref
        .read(storeRepositoryProvider)
        .joinByCode(uid: uid, userName: name, email: email, code: _code.text));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stores = ref.watch(myStoresProvider).value ?? const [];
    final activeId = ref.watch(activeStoreIdProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.storeSelectTitle),
        actions: [
          IconButton(
            tooltip: l.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider).signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (stores.isNotEmpty) ...[
            Text(l.myStores, style: Theme.of(context).textTheme.titleMedium),
            for (final s in stores)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.storefront),
                  title: Text(s.name),
                  subtitle: Text(s.code),
                  trailing: s.id == activeId ? const Icon(Icons.check) : null,
                  onTap: () {
                    final uid = ref.read(authStateProvider).value?.uid;
                    if (uid == null) return;
                    // Not awaited: offline the future never completes.
                    fireAndForget(ref
                        .read(userRepositoryProvider)
                        .setActiveStore(uid, s.id));
                    context.go('/');
                  },
                ),
              ),
            const SizedBox(height: 24),
          ],
          Text(l.createStore, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            key: const Key('storeNameField'),
            controller: _storeName,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l.storeName),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('createStoreButton'),
            onPressed: _busy ? null : _create,
            child: Text(l.createStore),
          ),
          const SizedBox(height: 32),
          Text(l.joinStore, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            key: const Key('storeCodeField'),
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            maxLength: 6,
            decoration: InputDecoration(labelText: l.storeCode),
          ),
          FilledButton.tonal(
            key: const Key('joinStoreButton'),
            onPressed: _busy ? null : _join,
            child: Text(l.joinStore),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
    );
  }
}
