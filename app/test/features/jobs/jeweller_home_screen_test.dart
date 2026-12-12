import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/features/issue/new_job_screen.dart';
import 'package:fairgram/features/jobs/jeweller_home_screen.dart';
import 'package:fairgram/features/jobs/job_timeline_screen.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> _openJewellerHome(
  WidgetTester tester, {
  FakeStore? store,
  bool signIn = true,
}) async {
  final fakeStore = store ?? FakeStore(clock: () => DateTime(2026, 12, 9));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [fakeStoreProvider.overrideWithValue(fakeStore)],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );

  if (signIn) {
    await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
  }
  container.read(routerProvider).go(AppRoutes.jewellerHome);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('shows demo job A-214 with karigar, description, due date, status',
      (tester) async {
    await _openJewellerHome(tester);

    expect(find.byType(JewellerHomeScreen), findsOneWidget);
    expect(find.text('A-214'), findsOneWidget);
    expect(find.text('Bridal necklace'), findsOneWidget);
    expect(find.text('Manjunath (Demo Karigar)'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Due Dec 16, 2026'), findsOneWidget);
    expect(find.textContaining('Waiting'), findsNothing);
  });

  testWidgets('shows waiting badge when entries need jeweller confirmation',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final auth = FakeAuthRepository(store);
    final jobs = FakeJobsRepository(store);
    final ledger = FakeLedgerRepository(store);

    await auth.signInAsDemo(Role.karigar);
    final jobId = (await jobs.myJobs()).single.id;
    await ledger.addReturn(
      jobId,
      EntryKind.returnPiece,
      grossMg: 47700,
      purityPpt: 916,
    );

    await _openJewellerHome(tester, store: store);

    expect(find.text('Waiting (1)'), findsOneWidget);
  });

  testWidgets('shows Returned and Settled statuses as entries are agreed',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final auth = FakeAuthRepository(store);
    final jobs = FakeJobsRepository(store);
    final ledger = FakeLedgerRepository(store);

    await auth.signInAsDemo(Role.jeweller);
    final jobId = (await jobs.myJobs()).single.id;
    await ledger.addReturn(
      jobId,
      EntryKind.returnPiece,
      grossMg: 47700,
      purityPpt: 916,
    );
    await auth.signInAsDemo(Role.karigar);
    for (final e in await ledger.waitingForMe()) {
      await ledger.confirm(e.id);
    }

    await _openJewellerHome(tester, store: store);
    expect(find.text('Returned'), findsOneWidget);

    await ledger.settle(jobId, SettlementChoice.noExcess, amountPaise: 0);
    await auth.signInAsDemo(Role.karigar);
    for (final e in await ledger.waitingForMe()) {
      await ledger.confirm(e.id);
    }

    await auth.signInAsDemo(Role.jeweller);
    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Settled'), findsOneWidget);
  });

  testWidgets('pull to refresh loads newly created jobs', (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final container = await _openJewellerHome(tester, store: store);

    expect(find.text('A-215'), findsNothing);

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

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(find.text('A-215'), findsOneWidget);
    expect(find.text('Gold bangles'), findsOneWidget);
  });

  testWidgets('empty state shows New job button and opens new job screen',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    for (final job in store.jobs) {
      job.archived = true;
    }

    await _openJewellerHome(tester, store: store);

    expect(find.text('No jobs yet'), findsOneWidget);
    expect(find.text('New job'), findsOneWidget);

    await tester.tap(find.text('New job'));
    await tester.pumpAndSettle();

    expect(find.byType(NewJobScreen), findsOneWidget);
  });

  testWidgets('tapping a job card opens its timeline', (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final expectedJobId = store.jobs.single.id;

    await _openJewellerHome(tester, store: store);

    await tester.tap(find.text('A-214'));
    await tester.pumpAndSettle();

    final timeline = tester.widget<JobTimelineScreen>(
      find.byType(JobTimelineScreen),
    );
    expect(timeline.jobId, expectedJobId);
  });

  testWidgets('shows error state and retries when loading fails',
      (tester) async {
    final container = await _openJewellerHome(tester, signIn: false);

    expect(
      find.text('Could not load jobs. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('A-214'), findsOneWidget);
  });

  testWidgets('renders cleanly on a 360 px wide screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openJewellerHome(tester);

    expect(find.text('A-214'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('renders without error in "$code" locale', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await _openJewellerHome(tester);

      expect(find.text('A-214'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
