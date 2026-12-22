import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/store_code.dart';
import 'models.dart';

class StoreNotFoundException implements Exception {
  const StoreNotFoundException(this.code);
  final String code;
  @override
  String toString() => 'StoreNotFoundException($code)';
}

class StoreRepository {
  StoreRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _stores =>
      _db.collection('stores');

  Future<String> _uniqueCode() async {
    for (var i = 0; i < 20; i++) {
      final code = generateStoreCode();
      final existing = await _db.doc('storeCodes/$code').get();
      if (!existing.exists) return code;
    }
    throw StateError('Could not generate a unique store code');
  }

  void _addMembership(WriteBatch batch,
      {required String storeId,
      required String code,
      required String uid,
      required String userName,
      required String email}) {
    batch.set(_stores.doc(storeId).collection('members').doc(uid), {
      'name': userName,
      'email': email,
      'code': code,
      'joinedAt': Timestamp.now(),
    });
    batch.set(
        _db.doc('users/$uid'),
        {
          'name': userName,
          'email': email,
          'storeIds': FieldValue.arrayUnion([storeId]),
          'activeStoreId': storeId,
        },
        SetOptions(merge: true));
  }

  Future<Store> createStore({
    required String uid,
    required String userName,
    required String email,
    required String name,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name');
    final code = await _uniqueCode();
    final ref = _stores.doc();
    final batch = _db.batch();
    batch.set(ref, {
      'name': trimmed,
      'code': code,
      'createdBy': uid,
      'createdAt': Timestamp.now(),
    });
    batch.set(_db.doc('storeCodes/$code'), {'storeId': ref.id});
    _addMembership(batch,
        storeId: ref.id, code: code, uid: uid, userName: userName, email: email);
    await batch.commit();
    return Store(id: ref.id, name: trimmed, code: code, createdBy: uid);
  }

  Future<Store> joinByCode({
    required String uid,
    required String userName,
    required String email,
    required String code,
  }) async {
    final normalized = normalizeStoreCode(code);
    if (!isValidStoreCode(normalized)) {
      throw StoreNotFoundException(normalized);
    }
    final codeDoc = await _db.doc('storeCodes/$normalized').get();
    final storeId = codeDoc.data()?['storeId'] as String?;
    if (storeId == null) throw StoreNotFoundException(normalized);

    final batch = _db.batch();
    _addMembership(batch,
        storeId: storeId,
        code: normalized,
        uid: uid,
        userName: userName,
        email: email);
    await batch.commit();
    final storeDoc = await _stores.doc(storeId).get();
    return Store.fromDoc(storeDoc);
  }

  Stream<List<Store>> watchStores(List<String> ids) {
    if (ids.isEmpty) return Stream.value(const []);
    final streams = ids.map((id) => _stores.doc(id).snapshots()).toList();
    return _combine(streams).map((docs) => [
          for (final d in docs)
            if (d != null && d.exists) Store.fromDoc(d)
        ]);
  }

  Stream<List<Member>> watchMembers(String storeId) => _stores
      .doc(storeId)
      .collection('members')
      .snapshots()
      .map((s) => s.docs.map(Member.fromDoc).toList()
        ..sort((a, b) => a.name.compareTo(b.name)));

  Future<void> updateReminderTemplate(String storeId, String? template) =>
      _stores.doc(storeId).update({
        'reminderTemplate':
            (template == null || template.trim().isEmpty) ? null : template,
      });
}

/// Emits the latest value of every stream once each has emitted.
Stream<List<T?>> _combine<T>(List<Stream<T>> streams) {
  late StreamController<List<T?>> controller;
  final values = List<T?>.filled(streams.length, null);
  final seen = List<bool>.filled(streams.length, false);
  final subs = <StreamSubscription<T>>[];
  controller = StreamController<List<T?>>(
    onListen: () {
      for (var i = 0; i < streams.length; i++) {
        subs.add(streams[i].listen((v) {
          values[i] = v;
          seen[i] = true;
          if (seen.every((s) => s)) controller.add(List.of(values));
        }, onError: controller.addError));
      }
    },
    onCancel: () async {
      for (final s in subs) {
        await s.cancel();
      }
    },
  );
  return controller.stream;
}
