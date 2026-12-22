import '../../core/money.dart';
import '../../core/phone.dart';

const _defaultTemplates = {
  'uz': "Assalomu alaykum, [ism]! [do'kon] do'konidan qarzingiz: [summa] so'm.",
  'uz_Cyrl': "Ассалому алайкум, [ism]! [do'kon] дўконидан қарзингиз: [summa] сўм.",
  'ru': "Здравствуйте, [ism]! Ваш долг в магазине [do'kon]: [summa] сум.",
};

/// Default reminder text for a locale tag (`uz`, `uz_Cyrl`, `ru`).
String defaultReminderTemplate(String localeTag) =>
    _defaultTemplates[localeTag] ?? _defaultTemplates['uz']!;

/// Replaces `[ism]`, `[do'kon]` and `[summa]` in [template].
String renderReminder(String template,
        {required String name, required String store, required int amount}) =>
    template
        .replaceAll('[ism]', name)
        .replaceAll("[do'kon]", store)
        .replaceAll('[summa]', formatAmount(amount));

Uri? smsUri(String? phone, String body) {
  final p = normalizePhone(phone);
  if (p == null) return null;
  // Encode manually: queryParameters would turn spaces into '+', which some
  // SMS apps display literally.
  return Uri.parse('sms:$p?body=${Uri.encodeComponent(body)}');
}

Uri? telUri(String? phone) {
  final p = normalizePhone(phone);
  return p == null ? null : Uri(scheme: 'tel', path: p);
}
