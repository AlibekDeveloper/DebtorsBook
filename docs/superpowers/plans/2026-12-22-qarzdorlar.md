# Qarzdorlar Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Flutter app (Android + iOS) for shops to track customer debts, shared between several sellers via Firebase.

**Architecture:** Feature folders under `lib/features/`, Firestore access isolated in repositories under `lib/data/` (constructor takes `FirebaseFirestore` so tests use `fake_cloud_firestore`), pure logic in `lib/core/`. Riverpod providers wire repositories to UI; go_router handles auth/store gating.

**Tech Stack:** Flutter (stable), firebase_core, firebase_auth, cloud_firestore, flutter_riverpod, go_router, intl, flutter_localizations (ARB), url_launcher, share_plus, path_provider, excel, pdf; dev: flutter_test, fake_cloud_firestore, firebase_auth_mocks, flutter_lints.

**Spec:** `docs/superpowers/specs/2026-12-22-qarzdorlar-design.md`

## Global Constraints

- App name shown to users: `Qarzdorlar`; Android applicationId / iOS bundle id: `uz.qarzdorlar.app`.
- Money is `int` so'm, always `> 0` in entries; display format `1 250 000 so'm` (narrow no-break space U+202F not required — plain space).
- Locales: `uz` (Latin, default), `uz_Cyrl`, `ru`. No hard-coded user-facing strings outside ARB files.
- Balance changes ONLY via `WriteBatch` + `FieldValue.increment`; never Firestore transactions (must work offline).
- Store code: 6 chars from alphabet `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`.
- Firebase config files (`lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) are gitignored; commit `lib/firebase_options.example.dart`.
- Debtors are archived (`archived: true`), never deleted.
- Firestore paths and field names exactly as in the spec's «Данные» section.

## Review Focus

1. Amount typed as `1 200 000`, `1200000`, with leading zeros, or empty/0 → parsed to int or rejected; never stored as 0 or negative. (Task 2)
2. Payment greater than balance → allowed after warning, balance goes negative and displays with a minus sign. (Task 3, Task 7)
3. Join with unknown, lowercase, or already-joined code → clear error / idempotent, no duplicate member or storeId. (Task 3)
4. PDF export with Cyrillic and `oʻ gʻ` names renders text, not boxes. (Task 4 — embed Noto Sans)
5. Phone stored as `90 123 45 67` or `+998901234567` → sms/tel links use normalized `+998XXXXXXXXX`. (Task 5)

---

### Task 1: Project scaffold

**Files:**
- Create: Flutter project in repo root (`flutter create --org uz.qarzdorlar --project-name qarzdorlar --platforms android,ios .`), `analysis_options.yaml`, `l10n.yaml`, `lib/l10n/app_uz.arb`, `app_uz_Cyrl.arb`, `app_ru.arb`, `lib/firebase_options.example.dart`, `.gitignore` additions, `README.md`
- Test: `test/smoke_test.dart`

- [ ] Step 1: create project, add dependencies listed in Tech Stack, `generate: true` in pubspec, l10n.yaml (`arb-dir: lib/l10n`, `template-arb-file: app_uz.arb`, `output-localization-file: app_localizations.dart`).
- [ ] Step 1b: `lib/firebase_options.example.dart` defines `DefaultFirebaseOptions.currentPlatform` with placeholder values; copy it locally to `lib/firebase_options.dart` (gitignored) so analyze/test/build work before the real Firebase project exists. README: `cp lib/firebase_options.example.dart lib/firebase_options.dart` or run `flutterfire configure`.
- [ ] Step 2: ARB files with at least `appTitle` = `Qarzdorlar` / `Қарздорлар` / `Qarzdorlar`.
- [ ] Step 3: smoke test pumps a `MaterialApp` with `AppLocalizations.delegate` for each of the 3 locales and finds the title.
- [ ] Step 4: `flutter analyze` → No issues; `flutter test` → PASS.
- [ ] Step 5: commit `chore: scaffold Flutter project`.

### Task 2: Core utilities

