import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Locales the app supports: Uzbek Latin (default), Uzbek Cyrillic, Russian.
const List<Locale> appLocales = [
  Locale('uz'),
  Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
  Locale('ru'),
];

final List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// Stable string tag for persisting a locale: `uz`, `uz_Cyrl` or `ru`.
String localeTag(Locale locale) {
  if (locale.languageCode == 'ru') return 'ru';
  if (locale.languageCode == 'uz' && locale.scriptCode == 'Cyrl') {
    return 'uz_Cyrl';
  }
  return 'uz';
}

/// Parses a tag from [localeTag]; unknown tags fall back to Uzbek Latin.
Locale localeFromTag(String? tag) {
  switch (tag) {
    case 'ru':
      return appLocales[2];
    case 'uz_Cyrl':
      return appLocales[1];
    default:
      return appLocales[0];
  }
}
