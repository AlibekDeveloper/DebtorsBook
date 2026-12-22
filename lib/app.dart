import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/locale_controller.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'providers.dart';
import 'router.dart';

class QarzdorlarApp extends ConsumerWidget {
  const QarzdorlarApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(localeProvider),
      supportedLocales: appLocales,
      localizationsDelegates: appLocalizationsDelegates,
      localeResolutionCallback: (device, supported) {
        if (device?.languageCode == 'ru') return appLocales[2];
        if (device?.languageCode == 'uz' && device?.scriptCode == 'Cyrl') {
          return appLocales[1];
        }
        return appLocales[0];
      },
      routerConfig: ref.watch(routerProvider),
    );
  }
}
