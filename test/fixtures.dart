import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:qarzdorlar/providers.dart';

/// A signed-in seller "Ali" (uid u1) whose active store is s1 "Baraka".
class Fixture {
  Fixture._(this.db, this.auth);

  final FakeFirebaseFirestore db;
  final MockFirebaseAuth auth;

  static Future<Fixture> create() async {
    final db = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u1', email: 'a@x.uz', displayName: 'Ali'),
    );
    await db.doc('users/u1').set({
      'name': 'Ali',
      'email': 'a@x.uz',
      'storeIds': ['s1'],
      'activeStoreId': 's1',
    });
    await db.doc('stores/s1').set({
      'name': 'Baraka',
      'code': 'ABC234',
      'createdBy': 'u1',
    });
    await db.doc('stores/s1/members/u1').set({'name': 'Ali', 'email': 'a@x.uz'});
    return Fixture._(db, auth);
  }

  List get overrides => [
        firestoreProvider.overrideWithValue(db),
        authProvider.overrideWithValue(auth),
      ];

  Future<String> addDebtor(String name,
      {int balance = 0, String? phone, bool archived = false, DateTime? last}) async {
    final ref = db.collection('stores/s1/debtors').doc();
    await ref.set({
      'name': name,
      'phone': phone,
      'balance': balance,
      'archived': archived,
      'lastActivityAt': Timestamp.fromDate(last ?? DateTime(2026, 12, 1)),
      'createdBy': 'u1',
    });
    return ref.id;
  }
}
