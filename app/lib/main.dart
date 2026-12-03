import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';

void main() {
  // ProviderScope holds every Riverpod provider's value for the whole app.
  runApp(const ProviderScope(child: FairGramApp()));
}

class FairGramApp extends ConsumerWidget {
  const FairGramApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildAppTheme(),
      routerConfig: router,
      // Our strings plus Flutter's own (back-button tooltips, dates) in
      // English, Kannada and Hindi. The phone's language picks one.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
    );
  }
}
