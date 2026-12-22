import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mock_exceptions/mock_exceptions.dart';
import 'package:qarzdorlar/features/auth/register_screen.dart';
import 'package:qarzdorlar/providers.dart';

import '../../helpers.dart';

/// An auth whose sign-up request never gets an answer (no network reply).
class HangingAuth extends MockFirebaseAuth {
  @override
  Future<UserCredential> createUserWithEmailAndPassword(
          {required String email, required String password}) =>
      Completer<UserCredential>().future;
}

void main() {
  Future<void> fillAndSubmit(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('nameField')), 'Alibek');
    await tester.enterText(find.byKey(const Key('emailField')), 'a@x.uz');
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret12');
    await tester.tap(find.byKey(const Key('registerButton')));
  }

  testWidgets('shows a progress indicator while registering', (tester) async {
    await pumpLocalized(tester, const RegisterScreen(), overrides: [
      authProvider.overrideWithValue(HangingAuth()),
      firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
    ]);
    await fillAndSubmit(tester);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 31));
  });

  testWidgets('no answer from server shows timeout error after 30 s',
      (tester) async {
    await pumpLocalized(tester, const RegisterScreen(), overrides: [
      authProvider.overrideWithValue(HangingAuth()),
      firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
    ]);
    await fillAndSubmit(tester);
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(find.textContaining('Server javob bermadi'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byKey(const Key('registerButton')));
    expect(button.onPressed, isNotNull);
  });

  testWidgets('unknown auth error shows its code', (tester) async {
    final auth = MockFirebaseAuth();
    whenCalling(Invocation.method(#createUserWithEmailAndPassword, null))
        .on(auth)
        .thenThrow(FirebaseAuthException(code: 'operation-not-allowed'));
    await pumpLocalized(tester, const RegisterScreen(), overrides: [
      authProvider.overrideWithValue(auth),
      firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
    ]);
    await fillAndSubmit(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('operation-not-allowed'), findsOneWidget);
  });

  testWidgets('successful registration writes the user profile',
      (tester) async {
    final db = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(mockUser: MockUser(uid: 'u9', email: 'a@x.uz'));
    await pumpLocalized(tester, const RegisterScreen(), overrides: [
      authProvider.overrideWithValue(auth),
      firestoreProvider.overrideWithValue(db),
    ]);
    await fillAndSubmit(tester);
    await tester.pumpAndSettle();
    final uid = auth.currentUser!.uid;
    final doc = await db.doc('users/$uid').get();
    expect(doc.data()!['name'], 'Alibek');
  });
}
