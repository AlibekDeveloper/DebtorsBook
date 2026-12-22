import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';

/// Entries change a debtor's balance only through batched writes with
/// [FieldValue.increment], which work offline and never lose concurrent
/// updates from several sellers. Transactions are not used on purpose:
/// they fail without a network connection.
class EntryRepository {
  EntryRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _debtor(
          String storeId, String debtorId) =>
      _db.collection('stores').doc(storeId).collection('debtors').doc(debtorId);

  Future<void> addEntry({
    required String storeId,
    required String debtorId,
    required EntryType type,
    required int amount,
    String? note,
    required DateTime date,
    required String uid,
    required String userName,
  }) async {
    if (amount <= 0) throw ArgumentError.value(amount, 'amount', 'must be > 0');
    final debtorRef = _debtor(storeId, debtorId);
    final entryRef = debtorRef.collection('entries').doc();
    final signed = type == EntryType.debt ? amount : -amount;
    final trimmedNote = note?.trim();
    final batch = _db.batch();
    batch.set(entryRef, {
      'storeId': storeId,
      'debtorId': debtorId,
      'type': type.name,
      'amount': amount,
      'note': (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.now(),
      'createdBy': uid,
      'createdByName': userName,
    });
    batch.update(debtorRef, {
      'balance': FieldValue.increment(signed),
      'lastActivityAt': Timestamp.now(),
    });
    await batch.commit();
  }

  Future<void> deleteEntry(Entry entry) async {
    final debtorRef = _debtor(entry.storeId, entry.debtorId);
    final batch = _db.batch();
    batch.delete(debtorRef.collection('entries').doc(entry.id));
    batch.update(debtorRef, {
      'balance': FieldValue.increment(-entry.signedAmount),
      'lastActivityAt': Timestamp.now(),
    });
    await batch.commit();
  }

  Stream<List<Entry>> watchEntries(String storeId, String debtorId) =>
      _debtor(storeId, debtorId)
          .collection('entries')
          .orderBy('date', descending: true)
          .snapshots()
          .map((s) => s.docs.map(Entry.fromDoc).toList());

  /// Entries of a store with `from <= date < to`.
  Future<List<Entry>> entriesBetween(
      String storeId, DateTime from, DateTime to) async {
    final snap = await _db
        .collectionGroup('entries')
        .where('storeId', isEqualTo: storeId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('date', isLessThan: Timestamp.fromDate(to))
        .get();
    return snap.docs.map(Entry.fromDoc).toList();
  }
}
