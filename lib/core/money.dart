/// Money helpers. Amounts are whole so'm stored as [int].
library;

String formatAmount(int amount) {
  final negative = amount < 0;
  final digits = amount.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(' ');
    buf.write(digits[i]);
  }
  return negative ? '-$buf' : buf.toString();
}

String formatSum(int amount) => "${formatAmount(amount)} so'm";

/// Parses user input such as `1 200 000`, `1,200,000` or `1.200.000`.
/// Returns null when the input is empty, contains non-digits or is not > 0.
int? parseAmount(String input) {
  final cleaned = input.replaceAll(RegExp(r'[\s,.\u00A0\u202F]'), '');
  if (cleaned.isEmpty || !RegExp(r'^\d+$').hasMatch(cleaned)) return null;
  if (cleaned.length > 15) return null;
  final value = int.parse(cleaned);
  return value > 0 ? value : null;
}
