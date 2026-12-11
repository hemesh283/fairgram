import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/app_config.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/data/repositories.dart';
import 'package:fairgram/features/karigar/karigar_home_screen.dart';
import 'package:fairgram/features/login/login_screen.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _SpyAiRepository extends FakeAiRepository {
  _SpyAiRepository(super.store, {this.shouldFail = false});

  final bool shouldFail;
  final List<(String entryId, String language)> calls = [];

  @override
  Future<Uri> readAloud(String entryId, String language) async {
    calls.add((entryId, language));
    if (shouldFail) {
      throw StateError('TTS unavailable');
    }
    return super.readAloud(entryId, language);
  }
}

Future<ProviderContainer> _openKarigarHome(
  WidgetTester tester, {
  FakeStore? store,
  bool signIn = true,
  AiRepository? aiRepository,
  bool? voiceEnabled,
}) async {
  final fakeStore = store ?? FakeStore(clock: () => DateTime(2026, 12, 9));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(fakeStore),
        if (aiRepository != null)
          aiRepositoryProvider.overrideWithValue(aiRepository),
        if (voiceEnabled != null)
          voiceEnabledProvider.overrideWithValue(voiceEnabled),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );

  if (signIn) {
    await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);
  }
  container.read(routerProvider).go(AppRoutes.karigarHome);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets(
      'shows A-214 issue card with jeweller, job, kind, and large weight',
      (tester) async {
    await _openKarigarHome(tester);

    expect(find.byType(KarigarHomeScreen), findsOneWidget);
    expect(find.text('A-214 · Entry #1'), findsOneWidget);
    expect(find.text('Gold issued'), findsOneWidget);
    expect(find.text('Suresh (Demo Jewellers)'), findsOneWidget);
    expect(find.text('50.000 g'), findsOneWidget);
    expect(find.text('22K (916)'), findsOneWidget);
    expect(find.text('Fine gold: 45.800 g'), findsOneWidget);
    expect(
      find.text('50.000 g of 22K for the bridal necklace'),
      findsOneWidget,
    );

    final weightText = tester.widget<Text>(find.text('50.000 g'));
    expect(weightText.style?.fontSize, greaterThanOrEqualTo(32));
  });

  testWidgets('karigar action buttons are at least 56 px tall with icons',
      (tester) async {
    await _openKarigarHome(tester, voiceEnabled: true);

    for (final label in ['Listen', 'Confirm', "Something's wrong"]) {
      final buttonFinder = find.ancestor(
        of: find.text(label),
        matching: find.byWidgetPredicate(
          (w) => w is FilledButton || w is OutlinedButton,
        ),
      );
      expect(buttonFinder, findsOneWidget, reason: label);
      expect(
        tester.getSize(buttonFinder).height,
        greaterThanOrEqualTo(56),
        reason: label,
      );
    }

    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
  });

  test('voice is off by default (AppConfig.voiceEnabled)', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(AppConfig.voiceEnabled, isFalse);
    expect(container.read(voiceEnabledProvider), isFalse);
  });

  testWidgets('voice off: no Listen button, Confirm and flag still there',
      (tester) async {
    await _openKarigarHome(tester, voiceEnabled: false);

    expect(find.text('Listen'), findsNothing);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text("Something's wrong"), findsOneWidget);
  });

  testWidgets('voice on: Listen button shown with its play icon',
      (tester) async {
    await _openKarigarHome(tester, voiceEnabled: true);

    expect(find.text('Listen'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });

  testWidgets('confirming A-214 issue makes it disappear from his list',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openKarigarHome(tester, store: store);

    expect(find.text('50.000 g'), findsOneWidget);

    await tester.ensureVisible(find.text('Confirm'));
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('50.000 g'), findsNothing);
    expect(find.text('All caught up'), findsOneWidget);
    expect(
      find.text('Nothing is waiting for your confirmation.'),
      findsOneWidget,
    );
    expect(store.statusOf(store.entries.single), EntryStatus.agreed);
  });

  testWidgets('flagging requires a comment and removes entry from waiting list',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openKarigarHome(tester, store: store);

    await tester.ensureVisible(find.text("Something's wrong"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Something's wrong"));
    await tester.pumpAndSettle();

    expect(find.text("What's wrong?"), findsOneWidget);

    await tester.tap(find.text('Send flag'));
    await tester.pumpAndSettle();
    expect(find.text('Please write what is wrong.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField),
      'Scale showed 49.500 g',
    );
    await tester.tap(find.text('Send flag'));
    await tester.pumpAndSettle();

    expect(find.text('All caught up'), findsOneWidget);
    expect(store.statusOf(store.entries.single), EntryStatus.flagged);
    final view = store.viewOf(store.entries.single);
    expect(view.flagComment, 'Scale showed 49.500 g');
  });

  testWidgets('Listen button calls readAloud with entry id and language',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final spyAi = _SpyAiRepository(store);
    final expectedEntryId = store.entries.single.id;

    await _openKarigarHome(
      tester,
      store: store,
      aiRepository: spyAi,
      voiceEnabled: true,
    );

    await tester.ensureVisible(find.text('Listen'));
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();

    expect(spyAi.calls, [(expectedEntryId, 'kn')]);
    expect(find.text('Voice summary ready.'), findsOneWidget);
  });

  testWidgets('Listen button shows error snackbar when readAloud fails',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final failingAi = _SpyAiRepository(store, shouldFail: true);

    await _openKarigarHome(
      tester,
      store: store,
      aiRepository: failingAi,
      voiceEnabled: true,
    );

    await tester.ensureVisible(find.text('Listen'));
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load voice summary. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('pull to refresh loads newly issued entries', (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final container = await _openKarigarHome(tester, store: store);

    expect(find.text('20.000 g'), findsNothing);

    await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
    await container.read(jobsRepositoryProvider).createJobWithIssue(
          const NewJob(
            relationshipId: demoRelationshipId,
            code: 'A-215',
            description: 'Gold bangles',
            purityPpt: 916,
            wastageBp: 300,
          ),
          grossMg: 20000,
        );
    await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('A-215 · Entry #1'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('A-215 · Entry #1'), findsOneWidget);
    expect(find.text('20.000 g'), findsOneWidget);
  });

  testWidgets('shows error state and retries when loading fails',
      (tester) async {
    final container = await _openKarigarHome(tester, signIn: false);

    expect(
      find.text('Could not load waiting entries. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('A-214 · Entry #1'), findsOneWidget);
  });

  testWidgets('log out signs out and returns to login screen', (tester) async {
    await _openKarigarHome(tester);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('renders cleanly on a 360 px wide screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openKarigarHome(tester);

    expect(find.text('A-214 · Entry #1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final code in ['kn', 'hi']) {
    testWidgets('renders without error in "$code" locale', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await _openKarigarHome(tester);

      final strings = lookupAppLocalizations(Locale(code));
      expect(find.text(strings.jobEntryLabel('A-214', 1)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