**Files:**
- Create: `lib/core/money.dart`, `lib/core/store_code.dart`, `lib/core/phone.dart`
- Test: `test/core/money_test.dart`, `test/core/store_code_test.dart`, `test/core/phone_test.dart`

**Interfaces — Produces:**
- `String formatSum(int amount)` → `"1 250 000 so'm"`, negative `"-50 000 so'm"`
- `String formatAmount(int amount)` → `"1 250 000"`
- `int? parseAmount(String input)` → strips spaces/commas/dots; null if empty, non-digit, or `<= 0`
- `String generateStoreCode([Random? random])`; `bool isValidStoreCode(String)`; `String normalizeStoreCode(String)` (trim + uppercase)
- `String? normalizePhone(String input)` → `+998XXXXXXXXX` for 9-digit local, 12-digit with 998, or already `+998…`; otherwise null

- [ ] Step 1: tests: `formatSum(1250000) == "1 250 000 so'm"`, `formatSum(0) == "0 so'm"`, `formatSum(-50000) == "-50 000 so'm"`; `parseAmount("1 200 000") == 1200000`, `parseAmount("007") == 7`, `parseAmount("") == null`, `parseAmount("0") == null`, `parseAmount("12a") == null`; code length 6, all chars in alphabet, `isValidStoreCode("abc")==false`, `normalizeStoreCode(" ab3k9z ")=="AB3K9Z"`; `normalizePhone("90 123 45 67")=="+998901234567"`, `normalizePhone("998901234567")=="+998901234567"`, `normalizePhone("123")==null`.
- [ ] Step 2: run → FAIL. Step 3: implement. Step 4: run → PASS.
- [ ] Step 5: commit `feat: money, store code and phone helpers`.

### Task 3: Models and repositories

**Files:**
- Create: `lib/data/models.dart` (`Store`, `Member`, `Debtor`, `Entry`, `EntryType {debt, payment}`, `AppUser`), `lib/data/store_repository.dart`, `lib/data/debtor_repository.dart`, `lib/data/entry_repository.dart`, `lib/data/user_repository.dart`
- Test: `test/data/store_repository_test.dart`, `test/data/debtor_repository_test.dart`, `test/data/entry_repository_test.dart`

**Interfaces — Produces** (each repository constructor: `(FirebaseFirestore db)`):
- Models have `fromDoc(DocumentSnapshot)` and `toMap()`; `Entry.signedAmount` = `+amount` for debt, `-amount` for payment.
- `UserRepository`: `Future<void> ensureUser(String uid, String name, String email)`, `Stream<AppUser?> watch(String uid)`, `Future<void> setActiveStore(String uid, String storeId)`
- `StoreRepository`: `Future<Store> createStore({required String uid, required String userName, required String email, required String name})` (generates unique code via `storeCodes` lookup, writes store + storeCodes + member + users.storeIds/activeStoreId in one batch); `Future<Store> joinByCode({uid, userName, email, required String code})` throws `StoreNotFoundException`; joining twice is a no-op returning the store; `Stream<List<Store>> watchStores(List<String> ids)`; `Stream<List<Member>> watchMembers(String storeId)`; `Future<void> updateReminderTemplate(String storeId, String? template)`
- `DebtorRepository`: `Future<String> addDebtor(String storeId, {required String name, String? phone, String? note, required String uid})`, `Future<void> updateDebtor(String storeId, String debtorId, {String? name, String? phone, String? note})`, `Future<void> setArchived(String storeId, String debtorId, bool archived)`, `Stream<List<Debtor>> watchDebtors(String storeId)`, `Stream<Debtor?> watchDebtor(String storeId, String debtorId)`
- `EntryRepository`: `Future<void> addEntry({required String storeId, required String debtorId, required EntryType type, required int amount, String? note, required DateTime date, required String uid, required String userName})` (asserts amount > 0; batch: entry doc + `balance: increment(signed)` + `lastActivityAt`); `Future<void> deleteEntry(Entry e)` (batch: delete + `increment(-signed)`); `Stream<List<Entry>> watchEntries(String storeId, String debtorId)` (date desc); `Future<List<Entry>> entriesBetween(String storeId, DateTime from, DateTime to)` (collectionGroup `entries`, `storeId ==`, date range)

