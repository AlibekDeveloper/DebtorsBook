# Qarzdorlar

Do'kon qarzdorlari daftari — Flutter ilovasi (Android va iPhone).
Приложение для учёта долгов покупателей магазина (Android и iPhone).

- Несколько продавцов ведут один общий список должников (Firebase).
- Работает без интернета, синхронизируется при появлении сети.
- Долги и оплаты (в том числе частичные), история с автором каждой записи.
- Напоминание должнику: SMS, Telegram/другие мессенджеры, звонок.
- Отчёты за период, выгрузка в Excel и PDF.
- Языки: oʻzbekcha (lotin), ўзбекча (кирилл), русский.

## Запуск

### 1. Инструменты

- [Flutter](https://docs.flutter.dev/get-started/install) (stable, 3.50+)
- Android Studio или Android SDK (для Android), Xcode (для iPhone, только macOS)

```bash
flutter pub get
```

### 2. Firebase

У приложения две версии, каждая со своим проектом Firebase:

| Версия | Проект Firebase | ID приложения | Файл настроек (не в git) |
|---|---|---|---|
| `demo` | `debtorsbookdemo` | `uz.qarzdorlar.app.demo` | `lib/firebase_options_demo.dart` |
| `prod` | `qarzdorlar-9e60b` | `uz.qarzdorlar.app` | `lib/firebase_options.dart` |

Обе версии можно установить на один телефон. Сборка без указания версии
обращается к демо, чтобы тестовые данные не попали в продакшен.

В каждом проекте должны быть включены **Authentication → Email/Password**
и создана база **Firestore**.

Настройки берутся из Dart-файлов, поэтому плагин `google-services` и файл
`google-services.json` не нужны. Если `flutterfire configure` добавил их
в `android/`, отмените эти изменения.

Правила безопасности и индексы (сначала демо, потом продакшен):

```bash
firebase deploy --only firestore --project demo
firebase deploy --only firestore --project prod
```

> Без Firebase проект всё равно собирается и тестируется: скопируйте
> `lib/firebase_options.example.dart` в `lib/firebase_options.dart`
> и в `lib/firebase_options_demo.dart`.

### 3. Запуск и сборка

```bash
flutter run --flavor demo                 # демо на телефоне или эмуляторе
flutter build apk --release --flavor demo # app-demo-release.apk
flutter build apk --release --flavor prod # app-prod-release.apk
```

> **Windows:** держите проект по короткому пути (например, `C:\src\qarzdorlar`).
> Компилятор шейдеров Flutter не поддерживает пути длиннее 260 символов,
> а Kotlin не собирает проект с диска, подключённого через `subst`.

> **iPhone:** схемы Xcode для `demo` и `prod` ещё не настроены (нужен macOS).
> До этого сборка для iPhone обращается к демо-проекту.

## Тесты

```bash
flutter analyze
flutter test
```

## Как устроено

| Папка | Что внутри |
|---|---|
| `lib/core/` | суммы, телефоны, код магазина, тема, языки |
| `lib/data/` | модели и работа с Firestore |
| `lib/features/` | экраны: вход, магазин, должники, записи, отчёты, напоминания, настройки |
| `lib/l10n/` | переводы (`app_uz.arb`, `app_uz_Cyrl.arb`, `app_ru.arb`) |
| `firestore.rules` | доступ к данным магазина только для его продавцов |

Данные в Firestore:

```
users/{uid}
storeCodes/{code}                       -> storeId
stores/{storeId}                        name, code, reminderTemplate
stores/{storeId}/members/{uid}
stores/{storeId}/debtors/{id}           name, phone, balance, archived
stores/{storeId}/debtors/{id}/entries/{id}  type, amount, date, createdByName
```

Остаток долга меняется только пакетной записью с `FieldValue.increment`, поэтому
одновременные записи нескольких продавцов и работа без сети не теряют данные.

Шаблон напоминания поддерживает подстановки `[ism]`, `[do'kon]`, `[summa]`.

Дизайн: [docs/superpowers/specs/2026-12-22-qarzdorlar-design.md](docs/superpowers/specs/2026-12-22-qarzdorlar-design.md)
