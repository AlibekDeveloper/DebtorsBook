import 'package:firebase_auth/firebase_auth.dart';

import '../../l10n/app_localizations.dart';

String authErrorMessage(AppLocalizations l, Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-credential':
      case 'invalid-email':
        return l.authWrongCredentials;
      case 'email-already-in-use':
        return l.authEmailInUse;
      case 'network-request-failed':
        return l.authNetwork;
      case 'weak-password':
        return l.passwordTooShort;
    }
  }
  return l.authUnknown;
}

String? validateEmail(AppLocalizations l, String? v) {
  final value = v?.trim() ?? '';
  if (value.isEmpty) return l.fieldRequired;
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
    return l.invalidEmail;
  }
  return null;
}

String? validatePassword(AppLocalizations l, String? v) {
  final value = v ?? '';
  if (value.isEmpty) return l.fieldRequired;
  if (value.length < 6) return l.passwordTooShort;
  return null;
}

String? validateRequired(AppLocalizations l, String? v) =>
    (v == null || v.trim().isEmpty) ? l.fieldRequired : null;
