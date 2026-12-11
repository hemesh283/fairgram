import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/app_config.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  // Needed before any plugin (here Supabase's login storage) is used.
  WidgetsFlutterBinding.ensureInitialized();

  // Started only with a filled-in env.json; without one the app runs on the
  // fake repositories.
  if (AppConfig.hasSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  }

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
