// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Qarzdorlar';

  @override
  String get languageName => 'Oʻzbekcha (lotin)';

  @override
  String get email => 'Email';

  @override
  String get password => 'Parol';

  @override
  String get yourName => 'Ismingiz';

  @override
  String get login => 'Kirish';

  @override
  String get register => 'Roʻyxatdan oʻtish';

  @override
  String get noAccount => 'Hisobingiz yoʻqmi? Roʻyxatdan oʻting';

  @override
  String get haveAccount => 'Hisobingiz bormi? Kiring';

  @override
  String get forgotPassword => 'Parolni unutdingizmi?';

  @override
  String get resetEmailSent => 'Parolni tiklash havolasi emailga yuborildi';

  @override
  String get fieldRequired => 'Toʻldirish shart';

  @override
  String get invalidEmail => 'Email notoʻgʻri';

  @override
  String get passwordTooShort => 'Parol kamida 6 belgidan iborat boʻlsin';

  @override
  String get authWrongCredentials => 'Email yoki parol notoʻgʻri';

  @override
  String get authEmailInUse => 'Bu email allaqachon roʻyxatdan oʻtgan';

  @override
  String get authNetwork => 'Internet aloqasi yoʻq';

  @override
  String get authTimeout =>
      'Server javob bermadi. Internetni tekshirib, qayta urinib koʻring';

  @override
  String get authUnknown => 'Xatolik yuz berdi. Qayta urinib koʻring';

  @override
  String get storeSelectTitle => 'Doʻkon';

  @override
  String get createStore => 'Doʻkon yaratish';

  @override
  String get storeName => 'Doʻkon nomi';

  @override
  String get joinStore => 'Kod orqali qoʻshilish';

  @override
  String get storeCode => 'Doʻkon kodi';

  @override
  String get storeNotFound => 'Bunday kodli doʻkon topilmadi';

  @override
  String get myStores => 'Mening doʻkonlarim';

  @override
  String get logout => 'Chiqish';

  @override
  String get totalDebt => 'Jami qarz';

  @override
  String get search => 'Ism yoki telefon boʻyicha qidirish';

  @override
  String get sortByAmount => 'Summa boʻyicha';

  @override
  String get sortByActivity => 'Oxirgi harakat boʻyicha';

  @override
  String get sortByName => 'Ism boʻyicha';

  @override
  String get onlyWithDebt => 'Faqat qarzi borlar';

  @override
  String get showArchived => 'Arxivdagilar';

  @override
  String get noDebtors => 'Hozircha qarzdorlar yoʻq';

  @override
  String get addDebtor => 'Qarzdor qoʻshish';

  @override
  String get editDebtor => 'Qarzdorni tahrirlash';

  @override
  String get name => 'Ism';

  @override
  String get phone => 'Telefon';

  @override
  String get note => 'Izoh';

  @override
  String get save => 'Saqlash';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get delete => 'Oʻchirish';

  @override
  String get archive => 'Arxivga';

  @override
  String get unarchive => 'Arxivdan chiqarish';

  @override
  String get archived => 'Arxivda';

  @override
  String get balance => 'Qoldiq';

  @override
  String get addDebt => '+ Qarz';

  @override
  String get addPayment => '− Toʻlov';

  @override
  String get debt => 'Qarz';

  @override
  String get payment => 'Toʻlov';

  @override
  String get history => 'Tarix';

  @override
  String get noEntries => 'Hali yozuvlar yoʻq';

  @override
  String get amount => 'Summa';

  @override
  String get date => 'Sana';

  @override
  String get invalidAmount => 'Summani toʻgʻri kiriting';

  @override
  String get overpayTitle => 'Toʻlov qarzdan katta';

  @override
  String overpayMessage(String extra) {
    return 'Toʻlov qoldiqdan $extra soʻm koʻp. Doʻkon xaridorga qarzdor boʻlib qoladi. Davom etasizmi?';
  }

  @override
  String get continueAction => 'Davom etish';

  @override
  String get deleteEntryTitle => 'Yozuvni oʻchirish';

  @override
  String get deleteEntryMessage =>
      'Bu yozuv oʻchiriladi va qoldiq qayta hisoblanadi. Davom etasizmi?';

  @override
  String byUser(String name) {
    return 'Yozdi: $name';
  }

  @override
  String get storeOwesCustomer => 'Doʻkon xaridorga qarzdor';

  @override
  String get remind => 'Eslatish';

  @override
  String get remindSms => 'SMS';

  @override
  String get remindShare => 'Telegram / boshqa';

  @override
  String get remindCall => 'Qoʻngʻiroq';

  @override
  String get noPhone => 'Telefon raqami koʻrsatilmagan';

  @override
  String get reports => 'Hisobotlar';

  @override
  String get periodToday => 'Bugun';

  @override
  String get periodWeek => 'Hafta';

  @override
  String get periodMonth => 'Oy';

  @override
  String get periodCustom => 'Tanlash';

  @override
  String get lent => 'Qarzga berildi';

  @override
  String get repaid => 'Qaytarildi';

  @override
  String get outstanding => 'Jami qoldiq';

  @override
  String get topDebtors => 'Eng katta qarzdorlar';

  @override
  String get exportExcel => 'Excel';

  @override
  String get exportPdf => 'PDF';

  @override
  String get reportTitle => 'Qarzlar hisoboti';

  @override
  String get period => 'Davr';

  @override
  String get summary => 'Umumiy';

  @override
  String get debtorsSheet => 'Qarzdorlar';

  @override
  String get settings => 'Sozlamalar';

  @override
  String get language => 'Til';

  @override
  String get members => 'Sotuvchilar';

  @override
  String get codeCopied => 'Kod nusxalandi';

  @override
  String get copy => 'Nusxalash';

  @override
  String get reminderTemplate => 'Eslatma matni';

  @override
  String get reminderTemplateHint =>
      '[ism], [do\'kon], [summa] oʻrniga qiymatlar qoʻyiladi';

  @override
  String get switchStore => 'Doʻkonni almashtirish';

  @override
  String get loading => 'Yuklanmoqda...';

  @override
  String error(String message) {
    return 'Xatolik: $message';
  }
}

