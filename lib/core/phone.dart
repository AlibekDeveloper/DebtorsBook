/// Normalizes an Uzbek phone number to `+998XXXXXXXXX`.
/// Accepts 9-digit local numbers or 12 digits starting with 998,
/// with any spaces, dashes, brackets or a leading plus. Otherwise null.
String? normalizePhone(String? input) {
  if (input == null) return null;
  if (RegExp(r'[^\d\s\-()+]').hasMatch(input)) return null;
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 9) return '+998$digits';
  if (digits.length == 12 && digits.startsWith('998')) return '+$digits';
  return null;
}