- [ ] Step 1: tests (fake_cloud_firestore): createStore writes `storeCodes/{code}.storeId` and member and user.activeStoreId; joinByCode with lowercase code succeeds; unknown code throws `StoreNotFoundException`; double join leaves `storeIds` length 1; debt 100000 then payment 30000 → balance 70000; payment 150000 on balance 100000 → balance -50000; deleteEntry of the payment → balance back to 100000; entry has `createdBy == uid`, `storeId`; `entriesBetween` excludes entries outside range; addDebtor stores normalized phone.
- [ ] Step 2: run → FAIL. Step 3: implement. Step 4: run → PASS.
- [ ] Step 5: commit `feat: Firestore models and repositories`.

### Task 4: Reports and export

**Files:**
- Create: `lib/features/reports/report.dart`, `lib/features/reports/export_excel.dart`, `lib/features/reports/export_pdf.dart`, `assets/fonts/NotoSans-Regular.ttf`, `assets/fonts/NotoSans-Bold.ttf`
- Test: `test/features/reports/report_test.dart`, `test/features/reports/export_test.dart`

**Interfaces — Produces:**
- `class Report { int lent; int repaid; int totalOutstanding; List<Debtor> topDebtors; DateTime from; DateTime to; }`
- `Report buildReport({required List<Entry> entries, required List<Debtor> debtors, required DateTime from, required DateTime to, int top = 10})` — lent = sum debt amounts in range, repaid = sum payments in range, totalOutstanding = sum of positive balances of non-archived debtors, top = non-archived sorted by balance desc, balance > 0.
- `List<int> buildExcel(Report r, List<Debtor> debtors, AppLocalizations l)` — sheet 1 summary, sheet 2 debtors (name, phone, balance).
- `Future<Uint8List> buildPdf(Report r, AppLocalizations l, {required String storeName})` — uses embedded Noto Sans.
- `Future<void> shareFile(List<int> bytes, String fileName)` — writes to temp dir, `Share.shareXFiles`.

- [ ] Step 1: tests: buildReport with mixed entries/dates gives exact lent/repaid; archived and negative-balance debtors excluded from outstanding and top; buildExcel returns non-empty bytes that `Excel.decodeBytes` parses with 2 sheets; buildPdf with name `Oʻgʻiloy Қодирова` returns bytes starting with `%PDF`.
- [ ] Step 2: FAIL. Step 3: implement (pubspec `assets/fonts/`). Step 4: PASS.
- [ ] Step 5: commit `feat: reports with Excel and PDF export`.

### Task 5: Reminder

**Files:**
- Create: `lib/features/reminder/reminder.dart`
- Test: `test/features/reminder/reminder_test.dart`

**Interfaces — Produces:**
- `String renderReminder(String template, {required String name, required String store, required int amount})` — replaces `{ism}`, `{do'kon}`, `{summa}` (summa via `formatAmount`).
- `Uri? smsUri(String? phone, String body)`, `Uri? telUri(String? phone)` — null if `normalizePhone` fails.
- Default templates come from ARB key `reminderDefault` (uz: `Assalomu alaykum, {ism}! {do'kon} do'konidan qarzingiz: {summa} so'm.`).

- [ ] Step 1: tests: render replaces all placeholders; `smsUri("90 123 45 67","hi").toString()` starts with `sms:+998901234567`; `telUri("abc") == null`.
- [ ] Step 2: FAIL. Step 3: implement. Step 4: PASS. Step 5: commit `feat: reminder text and links`.

### Task 6: App shell, auth and store selection

**Files:**
- Create: `lib/main.dart`, `lib/app.dart`, `lib/providers.dart`, `lib/router.dart`, `lib/core/theme.dart`, `lib/core/locale_controller.dart`, `lib/features/auth/login_screen.dart`, `lib/features/auth/register_screen.dart`, `lib/features/store/store_select_screen.dart`
- Test: `test/features/auth/login_screen_test.dart`, `test/router_test.dart`