/// The translations for Uzbek, using the Cyrillic script (`uz_Cyrl`).
class AppLocalizationsUzCyrl extends AppLocalizationsUz {
  AppLocalizationsUzCyrl() : super('uz_Cyrl');

  @override
  String get appTitle => 'Қарздорлар';

  @override
  String get languageName => 'Ўзбекча (кирилл)';

  @override
  String get email => 'Email';

  @override
  String get password => 'Парол';

  @override
  String get yourName => 'Исмингиз';

  @override
  String get login => 'Кириш';

  @override
  String get register => 'Рўйхатдан ўтиш';

  @override
  String get noAccount => 'Ҳисобингиз йўқми? Рўйхатдан ўтинг';

  @override
  String get haveAccount => 'Ҳисобингиз борми? Киринг';

  @override
  String get forgotPassword => 'Паролни унутдингизми?';

  @override
  String get resetEmailSent => 'Паролни тиклаш ҳаволаси emailга юборилди';

  @override
  String get fieldRequired => 'Тўлдириш шарт';

  @override
  String get invalidEmail => 'Email нотўғри';

  @override
  String get passwordTooShort => 'Парол камида 6 белгидан иборат бўлсин';

  @override
  String get authWrongCredentials => 'Email ёки парол нотўғри';

  @override
  String get authEmailInUse => 'Бу email аллақачон рўйхатдан ўтган';

  @override
  String get authNetwork => 'Интернет алоқаси йўқ';

  @override
  String get authTimeout =>
      'Сервер жавоб бермади. Интернетни текшириб, қайта уриниб кўринг';

  @override
  String get authUnknown => 'Хатолик юз берди. Қайта уриниб кўринг';

  @override
  String get storeSelectTitle => 'Дўкон';

  @override
  String get createStore => 'Дўкон яратиш';

  @override
  String get storeName => 'Дўкон номи';

  @override
  String get joinStore => 'Код орқали қўшилиш';

  @override
  String get storeCode => 'Дўкон коди';

  @override
  String get storeNotFound => 'Бундай кодли дўкон топилмади';

  @override
  String get myStores => 'Менинг дўконларим';

  @override
  String get logout => 'Чиқиш';

