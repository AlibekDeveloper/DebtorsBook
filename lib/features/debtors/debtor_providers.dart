import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../providers.dart';

final debtorsProvider = StreamProvider<List<Debtor>>((ref) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId == null) return Stream.value(const []);
  return ref.watch(debtorRepositoryProvider).watchDebtors(storeId);
});

final debtorProvider = StreamProvider.family<Debtor?, String>((ref, id) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId == null) return Stream.value(null);
  return ref.watch(debtorRepositoryProvider).watchDebtor(storeId, id);
});

final entriesProvider = StreamProvider.family<List<Entry>, String>((ref, id) {
  final storeId = ref.watch(activeStoreIdProvider);
  if (storeId == null) return Stream.value(const []);
  return ref.watch(entryRepositoryProvider).watchEntries(storeId, id);
});
