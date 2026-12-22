import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/phone.dart';
import 'models.dart';

class DebtorRepository {
  DebtorRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _debtors(String storeId) =>
      _db.collection('stores').doc(storeId).collection('debtors');

  static String? _cleanPhone(String? phone) {
    final trimmed = phone?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return normalizePhone(trimmed) ?? trimmed;
  }

  static String? _cleanNote(String? note) {
    final trimmed = note?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// A fresh document id, so the UI can navigate before the write is
  /// acknowledged by the server (writes complete only online).
  String newDebtorId(String storeId) => _debtors(storeId).doc().id;

  Future<String> addDebtor(
    String storeId, {
    String? id,
    required String name,
    String? phone,
    String? note,
    required String uid,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name');
    final ref = _debtors(storeId).doc(id);
    final now = Timestamp.now();
    await ref.set({
      'name': trimmed,
      'phone': _cleanPhone(phone),
      'note': _cleanNote(note),
      'balance': 0,
      'archived': false,
      'createdAt': now,
      'lastActivityAt': now,
      'createdBy': uid,
    });
    return ref.id;
  }

  Future<void> updateDebtor(
    String storeId,
    String debtorId, {
    String? name,
    String? phone,
    String? note,
  }) {
    final data = <String, Object?>{};
    if (name != null) {
      final trimmed = name.trim();
      if (trimmed.isEmpty) throw ArgumentError.value(name, 'name');
      data['name'] = trimmed;
    }
    if (phone != null) data['phone'] = _cleanPhone(phone);
    if (note != null) data['note'] = _cleanNote(note);
    if (data.isEmpty) return Future.value();
    return _debtors(storeId).doc(debtorId).update(data);
  }

  Future<void> setArchived(String storeId, String debtorId, bool archived) =>
      _debtors(storeId).doc(debtorId).update({'archived': archived});

  Stream<List<Debtor>> watchDebtors(String storeId) => _debtors(storeId)
      .snapshots()
      .map((s) => s.docs.map((d) => Debtor.fromDoc(storeId, d)).toList());

  Stream<Debtor?> watchDebtor(String storeId, String debtorId) =>
      _debtors(storeId).doc(debtorId).snapshots().map(
          (d) => d.exists ? Debtor.fromDoc(storeId, d) : null);
}