  @override
  String get totalDebt => 'Жами қарз';

  @override
  String get search => 'Исм ёки телефон бўйича қидириш';

  @override
  String get sortByAmount => 'Сумма бўйича';

  @override
  String get sortByActivity => 'Охирги ҳаракат бўйича';

  @override
  String get sortByName => 'Исм бўйича';

  @override
  String get onlyWithDebt => 'Фақат қарзи борлар';

  @override
  String get showArchived => 'Архивдагилар';

  @override
  String get noDebtors => 'Ҳозирча қарздорлар йўқ';

  @override
  String get addDebtor => 'Қарздор қўшиш';

  @override
  String get editDebtor => 'Қарздорни таҳрирлаш';

  @override
  String get name => 'Исм';

  @override
  String get phone => 'Телефон';

  @override
  String get note => 'Изоҳ';

  @override
  String get save => 'Сақлаш';

  @override
  String get cancel => 'Бекор қилиш';

  @override
  String get delete => 'Ўчириш';

  @override
  String get archive => 'Архивга';

  @override
  String get unarchive => 'Архивдан чиқариш';

  @override
  String get archived => 'Архивда';

  @override
  String get balance => 'Қолдиқ';

  @override
  String get addDebt => '+ Қарз';

  @override
  String get addPayment => '− Тўлов';

  @override
  String get debt => 'Қарз';

  @override
  String get payment => 'Тўлов';

  @override
  String get history => 'Тарих';

  @override
  String get noEntries => 'Ҳали ёзувлар йўқ';

  @override
  String get amount => 'Сумма';

  @override
  String get date => 'Сана';

  @override
  String get invalidAmount => 'Суммани тўғри киритинг';

  @override
  String get overpayTitle => 'Тўлов қарздан катта';

  @override
  String overpayMessage(String extra) {
    return 'Тўлов қолдиқдан $extra сўм кўп. Дўкон харидорга қарздор бўлиб қолади. Давом этасизми?';
  }

  @override
  String get continueAction => 'Давом этиш';

  @override
  String get deleteEntryTitle => 'Ёзувни ўчириш';

  @override
  String get deleteEntryMessage =>
      'Бу ёзув ўчирилади ва қолдиқ қайта ҳисобланади. Давом этасизми?';

  @override
  String byUser(String name) {
    return 'Ёзди: $name';
  }

  @override
  String get storeOwesCustomer => 'Дўкон харидорга қарздор';

  @override
  String get remind => 'Эслатиш';

  @override
  String get remindSms => 'SMS';

  @override
  String get remindShare => 'Telegram / бошқа';

  @override
  String get remindCall => 'Қўнғироқ';

  @override
  String get noPhone => 'Телефон рақами кўрсатилмаган';

  @override
  String get reports => 'Ҳисоботлар';

  @override
  String get periodToday => 'Бугун';

  @override
  String get periodWeek => 'Ҳафта';

  @override
  String get periodMonth => 'Ой';

  @override
  String get periodCustom => 'Танлаш';

  @override
  String get lent => 'Қарзга берилди';

  @override
  String get repaid => 'Қайтарилди';

  @override
  String get outstanding => 'Жами қолдиқ';

  @override
  String get topDebtors => 'Энг катта қарздорлар';

  @override
  String get exportExcel => 'Excel';

  @override
  String get exportPdf => 'PDF';

  @override
  String get reportTitle => 'Қарзлар ҳисоботи';

  @override
  String get period => 'Давр';

  @override
  String get summary => 'Умумий';

  @override
  String get debtorsSheet => 'Қарздорлар';

  @override
  String get settings => 'Созламалар';

  @override
  String get language => 'Тил';

  @override
  String get members => 'Сотувчилар';

  @override
  String get codeCopied => 'Код нусхаланди';

  @override
  String get copy => 'Нусхалаш';

  @override
  String get reminderTemplate => 'Эслатма матни';

  @override
  String get reminderTemplateHint =>
      '[ism], [do\'kon], [summa] ўрнига қийматлар қўйилади';

  @override
  String get switchStore => 'Дўконни алмаштириш';

  @override
  String get loading => 'Юкланмоқда...';

  @override
  String error(String message) {
    return 'Хатолик: $message';
  }
}
