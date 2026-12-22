// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Qarzdorlar';

  @override
  String get languageName => 'Русский';

  @override
  String get email => 'Email';

  @override
  String get password => 'Пароль';

  @override
  String get yourName => 'Ваше имя';

  @override
  String get login => 'Войти';

  @override
  String get register => 'Зарегистрироваться';

  @override
  String get noAccount => 'Нет аккаунта? Зарегистрируйтесь';

  @override
  String get haveAccount => 'Уже есть аккаунт? Войдите';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get resetEmailSent => 'Ссылка для сброса пароля отправлена на email';

  @override
  String get fieldRequired => 'Обязательное поле';

  @override
  String get invalidEmail => 'Неверный email';

  @override
  String get passwordTooShort => 'Пароль должен быть не короче 6 символов';

  @override
  String get authWrongCredentials => 'Неверный email или пароль';

  @override
  String get authEmailInUse => 'Этот email уже зарегистрирован';

  @override
  String get authNetwork => 'Нет подключения к интернету';

  @override
  String get authTimeout =>
      'Сервер не ответил. Проверьте интернет и попробуйте ещё раз';

  @override
  String get authUnknown => 'Произошла ошибка. Попробуйте ещё раз';

  @override
  String get storeSelectTitle => 'Магазин';

  @override
  String get createStore => 'Создать магазин';

  @override
  String get storeName => 'Название магазина';

  @override
  String get joinStore => 'Присоединиться по коду';

  @override
  String get storeCode => 'Код магазина';

  @override
  String get storeNotFound => 'Магазин с таким кодом не найден';

  @override
  String get myStores => 'Мои магазины';

  @override
  String get logout => 'Выйти';

  @override
  String get totalDebt => 'Всего долгов';

  @override
  String get search => 'Поиск по имени или телефону';

  @override
  String get sortByAmount => 'По сумме';

  @override
  String get sortByActivity => 'По последней активности';

  @override
  String get sortByName => 'По имени';

  @override
  String get onlyWithDebt => 'Только с долгом';

  @override
  String get showArchived => 'Архив';

  @override
  String get noDebtors => 'Пока нет должников';

  @override
  String get addDebtor => 'Добавить должника';

  @override
  String get editDebtor => 'Редактировать должника';

  @override
  String get name => 'Имя';

  @override
  String get phone => 'Телефон';

  @override
  String get note => 'Комментарий';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get archive => 'В архив';

  @override
  String get unarchive => 'Вернуть из архива';

  @override
  String get archived => 'В архиве';

  @override
  String get balance => 'Остаток';

  @override
  String get addDebt => '+ Долг';

  @override
  String get addPayment => '− Оплата';

  @override
  String get debt => 'Долг';

  @override
  String get payment => 'Оплата';

  @override
  String get history => 'История';

  @override
  String get noEntries => 'Записей пока нет';

  @override
  String get amount => 'Сумма';

  @override
  String get date => 'Дата';

  @override
  String get invalidAmount => 'Введите корректную сумму';

  @override
  String get overpayTitle => 'Оплата больше долга';

  @override
  String overpayMessage(String extra) {
    return 'Оплата больше остатка на $extra сум. Магазин останется должен покупателю. Продолжить?';
  }

  @override
  String get continueAction => 'Продолжить';

  @override
  String get deleteEntryTitle => 'Удалить запись';

  @override
  String get deleteEntryMessage =>
      'Запись будет удалена, остаток пересчитается. Продолжить?';

  @override
  String byUser(String name) {
    return 'Записал: $name';
  }

  @override
  String get storeOwesCustomer => 'Магазин должен покупателю';

  @override
  String get remind => 'Напомнить';

  @override
  String get remindSms => 'SMS';

  @override
  String get remindShare => 'Telegram / другое';

  @override
  String get remindCall => 'Позвонить';

  @override
  String get noPhone => 'Номер телефона не указан';

  @override
  String get reports => 'Отчёты';

  @override
  String get periodToday => 'Сегодня';

  @override
  String get periodWeek => 'Неделя';

  @override
  String get periodMonth => 'Месяц';

  @override
  String get periodCustom => 'Выбрать';

  @override
  String get lent => 'Выдано в долг';

  @override
  String get repaid => 'Возвращено';

  @override
  String get outstanding => 'Общий остаток';

  @override
  String get topDebtors => 'Крупнейшие должники';

  @override
  String get exportExcel => 'Excel';

  @override
  String get exportPdf => 'PDF';

  @override
  String get reportTitle => 'Отчёт по долгам';

  @override
  String get period => 'Период';

  @override
  String get summary => 'Итоги';

  @override
  String get debtorsSheet => 'Должники';

  @override
  String get settings => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get members => 'Продавцы';

  @override
  String get codeCopied => 'Код скопирован';

  @override
  String get copy => 'Копировать';

  @override
  String get reminderTemplate => 'Текст напоминания';

  @override
  String get reminderTemplateHint =>
      'Вместо [ism], [do\'kon], [summa] подставятся значения';

  @override
  String get switchStore => 'Сменить магазин';

  @override
  String get loading => 'Загрузка...';

  @override
  String error(String message) {
    return 'Ошибка: $message';
  }
}
