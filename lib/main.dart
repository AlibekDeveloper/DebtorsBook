import 'package:material_ui/material_ui.dart';

import 'core/locale_controller.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const QarzdorlarApp());
}

class QarzdorlarApp extends StatelessWidget {
  const QarzdorlarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      supportedLocales: appLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Builder(
        builder: (context) =>
            Scaffold(body: Center(child: Text(AppLocalizations.of(context).appTitle))),
      ),
    );
  }
}
