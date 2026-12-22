import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/locale_controller.dart';
import 'data/debtor_repository.dart';
import 'data/entry_repository.dart';
import 'data/models.dart';
import 'data/store_repository.dart';
import 'data/user_repository.dart';

final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final authProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authStateProvider = StreamProvider<User?>(
    (ref) => ref.watch(authProvider).authStateChanges());

final userRepositoryProvider =
    Provider((ref) => UserRepository(ref.watch(firestoreProvider)));
final storeRepositoryProvider =
    Provider((ref) => StoreRepository(ref.watch(firestoreProvider)));
final debtorRepositoryProvider =
    Provider((ref) => DebtorRepository(ref.watch(firestoreProvider)));
final entryRepositoryProvider =
    Provider((ref) => EntryRepository(ref.watch(firestoreProvider)));

final appUserProvider = StreamProvider<AppUser?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watch(user.uid);
});

/// Name written into entries as their author.
final currentUserNameProvider = Provider<String>((ref) {
  final appUser = ref.watch(appUserProvider).value;
  if (appUser != null && appUser.name.isNotEmpty) return appUser.name;
  final user = ref.watch(authStateProvider).value;
  return user?.displayName ?? user?.email ?? '';
});

final activeStoreIdProvider = Provider<String?>(
    (ref) => ref.watch(appUserProvider).value?.activeStoreId);

final currentStoreProvider = StreamProvider<Store?>((ref) {
  final id = ref.watch(activeStoreIdProvider);
  if (id == null) return Stream.value(null);
  return ref
      .watch(storeRepositoryProvider)
      .watchStores([id]).map((list) => list.isEmpty ? null : list.first);
});

final myStoresProvider = StreamProvider<List<Store>>((ref) {
  final ids = ref.watch(appUserProvider).value?.storeIds ?? const <String>[];
  return ref.watch(storeRepositoryProvider).watchStores(ids);
});

/// The user's chosen locale, or null to follow the device language.
final localeProvider = Provider<Locale?>((ref) {
  final tag = ref.watch(appUserProvider).value?.locale;
  return tag == null ? null : localeFromTag(tag);
});
