import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'data/app_config.dart';
import 'data/language_choice.dart';
import 'data/models.dart';
import 'data/providers.dart';
import 'data/supabase_repositories.dart';
import 'l10n/app_localizations.dart';
import 'widgets/theme_toggle.dart';

Future<void> main() async {
  // Needed before any plugin (here Supabase's login storage) is used.
  WidgetsFlutterBinding.ensureInitialized();

  // Started only with a filled-in env.json; without one the app runs on the
  // fake repositories.
  Profile? savedProfile;
  if (AppConfig.hasSupabase) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    // Supabase remembers a login across a page reload or app restart; the
    // person's name, role and language are read again here.
    final client = Supabase.instance.client;
    savedProfile = await loadSavedProfile(
      client.auth.currentUser?.id,
      (id) => fetchProfileRow(client, id),
    );
  }

  // The language picked with the globe button last time (null if none),
  // read before the first screen so it opens in that language.
  final savedLanguage = await loadSavedLanguage();

  // ProviderScope holds every Riverpod provider's value for the whole app.
  runApp(
    ProviderScope(
      overrides: [
        savedLanguageProvider.overrideWithValue(savedLanguage),
        savedProfileProvider.overrideWithValue(savedProfile),
      ],
      child: const FairGramApp(),
    ),
  );
}

/// The screen language for [profile]: the logged-in person's own language
/// (`en`, `kn` or `hi`). Null before login, or for a language the app has
/// no text for; Flutter then uses the device's language, and English when
/// the device's language isn't one of ours.
Locale? appLocaleFor(Profile? profile) {
  if (profile == null) return null;
  final wanted = Locale(profile.language);
  final supported = AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == wanted.languageCode,
  );
  return supported ? wanted : null;
}

class FairGramApp extends ConsumerStatefulWidget {
  const FairGramApp({super.key});

  @override
  ConsumerState<FairGramApp> createState() => _FairGramAppState();
}

/// Keeps the screen language in step with whoever is logged in.
///
/// Every log in, log out and Switch role ends by opening another screen, and
/// the router tells its listeners about every screen change. So on each
/// change the app looks at the logged-in profile again, with no change to the
/// repositories. The router can announce a change while Flutter is still
/// building (the very first screen), so the language is switched just after
/// that frame, and only when it actually changes.
class _FairGramAppState extends ConsumerState<FairGramApp> {
  Locale? _locale;
  GoRouter? _listenedRouter;

  @override
  void initState() {
    super.initState();
    // Someone may be logged in already (a page reload): the first screen
    // opens in their language.
    _locale = appLocaleFor(ref.read(authRepositoryProvider).currentProfile);
  }

  void _onRouteChanged() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final next = appLocaleFor(
        ref.read(authRepositoryProvider).currentProfile,
      );
      if (next != _locale) setState(() => _locale = next);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _listenTo(GoRouter router) {
    if (identical(router, _listenedRouter)) return;
    _listenedRouter?.routerDelegate.removeListener(_onRouteChanged);
    router.routerDelegate.addListener(_onRouteChanged);
    _listenedRouter = router;
  }

  @override
  void dispose() {
    _listenedRouter?.routerDelegate.removeListener(_onRouteChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    _listenTo(router);
    // A language picked with the globe button wins over the profile's.
    final choice = ref.watch(languageChoiceProvider);
    final locale = choice != null ? Locale(choice) : _locale;
    return _app(router, locale, ref.watch(themeModeProvider));
  }

  Widget _app(GoRouter router, Locale? locale, ThemeMode themeMode) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // The picked language, else the logged-in person's; null = the
      // device's language.
      locale: locale,
      // Light and dark looks; themeMode starts as "follow the device" and
      // the sun/moon button in the app bars switches it.
      theme: buildAppTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: themeMode,
      routerConfig: router,
      // Our strings plus Flutter's own (back-button tooltips, dates) in
      // English, Kannada and Hindi.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
    );
  }
}
