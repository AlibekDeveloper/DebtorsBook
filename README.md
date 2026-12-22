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

1. Создайте проект в [Firebase Console](https://console.firebase.google.com/).
2. **Authentication → Sign-in method** → включите **Email/Password**.
3. **Firestore Database** → создайте базу (регион, например, `europe-west`).
4. Подключите приложение к проекту:

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<ваш-project-id> --platforms=android,ios
   ```

   Команда создаст `lib/firebase_options.dart`, `android/app/google-services.json`
   и `ios/Runner/GoogleService-Info.plist`. Эти файлы не хранятся в git.

5. Загрузите правила безопасности и индекс:

   ```bash
   firebase deploy --only firestore --project <ваш-project-id>
   ```

> Без Firebase проект всё равно собирается и тестируется:
> `cp lib/firebase_options.example.dart lib/firebase_options.dart`.

### 3. Запуск и сборка

```bash
flutter run                 # на подключённом телефоне или эмуляторе
flutter build apk --release # APK для Android
```

> **Windows:** держите проект по короткому пути (например, `C:\src\qarzdorlar`).
> Компилятор шейдеров Flutter не поддерживает пути длиннее 260 символов,
> а Kotlin не собирает проект с диска, подключённого через `subst`.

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
