// L1.1: the globe button picks the screen language. The pick wins over the
// profile language, is sent to the AI calls, and is remembered on the
// device (shared_preferences; faked here with setMockInitialValues).

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/language_choice.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/language_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final en = lookupAppLocalizations(const Locale('en'));
final kn = lookupAppLocalizations(const Locale('kn'));
final hi = lookupAppLocalizations(const Locale('hi'));
final ta = lookupAppLocalizations(const Locale('ta'));

/// Records the language every AI call receives.
class _SpyAi extends FakeAiRepository {
  _SpyAi(super.store);
  final calls = <(String call, String language)>[];

  @override
  Future<String> explainBalance(String jobId, String language) {
    calls.add(('explainBalance', language));
    return super.explainBalance(jobId, language);
  }

  @override
  Future<DisputeHelp> disputeHelp(String jobId, String language) {
    calls.add(('disputeHelp', language));
    return super.disputeHelp(jobId, language);
  }

  @override
  Future<Uri> readAloud(String entryId, String language) {
    calls.add(('readAloud', language));
    return super.readAloud(entryId, language);
  }
}

/// Starts the whole app. The demo profiles are as seeded: jeweller English,
/// karigar Kannada. [saved] is what main() read from the device.
Future<ProviderContainer> _startApp(
  WidgetTester tester, {
  FakeStore? store,
  String? saved,
  _SpyAi Function(FakeStore store)? ai,
}) async {
  final fakeStore = store ?? FakeStore(clock: () => DateTime(2026, 12, 11));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(fakeStore),
        savedLanguageProvider.overrideWithValue(saved),
        voiceEnabledProvider.overrideWithValue(true),
        if (ai != null) aiRepositoryProvider.overrideWithValue(ai(fakeStore)),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(FairGramApp)));
}

Future<void> _goHome(
  WidgetTester tester,
  ProviderContainer container,
  Role role,
) async {
  await container.read(authRepositoryProvider).signInAsDemo(role);
  container
      .read(routerProvider)
      .go(
        role == Role.jeweller ? AppRoutes.jewellerHome : AppRoutes.karigarHome,
      );
  await tester.pumpAndSettle();
}

