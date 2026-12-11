// Shows one widget inside a MaterialApp with FairGram's theme and strings,
// for widget tests of the shared widgets.

import 'package:fairgram/core/theme.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpInApp(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  Locale locale = const Locale('en'),
  double width = 400,

  /// False for widgets that never stop moving, such as a spinner.
  bool settle = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: locale,
      // The same languages helpers as the app (main.dart).
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: Padding(padding: const EdgeInsets.all(8), child: child),
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}
