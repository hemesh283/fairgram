import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/data/repositories.dart';
import 'package:fairgram/data/supabase_repositories.dart';
import 'package:fairgram/data/voice_player.dart';
import 'package:fairgram/features/jobs/job_timeline_screen.dart';
import 'package:fairgram/features/reconcile/reconcile_screen.dart';
import 'package:fairgram/features/returns/return_screen.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FunctionResponse;

import '../../helpers/fake_voice_player.dart';
import '../../helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> _openTimeline(
  WidgetTester tester, {
  FakeStore? store,
  Role role = Role.jeweller,
  bool signIn = true,
  String? jobId,
  bool? voiceEnabled,
  VoicePlayer? voicePlayer,
  AiRepository? aiRepository,
}) async {
  final fakeStore = store ?? FakeStore(clock: () => DateTime(2026, 12, 9));
  final targetJobId = jobId ?? fakeStore.jobs.single.id;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(fakeStore)),
        if (voiceEnabled != null)
          voiceEnabledProvider.overrideWithValue(voiceEnabled),
        if (voicePlayer != null)
          voicePlayerProvider.overrideWithValue(voicePlayer),
        if (aiRepository != null)
          aiRepositoryProvider.overrideWithValue(aiRepository),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );

  if (signIn) {
    await container.read(authRepositoryProvider).signInAsDemo(role);
  }
  container.read(routerProvider).go(AppRoutes.jobTimelinePath(targetJobId));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('voice on: every entry has a Listen button, 56 px tall', (
    tester,
  ) async {
    await _openTimeline(tester, voiceEnabled: true);

    final listen = find.text('Listen');
    expect(listen, findsOneWidget); // A-214 has one entry
    final button = find.ancestor(
      of: listen,
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(tester.getSize(button).height, greaterThanOrEqualTo(56));
  });

  testWidgets('voice off: no Listen button on the timeline', (tester) async {
    await _openTimeline(tester, voiceEnabled: false);
    expect(find.text('Listen'), findsNothing);
  });

  testWidgets('timeline Listen plays this entry, and a second tap stops it', (
    tester,
  ) async {
    const url = 'https://x.supabase.co/storage/v1/object/sign/voice/a.wav';
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final player = FakeVoicePlayer();
    final calls = <Map<String, dynamic>>[];
    final repo = SupabaseAiRepository.withInvoke((name, body) async {
      calls.add({'name': name, ...body});
      return FunctionResponse(
        data: {'ok': true, 'url': url, 'cached': false},
        status: 200,
      );
    }, player);
    await _openTimeline(
      tester,
      store: store,
      voiceEnabled: true,
      voicePlayer: player,
      aiRepository: repo,
    );

    await tester.ensureVisible(find.text('Listen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listen'));
    await tester.pumpAndSettle();

    expect(calls.single['name'], 'read-aloud');
    expect(calls.single['entryId'], store.entries.single.id);
    expect(player.played, [Uri.parse(url)]);
    expect(find.text('Playing · tap to stop'), findsOneWidget);

    await tester.tap(find.text('Playing · tap to stop'));
    await tester.pumpAndSettle();
    expect(player.stops, 1);
    expect(find.text('Listen'), findsOneWidget);
  });

  testWidgets(
      'shows A-214 timeline with Record verified and Waiting for karigar',
      (tester) async {
    await _openTimeline(tester);

    expect(find.byType(JobTimelineScreen), findsOneWidget);
    expect(find.text('A-214'), findsOneWidget);
    expect(find.text('Bridal necklace'), findsOneWidget);
    expect(find.text('Record verified'), findsOneWidget);
    expect(find.text('Record tampered'), findsNothing);
    expect(find.text('Entry #1'), findsOneWidget);
    expect(find.text('Gold issued'), findsOneWidget);
    expect(find.text('Waiting for karigar'), findsOneWidget);
    expect(find.text('50.000 g'), findsOneWidget);
    expect(find.text('22K (916)'), findsNWidgets(2));
    expect(find.text('Fine gold: 45.800 g'), findsOneWidget);
    expect(find.text('Return'), findsOneWidget);
    expect(find.text('Reconcile'), findsOneWidget);
  });

  testWidgets('timeline of A-214 shows ✓✓ Both agreed after both confirm',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final auth = FakeAuthRepository(store);
    final ledger = FakeLedgerRepository(store);

    await auth.signInAsDemo(Role.karigar);
    for (final entry in await ledger.waitingForMe()) {
      await ledger.confirm(entry.id);
    }

    await _openTimeline(tester, store: store, role: Role.jeweller);

    expect(find.text('✓✓ Both agreed'), findsOneWidget);
    expect(find.text('Waiting for karigar'), findsNothing);
  });

  testWidgets(
      'shows Waiting for jeweller on karigar return and lets jeweller confirm',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final auth = FakeAuthRepository(store);
    final jobs = FakeJobsRepository(store);
    final ledger = FakeLedgerRepository(store);

    await auth.signInAsDemo(Role.karigar);
    final jobId = (await jobs.myJobs()).single.id;
    for (final entry in await ledger.waitingForMe()) {
      await ledger.confirm(entry.id);
    }
    await ledger.addReturn(
      jobId,
      EntryKind.returnPiece,
      grossMg: 47700,
      purityPpt: 916,
    );

    await _openTimeline(tester, store: store, role: Role.jeweller);

    expect(find.text('Entry #1'), findsOneWidget);
    expect(find.text('✓✓ Both agreed'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Waiting for jeweller'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Entry #2'), findsOneWidget);
    expect(find.text('Pieces returned'), findsOneWidget);
    expect(find.text('47.700 g'), findsOneWidget);
    expect(find.text('Waiting for jeweller'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Confirm'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('Waiting for jeweller'), findsNothing);
    expect(store.statusOf(store.entries[1]), EntryStatus.agreed);
    expect(find.text('✓✓ Both agreed'), findsAtLeastNWidgets(1));
  });

  testWidgets('shows flagged badge and comment when an entry is flagged',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final auth = FakeAuthRepository(store);
    final ledger = FakeLedgerRepository(store);

    await auth.signInAsDemo(Role.karigar);
    final entry = (await ledger.waitingForMe()).single;
    await ledger.flag(entry.id, 'Scale showed 49.500 g');

    await _openTimeline(tester, store: store, role: Role.jeweller);

    expect(find.text('⚑ Flagged'), findsOneWidget);
    expect(find.text('Reason: Scale showed 49.500 g'), findsOneWidget);
  });

  testWidgets('allows flagging a waiting entry directly from the timeline',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openTimeline(tester, store: store, role: Role.karigar);

    await tester.scrollUntilVisible(
      find.text("Something's wrong"),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text("Something's wrong"));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField),
      'Scale showed 49.500 g',
    );
    await tester.tap(find.text('Send flag'));
    await tester.pumpAndSettle();

    expect(find.text('⚑ Flagged'), findsOneWidget);
    expect(find.text('Reason: Scale showed 49.500 g'), findsOneWidget);
    expect(store.statusOf(store.entries.single), EntryStatus.flagged);
  });

  testWidgets('shows red tamper banner when tamperedEntryNumbers is non-empty',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final jobId = store.jobs.single.id;
    store.simulateTamper(jobId, 1);

    await _openTimeline(tester, store: store, jobId: jobId);

    expect(find.text('Record tampered'), findsOneWidget);
    expect(find.text('Changed after saving: #1'), findsOneWidget);
    expect(find.text('Record verified'), findsNothing);
  });

  testWidgets('Return and Reconcile buttons navigate to their screens',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final expectedJobId = store.jobs.single.id;

    await _openTimeline(tester, store: store, jobId: expectedJobId);

    await tester.tap(find.text('Return'));
    await tester.pumpAndSettle();
    final returnScreen = tester.widget<ReturnScreen>(
      find.byType(ReturnScreen),
    );
    expect(returnScreen.jobId, expectedJobId);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reconcile'));
    await tester.pumpAndSettle();
    final reconcileScreen = tester.widget<ReconcileScreen>(
      find.byType(ReconcileScreen),
    );
    expect(reconcileScreen.jobId, expectedJobId);
  });

  testWidgets('pull to refresh loads newly added timeline entries',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final container = await _openTimeline(tester, store: store);
    final jobId = store.jobs.single.id;

    expect(find.text('Entry #2'), findsNothing);

    await container.read(ledgerRepositoryProvider).addReturn(
          jobId,
          EntryKind.returnScrap,
          grossMg: 550,
          purityPpt: 916,
        );

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('0.550 g'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Entry #2'), findsOneWidget);
    expect(find.text('Scrap returned'), findsOneWidget);
    expect(find.text('0.550 g'), findsOneWidget);
  });

  testWidgets('shows error state and retries when loading fails',
      (tester) async {
    final container = await _openTimeline(tester, signIn: false);

    expect(
      find.text('Could not load job timeline. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Entry #1'), findsOneWidget);
  });

  testWidgets('shows empty state when job has no entries', (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    store.entries.clear();

    await _openTimeline(tester, store: store);

    expect(find.text('No ledger entries yet'), findsOneWidget);
    expect(find.text('Record verified'), findsOneWidget);
  });

  testWidgets('renders cleanly on a 360 px wide screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final jobId = store.jobs.single.id;
    store.simulateTamper(jobId, 1);

    await _openTimeline(
      tester,
      store: store,
      role: Role.karigar,
      jobId: jobId,
    );

    expect(find.text('Record tampered'), findsOneWidget);
    // P2.3(c): the Overview (banner, job card with stepper) now comes
    // first, so on a 640 px tall phone the first entry is below the fold.
    await tester.scrollUntilVisible(
      find.text('Entry #1'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Entry #1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('renders without error in "$code" locale', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await _openTimeline(tester);

      final strings = lookupAppLocalizations(Locale(code));
      expect(find.text(strings.entryNumberLabel(1)), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