**Interfaces:**
- Consumes: Task 3 repositories.
- Produces providers: `firestoreProvider`, `authProvider`, `authStateProvider` (`Stream<User?>`), `appUserProvider`, `activeStoreIdProvider` (`String?`), `currentStoreProvider`, `userRepositoryProvider`, `storeRepositoryProvider`, `debtorRepositoryProvider`, `entryRepositoryProvider`, `localeProvider` (persisted in `users/{uid}.locale`, default `uz`).
- Routes: `/login`, `/register`, `/store`, `/` (debtors), `/debtor/:id`, `/debtor/:id/entry?type=debt|payment`, `/reports`, `/settings`. Redirect: no user → `/login`; user without activeStoreId → `/store`.
- Theme: Material 3, seed color `Color(0xFF2E7D32)`, light + dark.
- Firestore offline persistence enabled (`Settings(persistenceEnabled: true)`).

- [ ] Step 1: tests: router redirects unauthenticated to `/login`, authenticated without store to `/store`; login screen shows validation error for empty email; wrong password shows localized error (firebase_auth_mocks).
- [ ] Step 2: FAIL. Step 3: implement (main initializes Firebase from `firebase_options.dart`). Step 4: PASS.
- [ ] Step 5: commit `feat: auth, store selection and routing`.

### Task 7: Debtors, debtor card, entry form

**Files:**
- Create: `lib/features/debtors/debtors_screen.dart`, `debtor_form_sheet.dart`, `debtor_screen.dart`, `lib/features/entries/entry_form_screen.dart`, `lib/features/reminder/reminder_sheet.dart`
- Test: `test/features/debtors/debtors_screen_test.dart`, `test/features/entries/entry_form_test.dart`

- [ ] Step 1: tests: list shows total outstanding and sorts by balance desc; search by name substring and phone digits filters; filter "only with debt" hides zero balance; entry form rejects `0`/empty with error and saves `1 200 000` as 1200000; payment over balance shows warning dialog and saves after confirm; debtor screen shows history with author name and minus-signed negative balance.
- [ ] Step 2: FAIL. Step 3: implement (sort options: amount, last activity, name). Step 4: PASS.
- [ ] Step 5: commit `feat: debtors list, debtor card and entries`.

### Task 8: Reports and settings screens, full translations

**Files:**
- Create: `lib/features/reports/reports_screen.dart`, `lib/features/settings/settings_screen.dart`
- Modify: all three ARB files (complete translations for every string used)
- Test: `test/features/settings/settings_screen_test.dart`, `test/l10n_test.dart`

- [ ] Step 1: tests: settings shows store code and copies it; switching locale to `ru` changes title texts; every key in `app_uz.arb` exists in `app_uz_Cyrl.arb` and `app_ru.arb`; reports screen period chips (today/week/month/custom) change totals.
- [ ] Step 2: FAIL. Step 3: implement. Step 4: PASS.
- [ ] Step 5: commit `feat: reports and settings screens, translations`.

### Task 9: Security rules, indexes, README

**Files:**
- Create: `firestore.rules`, `firestore.indexes.json`, `firebase.json`
- Modify: `README.md` (setup: Flutter, Firebase project, enable Email/Password + Firestore, `flutterfire configure`, `firebase deploy --only firestore`)

- [ ] Step 1: rules per spec «Безопасность»: member-only access to `stores/{storeId}/**`; self-join validated against `storeCodes`; entry create requires `createdBy == request.auth.uid`, `amount is int && amount > 0`; collection-group `entries` read for members of `resource.data.storeId`; `users/{uid}` self only; `storeCodes` readable by signed-in users, create only.
- [ ] Step 2: index: collectionGroup `entries` — `storeId ASC, date ASC`.
- [ ] Step 3: `flutter analyze` + `flutter test` → all PASS; build `flutter build apk --debug` succeeds once `firebase_options.dart` exists (otherwise note in README).
- [ ] Step 4: commit `feat: Firestore rules, indexes and setup docs`.