/// Opens the sheet with the globe button and taps [name].
Future<void> _pick(WidgetTester tester, String name) async {
  await tester.tap(find.byType(LanguageButton));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

/// A store where A-214's returns are confirmed by both, so Reconcile shows
/// the explanation and "Help us settle".
Future<FakeStore> _agreedStore() async {
  final store = FakeStore(clock: () => DateTime(2026, 12, 11));
  final auth = FakeAuthRepository(store);
  final ledger = FakeLedgerRepository(store);
  await auth.signInAsDemo(Role.karigar);
  final jobId = store.jobs.single.id;
  for (final e in await ledger.waitingForMe()) {
    await ledger.confirm(e.id);
  }
  await ledger.addReturn(
    jobId,
    EntryKind.returnPiece,
    grossMg: 47700,
    purityPpt: 916,
  );
  await ledger.addReturn(
    jobId,
    EntryKind.returnScrap,
    grossMg: 550,
    purityPpt: 916,
  );
  await auth.signInAsDemo(Role.jeweller);
  for (final e in await ledger.waitingForMe()) {
    await ledger.confirm(e.id);
  }
  await auth.signOut();
  return store;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('the language sheet', () {
    testWidgets('lists every language in its own script, current one ticked', (
      tester,
    ) async {
      await _startApp(tester);
      expect(
        find.descendant(
          of: find.byType(LanguageButton),
          matching: find.text('EN'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byType(LanguageButton));
      await tester.pumpAndSettle();

      expect(find.text(en.languageSheetTitle), findsOneWidget);
      for (final name in ['English', 'ಕನ್ನಡ', 'हिन्दी', 'தமிழ்']) {
        expect(find.text(name), findsOneWidget);
      }
      final english = tester.widget<ListTile>(
        find.byKey(const ValueKey('language-en')),
      );
      expect(english.selected, isTrue);
      expect(
        tester
            .widget<ListTile>(find.byKey(const ValueKey('language-kn')))
            .selected,
        isFalse,
      );
    });

    testWidgets('the button and every row are at least 56 px tall', (
      tester,
    ) async {
      await _startApp(tester);
      expect(
        tester.getSize(find.byType(LanguageButton)).height,
        greaterThanOrEqualTo(56),
      );
      await tester.tap(find.byType(LanguageButton));
      await tester.pumpAndSettle();
      for (final code in availableLanguages()) {
        expect(
          tester.getSize(find.byKey(ValueKey('language-$code'))).height,
          greaterThanOrEqualTo(56),
        );
      }
    });

    testWidgets('only languages with screen text are offered', (tester) async {
      await _startApp(tester);
      await tester.tap(find.byType(LanguageButton));
      await tester.pumpAndSettle();
      for (final code in pickerLanguages) {
        expect(
          find.byKey(ValueKey('language-$code')),
          isSupportedLanguage(code) ? findsOneWidget : findsNothing,
        );
      }
    });
  });

  group('picking a language changes the screen text', () {
    testWidgets('on the login screen', (tester) async {
      await _startApp(tester);
      expect(find.text(en.tryAsKarigar), findsOneWidget);

      await _pick(tester, 'ಕನ್ನಡ');
      expect(find.text(kn.tryAsKarigar), findsOneWidget);
      expect(find.text('KN'), findsOneWidget);

      await _pick(tester, 'हिन्दी');
      expect(find.text(hi.tryAsKarigar), findsOneWidget);

      await _pick(tester, 'தமிழ்');
      expect(find.text(ta.tryAsKarigar), findsOneWidget);
      expect(find.text('TA'), findsOneWidget);
    });

    testWidgets("over the jeweller's English profile", (tester) async {
      final container = await _startApp(tester);
      await _goHome(tester, container, Role.jeweller);
      expect(find.text(en.jewellerHomeTitle), findsOneWidget);

      await _pick(tester, 'हिन्दी');
      expect(find.text(hi.jewellerHomeTitle), findsOneWidget);
    });

    testWidgets("over the karigar's Kannada profile, on a phone", (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final container = await _startApp(tester);
      await _goHome(tester, container, Role.karigar);
      expect(find.text(kn.karigarHomeTitle), findsOneWidget);

      await _pick(tester, 'English');
      expect(find.text(en.karigarHomeTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('with nothing picked the profile language still applies', (
      tester,
    ) async {
      final container = await _startApp(tester);
      await _goHome(tester, container, Role.karigar);
      expect(find.text(kn.karigarHomeTitle), findsOneWidget);
      expect(container.read(languageChoiceProvider), isNull);
    });
  });

  group('the AI calls receive the picked language', () {
    testWidgets('explainBalance and disputeHelp on Reconcile', (tester) async {
      late _SpyAi spy;
      final store = await _agreedStore();
      final container = await _startApp(
        tester,
        store: store,
        ai: (s) => spy = _SpyAi(s),
      );
      await _pick(tester, 'हिन्दी');
      await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
      container
          .read(routerProvider)
          .go(AppRoutes.jobReconcilePath(store.jobs.single.id));
      await tester.pumpAndSettle();

      // Reconcile is a lazy list: scroll until the button is built.
      final help = find.text(hi.helpUsSettleButton);
      await tester.scrollUntilVisible(
        help,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(help);
      await tester.pumpAndSettle();

      expect(spy.calls, [('explainBalance', 'hi'), ('disputeHelp', 'hi')]);
    });

    testWidgets('readAloud on the karigar home', (tester) async {
      late _SpyAi spy;
      final container = await _startApp(tester, ai: (s) => spy = _SpyAi(s));
      await _goHome(tester, container, Role.karigar);
      await _pick(tester, 'हिन्दी');

      final listen = find.text(hi.listenButton).first;
      await tester.ensureVisible(listen);
      await tester.tap(listen);
      await tester.pumpAndSettle();

      expect(spy.calls, [('readAloud', 'hi')]);
    });

    testWidgets('nothing picked: the profile language, as before', (
      tester,
    ) async {
      late _SpyAi spy;
      final container = await _startApp(tester, ai: (s) => spy = _SpyAi(s));
      await _goHome(tester, container, Role.karigar);

      final listen = find.text(kn.listenButton).first;
      await tester.ensureVisible(listen);
      await tester.tap(listen);
      await tester.pumpAndSettle();

      expect(spy.calls, [('readAloud', 'kn')]);
    });
  });

  group('the pick survives a restart', () {
    testWidgets('saved on the device and used on the next start', (
      tester,
    ) async {
      await _startApp(tester);
      await _pick(tester, 'ಕನ್ನಡ');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(languagePrefsKey), 'kn');

      // "Restart": main() reads the saved pick and starts a fresh app.
      final saved = await loadSavedLanguage();
      expect(saved, 'kn');
      await tester.pumpWidget(const SizedBox());
      final container = await _startApp(tester, saved: saved);
      expect(find.text(kn.tryAsKarigar), findsOneWidget);

      // It still wins over the jeweller's English profile.
      await _goHome(tester, container, Role.jeweller);
      expect(find.text(kn.jewellerHomeTitle), findsOneWidget);
    });

    test('nothing saved: null', () async {
      expect(await loadSavedLanguage(), isNull);
    });

    test('a saved language the app no longer offers is ignored', () async {
      SharedPreferences.setMockInitialValues({languagePrefsKey: 'fr'});
      expect(await loadSavedLanguage(), isNull);
    });

    test('AI language order: pick, then profile, then device', () {
      expect(resolveLanguage(), 'en'); // the test device is English
      expect(resolveLanguage(profileLanguage: 'kn'), 'kn');
      expect(resolveLanguage(choice: 'hi', profileLanguage: 'kn'), 'hi');
      expect(resolveLanguage(choice: 'fr', profileLanguage: 'kn'), 'kn');
    });
  });
}
