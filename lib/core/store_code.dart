import 'dart:math';

/// Alphabet without look-alike characters (0/O, 1/I).
const storeCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const storeCodeLength = 6;

String generateStoreCode([Random? random]) {
  final r = random ?? Random.secure();
  return List.generate(storeCodeLength,
      (_) => storeCodeAlphabet[r.nextInt(storeCodeAlphabet.length)]).join();
}

bool isValidStoreCode(String code) =>
    code.length == storeCodeLength &&
    code.split('').every(storeCodeAlphabet.contains);

String normalizeStoreCode(String input) => input.trim().toUpperCase();
