import 'dart:async';

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

class _DelayedJobsRepository extends FakeJobsRepository {
  _DelayedJobsRepository(super.store, this.completer);

  final Completer<List<JobSummary>> completer;

  @override
  Future<List<JobSummary>> myJobs() => completer.future;
}

class _FailingJobsRepository extends FakeJobsRepository {
  _FailingJobsRepository(super.store);

  @override
  Future<List<JobSummary>> myJobs() =>
      Future<List<JobSummary>>.error(StateError('Offline'));
}

Future<FakeStore> _createDemoReconcileStore() async {
  final store = FakeStore(clock: () => DateTime(2026, 12, 9));
  final auth = FakeAuthRepository(store);
  final ledger = FakeLedgerRepository(store);

  await auth.signInAsDemo(Role.karigar);
  final jobs = FakeJobsRepository(store);
  final jobId = (await jobs.myJobs()).first.id;
  await ledger.confirm((await ledger.timeline(jobId)).first.id);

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
  for (final entry in await ledger.timeline(jobId)) {
    if (entry.waitingForMe) {
      await ledger.confirm(entry.id);
    }
  }
  return store;
}

Future<ProviderContainer> _pumpRoute(
  WidgetTester tester, {
  required FakeStore store,
  required String localeCode,
  required String route,
  double textScale = 1.0,
  bool? voiceEnabled,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.localesTestValue = [Locale(localeCode)];
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  speakDeviceLanguage(store);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository(store)),
        jobsRepositoryProvider.overrideWithValue(FakeJobsRepository(store)),
        ledgerRepositoryProvider.overrideWithValue(FakeLedgerRepository(store)),
        aiRepositoryProvider.overrideWithValue(FakeAiRepository(store)),
        if (voiceEnabled != null)
          voiceEnabledProvider.overrideWithValue(voiceEnabled),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();

  final element = tester.element(find.byType(FairGramApp));
  final container = ProviderScope.containerOf(element);
  if (route != AppRoutes.login) {
    container.read(routerProvider).go(route);
    await tester.pumpAndSettle();
  }
  return container;
}


