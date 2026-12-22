import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? _date(Object? v) => v is Timestamp ? v.toDate() : null;

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.storeIds = const [],
    this.activeStoreId,
    this.locale,
  });

  final String uid;
  final String name;
  final String email;
  final List<String> storeIds;
  final String? activeStoreId;
  final String? locale;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return AppUser(
      uid: doc.id,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
      storeIds: List<String>.from(d['storeIds'] as List? ?? const []),
      activeStoreId: d['activeStoreId'] as String?,
      locale: d['locale'] as String?,
    );
  }
}

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.code,
    required this.createdBy,
    this.reminderTemplate,
  });

  final String id;
  final String name;
  final String code;
  final String createdBy;
  final String? reminderTemplate;

  factory Store.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Store(
      id: doc.id,
      name: d['name'] as String? ?? '',
      code: d['code'] as String? ?? '',
      createdBy: d['createdBy'] as String? ?? '',
      reminderTemplate: d['reminderTemplate'] as String?,
    );
  }
}

class Member {
  const Member({required this.uid, required this.name, required this.email});

  final String uid;
  final String name;
  final String email;

  factory Member.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Member(
      uid: doc.id,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
    );
  }
}

class Debtor {
  const Debtor({
    required this.id,
    required this.storeId,
    required this.name,
    this.phone,
    this.note,
    this.balance = 0,
    this.archived = false,
    this.lastActivityAt,
    this.createdBy = '',
  });

  final String id;
  final String storeId;
  final String name;
  final String? phone;
  final String? note;
  final int balance;
  final bool archived;
  final DateTime? lastActivityAt;
  final String createdBy;

  factory Debtor.fromDoc(
      String storeId, DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Debtor(
      id: doc.id,
      storeId: storeId,
      name: d['name'] as String? ?? '',
      phone: d['phone'] as String?,
      note: d['note'] as String?,
      balance: (d['balance'] as num?)?.toInt() ?? 0,
      archived: d['archived'] as bool? ?? false,
      lastActivityAt: _date(d['lastActivityAt']),
      createdBy: d['createdBy'] as String? ?? '',
    );
  }
}

enum EntryType { debt, payment }

class Entry {
  const Entry({
    required this.id,
    required this.storeId,
    required this.debtorId,
    required this.type,
    required this.amount,
    required this.date,
    required this.createdBy,
    required this.createdByName,
    this.note,
  });

  final String id;
  final String storeId;
  final String debtorId;
  final EntryType type;
  final int amount;
  final DateTime date;
  final String createdBy;
  final String createdByName;
  final String? note;

  /// Effect on the debtor's balance: debts increase it, payments decrease it.
  int get signedAmount => type == EntryType.debt ? amount : -amount;

  factory Entry.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return Entry(
      id: doc.id,
      storeId: d['storeId'] as String? ?? '',
      debtorId: d['debtorId'] as String? ?? '',
      type: d['type'] == 'payment' ? EntryType.payment : EntryType.debt,
      amount: (d['amount'] as num?)?.toInt() ?? 0,
      date: _date(d['date']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      createdBy: d['createdBy'] as String? ?? '',
      createdByName: d['createdByName'] as String? ?? '',
      note: d['note'] as String?,
    );
  }
}
