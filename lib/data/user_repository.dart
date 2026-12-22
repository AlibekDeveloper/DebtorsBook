import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';

class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _db.doc('users/$uid');

  Future<void> ensureUser(String uid, String name, String email) =>
      _user(uid).set({'name': name, 'email': email}, SetOptions(merge: true));

  Stream<AppUser?> watch(String uid) =>
      _user(uid).snapshots().map((d) => d.exists ? AppUser.fromDoc(d) : null);

  Future<void> setActiveStore(String uid, String storeId) =>
      _user(uid).set({'activeStoreId': storeId}, SetOptions(merge: true));

  Future<void> setLocale(String uid, String localeTag) =>
      _user(uid).set({'locale': localeTag}, SetOptions(merge: true));
}