/// P2.3(d): the Reconcile hero shows the excess as a big number under the
/// heading "Over the agreed wastage"; the full verdict sentence ("Excess
/// loss: 0.250 g (22K)") is now the screen-reader label of that number.
Finder _semanticsLabel(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

void main() {
  test('Kannada and Hindi localizations are actually translated and non-empty', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final kn = lookupAppLocalizations(const Locale('kn'));
    final hi = lookupAppLocalizations(const Locale('hi'));

    expect(kn.tryAsJeweller, isNot(en.tryAsJeweller));
    expect(kn.tryAsKarigar, isNot(en.tryAsKarigar));
    expect(kn.confirmButton, isNot(en.confirmButton));
    expect(kn.flagButton, isNot(en.flagButton));
    expect(kn.reconcileScreenTitle, isNot(en.reconcileScreenTitle));
    expect(kn.verdictExcessTitle('0.250 g', '22K'), contains('0.250 g'));
    expect(kn.verdictExcessTitle('0.250 g', '22K'), contains('22K'));

    expect(hi.tryAsJeweller, isNot(en.tryAsJeweller));
    expect(hi.tryAsKarigar, isNot(en.tryAsKarigar));
    expect(hi.confirmButton, isNot(en.confirmButton));
    expect(hi.flagButton, isNot(en.flagButton));
    expect(hi.reconcileScreenTitle, isNot(en.reconcileScreenTitle));
    expect(hi.verdictExcessTitle('0.250 g', '22K'), contains('0.250 g'));
    expect(hi.verdictExcessTitle('0.250 g', '22K'), contains('22K'));
  });

  for (final code in ['kn', 'hi', 'ta']) {
    group('360 px small-screen layout in "$code"', () {
      testWidgets('login screen renders cleanly on 360 px', (tester) async {
        final store = FakeStore(clock: () => DateTime(2026, 12, 9));
        await _pumpRoute(
          tester,
          store: store,
          localeCode: code,
          route: AppRoutes.login,
          textScale: 1.15,
        );

        final strings = lookupAppLocalizations(Locale(code));
        expect(find.text(strings.tryAsJeweller), findsOneWidget);
        expect(find.text(strings.tryAsKarigar), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('jeweller home handles loading, populated, and error on 360 px', (
        tester,
      ) async {
        final store = FakeStore(clock: () => DateTime(2026, 12, 9));
        await FakeAuthRepository(store).signInAsDemo(Role.jeweller);
        final completer = Completer<List<JobSummary>>();

        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.localesTestValue = [Locale(code)];
        tester.platformDispatcher.textScaleFactorTestValue = 1.15;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        speakDeviceLanguage(store);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(FakeAuthRepository(store)),
              jobsRepositoryProvider.overrideWithValue(
                _DelayedJobsRepository(store, completer),
              ),
              ledgerRepositoryProvider.overrideWithValue(
                FakeLedgerRepository(store),
              ),
              aiRepositoryProvider.overrideWithValue(FakeAiRepository(store)),
            ],
            child: const FairGramApp(),
          ),
        );
        await tester.pump();
        final container = ProviderScope.containerOf(
          tester.element(find.byType(FairGramApp)),
        );
        container.read(routerProvider).go(AppRoutes.jewellerHome);
        await tester.pump();
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(tester.takeException(), isNull);

        completer.complete(await FakeJobsRepository(store).myJobs());
        await tester.pumpAndSettle();
        expect(find.text('A-214'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Unmount before testing the error state with a fresh ProviderScope.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(FakeAuthRepository(store)),
              jobsRepositoryProvider.overrideWithValue(
                _FailingJobsRepository(store),
              ),
              ledgerRepositoryProvider.overrideWithValue(
                FakeLedgerRepository(store),
              ),
              aiRepositoryProvider.overrideWithValue(FakeAiRepository(store)),
            ],
            child: const FairGramApp(),
          ),
        );
        await tester.pump();
        ProviderScope.containerOf(tester.element(find.byType(FairGramApp)))
            .read(routerProvider)
            .go(AppRoutes.jewellerHome);
        await tester.pumpAndSettle();

        final strings = lookupAppLocalizations(Locale(code));
        expect(find.text(strings.couldNotLoadJobs), findsOneWidget);
        expect(find.text(strings.retry), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('new job screen renders cleanly on 360 px', (tester) async {
        final store = FakeStore(clock: () => DateTime(2026, 12, 9));
        await FakeAuthRepository(store).signInAsDemo(Role.jeweller);
        await _pumpRoute(
          tester,
          store: store,
          localeCode: code,
          route: AppRoutes.newJob,
          textScale: 1.15,
        );

        final strings = lookupAppLocalizations(Locale(code));
        expect(find.text(strings.issueGoldButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('karigar home renders cleanly with 56px+ buttons on 360 px', (
        tester,
      ) async {
        final store = FakeStore(clock: () => DateTime(2026, 12, 9));
        await FakeAuthRepository(store).signInAsDemo(Role.karigar);
        await _pumpRoute(
          tester,
          store: store,
          localeCode: code,
          route: AppRoutes.karigarHome,
          textScale: 1.15,
          // Voice on, so the Listen button's long kn/hi label is checked too.
          voiceEnabled: true,
        );

        final strings = lookupAppLocalizations(Locale(code));
        expect(find.text(strings.jobEntryLabel('A-214', 1)), findsOneWidget);
        for (final label in [
          strings.listenButton,
          strings.confirmButton,
          strings.flagButton,
        ]) {
          final size = tester.getSize(
            find.ancestor(
              of: find.text(label),
              matching: find.byWidgetPredicate(
                (w) => w is FilledButton || w is OutlinedButton,
              ),
            ),
          );
          expect(size.height, greaterThanOrEqualTo(56), reason: '$code: $label');
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('job timeline renders cleanly with actions on 360 px', (
        tester,
      ) async {
        final store = FakeStore(clock: () => DateTime(2026, 12, 9));
        await FakeAuthRepository(store).signInAsDemo(Role.karigar);
        final jobId = (await FakeJobsRepository(store).myJobs()).first.id;
        await _pumpRoute(
          tester,
          store: store,
          localeCode: code,
          route: AppRoutes.jobTimelinePath(jobId),
          textScale: 1.15,
        );

        final strings = lookupAppLocalizations(Locale(code));
        expect(find.text(strings.recordVerified), findsOneWidget);
        expect(find.text(strings.returnGoldButton), findsOneWidget);
        expect(find.text(strings.reconcileButton), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('return screen renders cleanly on 360 px', (tester) async {
        final store = FakeStore(clock: () => DateTime(2026, 12, 9));
        await FakeAuthRepository(store).signInAsDemo(Role.jeweller);
        final jobId = (await FakeJobsRepository(store).myJobs()).first.id;
        await _pumpRoute(
          tester,
          store: store,
          localeCode: code,
          route: AppRoutes.jobReturnPath(jobId),
          textScale: 1.15,
        );

        final strings = lookupAppLocalizations(Locale(code));
        expect(find.text(strings.returnPiecesOption), findsOneWidget);
        expect(find.text(strings.returnScrapOption), findsOneWidget);
        expect(
          find.widgetWithText(AppBar, strings.returnScreenTitle),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
            (w) => w is FilledButton,
          ),
          findsWidgets,
        );
        expect(find.text(strings.saveReturnButton), findsWidgets);
        expect(tester.takeException(), isNull);
      });

      testWidgets('reconcile screen renders cleanly on 360 px', (tester) async {
        final store = await _createDemoReconcileStore();
        final jobId = (await FakeJobsRepository(store).myJobs()).first.id;
        await _pumpRoute(
          tester,
          store: store,
          localeCode: code,
          route: AppRoutes.jobReconcilePath(jobId),
          textScale: 1.15,
        );

        final strings = lookupAppLocalizations(Locale(code));
        expect(
          _semanticsLabel(strings.verdictExcessTitle('0.250 g', '22K')),
          findsOneWidget,
        );
        expect(find.text(strings.verdictOverAllowanceTitle), findsOneWidget);
        expect(
          find.text(strings.heroExcessCaption('22K')),
          findsOneWidget,
        );
        // P2.3(d): the hero card is taller, so the table is below the
        // fold on a 360 px phone.
        await tester.scrollUntilVisible(
          find.text(strings.balanceTableTitle),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(strings.balanceTableTitle), findsOneWidget);

        // Expand "Help us settle" and verify no overflow in kn/hi on 360 px.
        await tester.scrollUntilVisible(
          find.text(strings.helpUsSettleButton),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(strings.helpUsSettleButton));
        await tester.pumpAndSettle();
        expect(find.text(strings.disputeOptionsLabel), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
