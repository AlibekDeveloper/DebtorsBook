import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fire_and_forget.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import 'auth_errors.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final name = _name.text.trim();
      final email = _email.text.trim();
      final cred = await ref
          .read(authProvider)
          .createUserWithEmailAndPassword(email: email, password: _password.text)
          .timeout(authTimeout);
      final user = cred.user!;
      // Profile writes complete only after the server answers; do not block
      // the screen on them (Firestore keeps them queued).
      fireAndForget(user.updateDisplayName(name));
      fireAndForget(
          ref.read(userRepositoryProvider).ensureUser(user.uid, name, email));
    } catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.register)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('nameField'),
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(labelText: l.yourName),
                      validator: (v) => validateRequired(l, v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('emailField'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: l.email),
                      validator: (v) => validateEmail(l, v),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('passwordField'),
                      controller: _password,
                      obscureText: true,
                      decoration: InputDecoration(labelText: l.password),
                      validator: (v) => validatePassword(l, v),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const Key('registerButton'),
                      onPressed: _busy ? null : _register,
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(l.register),
                    ),
                    TextButton(
                        onPressed: () => context.go('/login'),
                        child: Text(l.haveAccount)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
