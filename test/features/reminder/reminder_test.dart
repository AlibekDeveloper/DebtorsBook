import 'package:flutter_test/flutter_test.dart';
import 'package:qarzdorlar/features/reminder/reminder.dart';

void main() {
  test('renderReminder replaces all placeholders', () {
    final text = renderReminder(
      "Assalomu alaykum, [ism]! [do'kon] do'konidan qarzingiz: [summa] so'm.",
      name: 'Aziz',
      store: 'Baraka',
      amount: 1200000,
    );
    expect(text,
        "Assalomu alaykum, Aziz! Baraka do'konidan qarzingiz: 1 200 000 so'm.");
  });

  test('renderReminder replaces repeated placeholders', () {
    expect(
      renderReminder('[ism] [ism]', name: 'A', store: 'S', amount: 1),
      'A A',
    );
  });

  test('smsUri uses normalized phone', () {
    final uri = smsUri('90 123 45 67', 'hi');
    expect(uri, isNotNull);
    expect(uri.toString(), startsWith('sms:+998901234567'));
    expect(uri!.queryParameters['body'], 'hi');
  });

  test('smsUri null for missing phone', () {
    expect(smsUri(null, 'hi'), isNull);
    expect(smsUri('abc', 'hi'), isNull);
  });

  test('telUri', () {
    expect(telUri('901234567').toString(), 'tel:+998901234567');
    expect(telUri('abc'), isNull);
  });

  test('defaultReminderTemplate per locale tag', () {
    expect(defaultReminderTemplate('uz'), contains('[summa]'));
    expect(defaultReminderTemplate('uz'), startsWith('Assalomu alaykum'));
    expect(defaultReminderTemplate('uz_Cyrl'), startsWith('Ассалому алайкум'));
    expect(defaultReminderTemplate('ru'), startsWith('Здравствуйте'));
    expect(defaultReminderTemplate('xx'), defaultReminderTemplate('uz'));
  });

  test('smsUri encodes spaces as %20, not +', () {
    final uri = smsUri('901234567', 'Salom Aziz');
    expect(uri.toString(), 'sms:+998901234567?body=Salom%20Aziz');
  });
}
