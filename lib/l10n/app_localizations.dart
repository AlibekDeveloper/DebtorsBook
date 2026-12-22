import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz'),
    Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qarzdorlar'**
  String get appTitle;

  /// No description provided for @languageName.
  ///
  /// In uz, this message translates to:
  /// **'Oʻzbekcha (lotin)'**
  String get languageName;

  /// No description provided for @email.
  ///
  /// In uz, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In uz, this message translates to:
  /// **'Parol'**
  String get password;

  /// No description provided for @yourName.
  ///
  /// In uz, this message translates to:
  /// **'Ismingiz'**
  String get yourName;

  /// No description provided for @login.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get login;

  /// No description provided for @register.
  ///
  /// In uz, this message translates to:
  /// **'Roʻyxatdan oʻtish'**
  String get register;

  /// No description provided for @noAccount.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz yoʻqmi? Roʻyxatdan oʻting'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz bormi? Kiring'**
  String get haveAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In uz, this message translates to:
  /// **'Parolni unutdingizmi?'**
  String get forgotPassword;

  /// No description provided for @resetEmailSent.
  ///
  /// In uz, this message translates to:
  /// **'Parolni tiklash havolasi emailga yuborildi'**
  String get resetEmailSent;

  /// No description provided for @fieldRequired.
  ///
  /// In uz, this message translates to:
  /// **'Toʻldirish shart'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In uz, this message translates to:
  /// **'Email notoʻgʻri'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In uz, this message translates to:
  /// **'Parol kamida 6 belgidan iborat boʻlsin'**
  String get passwordTooShort;

  /// No description provided for @authWrongCredentials.
  ///
  /// In uz, this message translates to:
  /// **'Email yoki parol notoʻgʻri'**
  String get authWrongCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In uz, this message translates to:
  /// **'Bu email allaqachon roʻyxatdan oʻtgan'**
  String get authEmailInUse;

  /// No description provided for @authNetwork.
  ///
  /// In uz, this message translates to:
  /// **'Internet aloqasi yoʻq'**
  String get authNetwork;

  /// No description provided for @authTimeout.
  ///
  /// In uz, this message translates to:
  /// **'Server javob bermadi. Internetni tekshirib, qayta urinib koʻring'**
  String get authTimeout;

  /// No description provided for @authUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi. Qayta urinib koʻring'**
  String get authUnknown;

  /// No description provided for @storeSelectTitle.
  ///
  /// In uz, this message translates to:
  /// **'Doʻkon'**
  String get storeSelectTitle;

  /// No description provided for @createStore.
  ///
  /// In uz, this message translates to:
  /// **'Doʻkon yaratish'**
  String get createStore;

  /// No description provided for @storeName.
  ///
  /// In uz, this message translates to:
  /// **'Doʻkon nomi'**
  String get storeName;

  /// No description provided for @joinStore.
  ///
  /// In uz, this message translates to:
  /// **'Kod orqali qoʻshilish'**
  String get joinStore;

  /// No description provided for @storeCode.
  ///
  /// In uz, this message translates to:
  /// **'Doʻkon kodi'**
  String get storeCode;

  /// No description provided for @storeNotFound.
  ///
  /// In uz, this message translates to:
  /// **'Bunday kodli doʻkon topilmadi'**
  String get storeNotFound;

  /// No description provided for @myStores.
  ///
  /// In uz, this message translates to:
  /// **'Mening doʻkonlarim'**
  String get myStores;

  /// No description provided for @logout.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get logout;

  /// No description provided for @totalDebt.
  ///
  /// In uz, this message translates to:
  /// **'Jami qarz'**
  String get totalDebt;

  /// No description provided for @search.
  ///
  /// In uz, this message translates to:
  /// **'Ism yoki telefon boʻyicha qidirish'**
  String get search;

  /// No description provided for @sortByAmount.
  ///
  /// In uz, this message translates to:
  /// **'Summa boʻyicha'**
  String get sortByAmount;

  /// No description provided for @sortByActivity.
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi harakat boʻyicha'**
  String get sortByActivity;

  /// No description provided for @sortByName.
  ///
  /// In uz, this message translates to:
  /// **'Ism boʻyicha'**
  String get sortByName;

  /// No description provided for @onlyWithDebt.
  ///
  /// In uz, this message translates to:
  /// **'Faqat qarzi borlar'**
  String get onlyWithDebt;

  /// No description provided for @showArchived.
  ///
  /// In uz, this message translates to:
  /// **'Arxivdagilar'**
  String get showArchived;

  /// No description provided for @noDebtors.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha qarzdorlar yoʻq'**
  String get noDebtors;

  /// No description provided for @addDebtor.
  ///
  /// In uz, this message translates to:
  /// **'Qarzdor qoʻshish'**
  String get addDebtor;

  /// No description provided for @editDebtor.
  ///
  /// In uz, this message translates to:
  /// **'Qarzdorni tahrirlash'**
  String get editDebtor;

  /// No description provided for @name.
  ///
  /// In uz, this message translates to:
  /// **'Ism'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @note.
  ///
  /// In uz, this message translates to:
  /// **'Izoh'**
  String get note;

  /// No description provided for @save.
  ///
  /// In uz, this message translates to:
  /// **'Saqlash'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In uz, this message translates to:
  /// **'Oʻchirish'**
  String get delete;

  /// No description provided for @archive.
  ///
  /// In uz, this message translates to:
  /// **'Arxivga'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In uz, this message translates to:
  /// **'Arxivdan chiqarish'**
  String get unarchive;

  /// No description provided for @archived.
  ///
  /// In uz, this message translates to:
  /// **'Arxivda'**
  String get archived;

  /// No description provided for @balance.
  ///
  /// In uz, this message translates to:
  /// **'Qoldiq'**
  String get balance;

  /// No description provided for @addDebt.
  ///
  /// In uz, this message translates to:
  /// **'+ Qarz'**
  String get addDebt;

  /// No description provided for @addPayment.
  ///
  /// In uz, this message translates to:
  /// **'− Toʻlov'**
  String get addPayment;

  /// No description provided for @debt.
  ///
  /// In uz, this message translates to:
  /// **'Qarz'**
  String get debt;

  /// No description provided for @payment.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlov'**
  String get payment;

  /// No description provided for @history.
  ///
  /// In uz, this message translates to:
  /// **'Tarix'**
  String get history;

  /// No description provided for @noEntries.
  ///
  /// In uz, this message translates to:
  /// **'Hali yozuvlar yoʻq'**
  String get noEntries;

  /// No description provided for @amount.
  ///
  /// In uz, this message translates to:
  /// **'Summa'**
  String get amount;

  /// No description provided for @date.
  ///
  /// In uz, this message translates to:
  /// **'Sana'**
  String get date;

  /// No description provided for @invalidAmount.
  ///
  /// In uz, this message translates to:
  /// **'Summani toʻgʻri kiriting'**
  String get invalidAmount;

  /// No description provided for @overpayTitle.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlov qarzdan katta'**
  String get overpayTitle;

  /// No description provided for @overpayMessage.
  ///
  /// In uz, this message translates to:
  /// **'Toʻlov qoldiqdan {extra} soʻm koʻp. Doʻkon xaridorga qarzdor boʻlib qoladi. Davom etasizmi?'**
  String overpayMessage(String extra);

  /// No description provided for @continueAction.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get continueAction;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yozuvni oʻchirish'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryMessage.
  ///
  /// In uz, this message translates to:
  /// **'Bu yozuv oʻchiriladi va qoldiq qayta hisoblanadi. Davom etasizmi?'**
  String get deleteEntryMessage;

  /// No description provided for @byUser.
  ///
  /// In uz, this message translates to:
  /// **'Yozdi: {name}'**
  String byUser(String name);

  /// No description provided for @storeOwesCustomer.
  ///
  /// In uz, this message translates to:
  /// **'Doʻkon xaridorga qarzdor'**
  String get storeOwesCustomer;

  /// No description provided for @remind.
  ///
  /// In uz, this message translates to:
  /// **'Eslatish'**
  String get remind;

  /// No description provided for @remindSms.
  ///
  /// In uz, this message translates to:
  /// **'SMS'**
  String get remindSms;

  /// No description provided for @remindShare.
  ///
  /// In uz, this message translates to:
  /// **'Telegram / boshqa'**
  String get remindShare;

  /// No description provided for @remindCall.
  ///
  /// In uz, this message translates to:
  /// **'Qoʻngʻiroq'**
  String get remindCall;

  /// No description provided for @noPhone.
  ///
  /// In uz, this message translates to:
  /// **'Telefon raqami koʻrsatilmagan'**
  String get noPhone;

  /// No description provided for @reports.
  ///
  /// In uz, this message translates to:
  /// **'Hisobotlar'**
  String get reports;

  /// No description provided for @periodToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun'**
  String get periodToday;

  /// No description provided for @periodWeek.
  ///
  /// In uz, this message translates to:
  /// **'Hafta'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In uz, this message translates to:
  /// **'Oy'**
  String get periodMonth;

  /// No description provided for @periodCustom.
  ///
  /// In uz, this message translates to:
  /// **'Tanlash'**
  String get periodCustom;

  /// No description provided for @lent.
  ///
  /// In uz, this message translates to:
  /// **'Qarzga berildi'**
  String get lent;

  /// No description provided for @repaid.
  ///
  /// In uz, this message translates to:
  /// **'Qaytarildi'**
  String get repaid;

  /// No description provided for @outstanding.
  ///
  /// In uz, this message translates to:
  /// **'Jami qoldiq'**
  String get outstanding;

  /// No description provided for @topDebtors.
  ///
  /// In uz, this message translates to:
  /// **'Eng katta qarzdorlar'**
  String get topDebtors;

  /// No description provided for @exportExcel.
  ///
  /// In uz, this message translates to:
  /// **'Excel'**
  String get exportExcel;

  /// No description provided for @exportPdf.
  ///
  /// In uz, this message translates to:
  /// **'PDF'**
  String get exportPdf;

  /// No description provided for @reportTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qarzlar hisoboti'**
  String get reportTitle;

  /// No description provided for @period.
  ///
  /// In uz, this message translates to:
  /// **'Davr'**
  String get period;

  /// No description provided for @summary.
  ///
  /// In uz, this message translates to:
  /// **'Umumiy'**
  String get summary;

  /// No description provided for @debtorsSheet.
  ///
  /// In uz, this message translates to:
  /// **'Qarzdorlar'**
  String get debtorsSheet;

  /// No description provided for @settings.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get language;

  /// No description provided for @members.
  ///
  /// In uz, this message translates to:
  /// **'Sotuvchilar'**
  String get members;

  /// No description provided for @codeCopied.
  ///
  /// In uz, this message translates to:
  /// **'Kod nusxalandi'**
  String get codeCopied;

  /// No description provided for @copy.
  ///
  /// In uz, this message translates to:
  /// **'Nusxalash'**
  String get copy;

  /// No description provided for @reminderTemplate.
  ///
  /// In uz, this message translates to:
  /// **'Eslatma matni'**
  String get reminderTemplate;

  /// No description provided for @reminderTemplateHint.
  ///
  /// In uz, this message translates to:
  /// **'[ism], [do\'kon], [summa] oʻrniga qiymatlar qoʻyiladi'**
  String get reminderTemplateHint;

  /// No description provided for @switchStore.
  ///
  /// In uz, this message translates to:
  /// **'Doʻkonni almashtirish'**
  String get switchStore;

  /// No description provided for @loading.
  ///
  /// In uz, this message translates to:
  /// **'Yuklanmoqda...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik: {message}'**
  String error(String message);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'uz':
      {
        switch (locale.scriptCode) {
          case 'Cyrl':
            return AppLocalizationsUzCyrl();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
