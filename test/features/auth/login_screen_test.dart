import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/features/auth/auth_errors.dart';
import 'package:qarzdorlar/features/auth/login_screen.dart';
import 'package:qarzdorlar/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qarzdorlar/providers.dart';

import '../../helpers.dart';

void main() {
  testWidgets('empty fields show required error', (tester) async {
    final auth = MockFirebaseAuth();
    await pumpLocalized(tester, const LoginScreen(), overrides: [
      authProvider.overrideWithValue(auth),
      firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
    ]);
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();
    expect(find.text('Toʻldirish shart'), findsNWidgets(2));
  });

  testWidgets('wrong password shows localized error', (tester) async {
    final auth = MockFirebaseAuth();
    whenCalling(Invocation.method(#signInWithEmailAndPassword, null))
        .on(auth)
        .thenThrow(FirebaseAuthException(code: 'invalid-credential'));
    await pumpLocalized(tester, const LoginScreen(), overrides: [
      authProvider.overrideWithValue(auth),
      firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
    ]);
    await tester.enterText(find.byKey(const Key('emailField')), 'a@x.uz');
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret1');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();
    expect(find.text('Email yoki parol notoʻgʻri'), findsOneWidget);
  });

  testWidgets('successful login signs the user in', (tester) async {
    final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: 'u1', email: 'a@x.uz', displayName: 'Ali'));
    await pumpLocalized(tester, const LoginScreen(), overrides: [
      authProvider.overrideWithValue(auth),
      firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
    ]);
    await tester.enterText(find.byKey(const Key('emailField')), 'a@x.uz');
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret1');
    await tester.tap(find.byKey(const Key('loginButton')));
    await tester.pumpAndSettle();
    expect(auth.currentUser?.uid, 'u1');
  });

  test('authErrorMessage maps codes', () async {
    final l = await AppLocalizations.delegate.load(const Locale('ru'));
    expect(authErrorMessage(l, FirebaseAuthException(code: 'wrong-password')),
        'Неверный email или пароль');
    expect(
        authErrorMessage(l, FirebaseAuthException(code: 'email-already-in-use')),
        'Этот email уже зарегистрирован');
    expect(
        authErrorMessage(
            l, FirebaseAuthException(code: 'network-request-failed')),
        'Нет подключения к интернету');
    expect(authErrorMessage(l, Exception('x')),
        startsWith('Произошла ошибка. Попробуйте ещё раз'));
  });

  test('authErrorMessage adds the code of unknown errors and maps timeouts',
      () async {
    final l = await AppLocalizations.delegate.load(const Locale('uz'));
    expect(authErrorMessage(l, FirebaseAuthException(code: 'internal-error')),
        contains('internal-error'));
    expect(authErrorMessage(l, TimeoutException('x')),
        contains('Server javob bermadi'));
  });
}
