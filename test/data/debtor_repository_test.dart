import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/data/debtor_repository.dart';

void main() {
  late FakeFirebaseFirestore db;
  late DebtorRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = DebtorRepository(db);
  });

  test('addDebtor stores normalized phone and zero balance', () async {
    final id = await repo.addDebtor('s1',
        name: 'Aziz', phone: '90 123 45 67', note: 'qo\'shni', uid: 'u1');
    final doc = await db.doc('stores/s1/debtors/$id').get();
    expect(doc.data()!['phone'], '+998901234567');
    expect(doc.data()!['balance'], 0);
    expect(doc.data()!['archived'], false);
    expect(doc.data()!['createdBy'], 'u1');
  });

  test('addDebtor keeps unparseable phone as typed', () async {
    final id =
        await repo.addDebtor('s1', name: 'Aziz', phone: '12-34', uid: 'u1');
    final doc = await db.doc('stores/s1/debtors/$id').get();
    expect(doc.data()!['phone'], '12-34');
  });

  test('addDebtor trims name and rejects empty name', () async {
    final id = await repo.addDebtor('s1', name: '  Aziz ', uid: 'u1');
    final d = await repo.watchDebtor('s1', id).first;
    expect(d!.name, 'Aziz');
    expect(() => repo.addDebtor('s1', name: '   ', uid: 'u1'),
        throwsArgumentError);
  });

  test('updateDebtor and setArchived', () async {
    final id = await repo.addDebtor('s1', name: 'Aziz', uid: 'u1');
    await repo.updateDebtor('s1', id, name: 'Aziz K', phone: '901234567');
    await repo.setArchived('s1', id, true);
    final d = await repo.watchDebtor('s1', id).first;
    expect(d!.name, 'Aziz K');
    expect(d.phone, '+998901234567');
    expect(d.archived, isTrue);
  });

  test('watchDebtors returns all debtors of the store', () async {
    await repo.addDebtor('s1', name: 'A', uid: 'u1');
    await repo.addDebtor('s1', name: 'B', uid: 'u1');
    await repo.addDebtor('s2', name: 'C', uid: 'u1');
    final list = await repo.watchDebtors('s1').first;
    expect(list.map((d) => d.name).toSet(), {'A', 'B'});
  });

  test('addDebtor with pre-generated id uses that id', () async {
    final id = repo.newDebtorId('s1');
    final returned = await repo.addDebtor('s1', id: id, name: 'Aziz', uid: 'u1');
    expect(returned, id);
    expect((await db.doc('stores/s1/debtors/$id').get()).exists, isTrue);
  });
}
