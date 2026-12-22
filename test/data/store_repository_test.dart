import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/core/store_code.dart';
import 'package:qarzdorlar/data/store_repository.dart';

void main() {
  late FakeFirebaseFirestore db;
  late StoreRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = StoreRepository(db);
  });

  test('createStore writes store, code, member and user', () async {
    final store = await repo.createStore(
        uid: 'u1', userName: 'Ali', email: 'a@x.uz', name: 'Baraka');

    expect(isValidStoreCode(store.code), isTrue);
    final codeDoc = await db.doc('storeCodes/${store.code}').get();
    expect(codeDoc.data()!['storeId'], store.id);

    final storeDoc = await db.doc('stores/${store.id}').get();
    expect(storeDoc.data()!['name'], 'Baraka');
    expect(storeDoc.data()!['createdBy'], 'u1');

    final member = await db.doc('stores/${store.id}/members/u1').get();
    expect(member.data()!['name'], 'Ali');
    expect(member.data()!['code'], store.code);

    final user = await db.doc('users/u1').get();
    expect(user.data()!['activeStoreId'], store.id);
    expect(user.data()!['storeIds'], [store.id]);
  });

  test('joinByCode with lowercase code joins the store', () async {
    final store = await repo.createStore(
        uid: 'u1', userName: 'Ali', email: 'a@x.uz', name: 'Baraka');

    final joined = await repo.joinByCode(
        uid: 'u2',
        userName: 'Vali',
        email: 'v@x.uz',
        code: ' ${store.code.toLowerCase()} ');

    expect(joined.id, store.id);
    final member = await db.doc('stores/${store.id}/members/u2').get();
    expect(member.exists, isTrue);
    final user = await db.doc('users/u2').get();
    expect(user.data()!['activeStoreId'], store.id);
  });

  test('joinByCode with unknown code throws StoreNotFoundException', () async {
    expect(
      () => repo.joinByCode(
          uid: 'u2', userName: 'Vali', email: 'v@x.uz', code: 'ZZZZZZ'),
      throwsA(isA<StoreNotFoundException>()),
    );
  });

  test('joinByCode with malformed code throws StoreNotFoundException',
      () async {
    expect(
      () => repo.joinByCode(
          uid: 'u2', userName: 'Vali', email: 'v@x.uz', code: 'ab'),
      throwsA(isA<StoreNotFoundException>()),
    );
  });

  test('joining twice keeps a single storeId', () async {
    final store = await repo.createStore(
        uid: 'u1', userName: 'Ali', email: 'a@x.uz', name: 'Baraka');
    await repo.joinByCode(
        uid: 'u2', userName: 'Vali', email: 'v@x.uz', code: store.code);
    await repo.joinByCode(
        uid: 'u2', userName: 'Vali', email: 'v@x.uz', code: store.code);

    final user = await db.doc('users/u2').get();
    expect(user.data()!['storeIds'], [store.id]);
  });

  test('watchMembers lists members', () async {
    final store = await repo.createStore(
        uid: 'u1', userName: 'Ali', email: 'a@x.uz', name: 'Baraka');
    await repo.joinByCode(
        uid: 'u2', userName: 'Vali', email: 'v@x.uz', code: store.code);
    final members = await repo.watchMembers(store.id).first;
    expect(members.map((m) => m.name).toSet(), {'Ali', 'Vali'});
  });

  test('updateReminderTemplate stores template', () async {
    final store = await repo.createStore(
        uid: 'u1', userName: 'Ali', email: 'a@x.uz', name: 'Baraka');
    await repo.updateReminderTemplate(store.id, 'Salom {ism}');
    final stores = await repo.watchStores([store.id]).first;
    expect(stores.single.reminderTemplate, 'Salom {ism}');
  });
}
