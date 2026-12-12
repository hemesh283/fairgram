// P2.3(b): the jeweller dashboard. The three tiles follow demo job A-214
// from issue to settlement; job cards show status, waiting and flagged
// chips and the step; the layout fits phones and uses one row when wide.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/data/repositories.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/stat_tile.dart';
import 'package:fairgram/widgets/status_chip.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/profile_language.dart';

class _FailingBalanceLedger extends FakeLedgerRepository {
  _FailingBalanceLedger(super.store);

  @override
  Future<JobBalance> balance(String jobId) async =>
      throw Exception('balance down');
}

/// The demo data and handles to move A-214 along.
class _Demo {
  _Demo()
    : store = speakDeviceLanguage(
        FakeStore(clock: () => DateTime(2026, 12, 9)),
      );

  final FakeStore store;
  late final auth = FakeAuthRepository(store);
  late final jobs = FakeJobsRepository(store);
  late final ledger = FakeLedgerRepository(store);

  Future<String> jobId() async => (await jobs.myJobs()).single.id;

  Future<void> confirmAllAs(Role role) async {
    await auth.signInAsDemo(role);
    for (final e in await ledger.waitingForMe()) {
      await ledger.confirm(e.id);
    }
  }

  Future<void> returnBoth() async {
    await auth.signInAsDemo(Role.karigar);
    final id = await jobId();
    await ledger.addReturn(
      id,
      EntryKind.returnPiece,
      grossMg: 47700,
      purityPpt: 916,
    );
    await ledger.addReturn(
      id,
      EntryKind.returnScrap,
      grossMg: 550,
      purityPpt: 916,
    );
  }
}

Future<void> _openHome(
  WidgetTester tester,
  _Demo demo, {
  LedgerRepository? ledger,
}) async {
  await demo.auth.signInAsDemo(Role.jeweller);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(demo.store),
        if (ledger != null) ledgerRepositoryProvider.overrideWithValue(ledger),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  ProviderScope.containerOf(tester.element(find.byType(FairGramApp)))
      .read(routerProvider)
      .go(AppRoutes.jewellerHome);
  await tester.pumpAndSettle();
}

Finder _tileText(String key, String text) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

void _expectTiles({
  required String goldOut,
  required String open,
  required String flagged,
}) {
  expect(_tileText('stat-gold-out', goldOut), findsOneWidget, reason: 'gold');
  expect(_tileText('stat-open-jobs', open), findsOneWidget, reason: 'open');
  expect(_tileText('stat-flagged', flagged), findsOneWidget, reason: 'flag');
}

void main() {
  testWidgets('new A-214, issue not yet confirmed by the karigar: 0 g out', (
    tester,
  ) async {
    await _openHome(tester, _Demo());

    expect(find.text('Gold out with karigars'), findsOneWidget);
    expect(find.text('Open jobs'), findsOneWidget);
    expect(find.text('Entries flagged'), findsOneWidget);
    _expectTiles(goldOut: '0.000 g', open: '1', flagged: '0');
    expect(find.text('Step 1 of 4 · Issued'), findsOneWidget);
  });

  testWidgets('issue agreed: all 45.800 g fine is out', (tester) async {
    final demo = _Demo();
    await demo.confirmAllAs(Role.karigar);
    await _openHome(tester, demo);

    _expectTiles(goldOut: '45.800 g', open: '1', flagged: '0');
  });

  testWidgets('both returns agreed: 1.603 g fine still out, step 3', (
    tester,
  ) async {
    final demo = _Demo();
    await demo.confirmAllAs(Role.karigar);
    await demo.returnBoth();
    await demo.confirmAllAs(Role.jeweller);
    await _openHome(tester, demo);

    _expectTiles(goldOut: '1.603 g', open: '1', flagged: '0');
    expect(find.text('Returned'), findsOneWidget);
    expect(find.text('Step 3 of 4 · Both confirmed'), findsOneWidget);
  });

  testWidgets('returns waiting for the jeweller: waiting chip, still step 1', (
    tester,
  ) async {
    final demo = _Demo();
    await demo.confirmAllAs(Role.karigar);
    await demo.returnBoth();
    await _openHome(tester, demo);

    final waiting = find.ancestor(
      of: find.text('Waiting (2)'),
      matching: find.byType(StatusChip),
    );
    expect(waiting, findsOneWidget);
    expect(tester.widget<StatusChip>(waiting).kind, StatusKind.pending);
    _expectTiles(goldOut: '45.800 g', open: '1', flagged: '0');
  });

  testWidgets('settled: nothing out, no open jobs, step 4', (tester) async {
    final demo = _Demo();
    await demo.confirmAllAs(Role.karigar);
    await demo.returnBoth();
    await demo.confirmAllAs(Role.jeweller);
    await demo.ledger.settle(
      await demo.jobId(),
      SettlementChoice.karigarReturnsGold,
      amountPaise: 0,
    );
    await demo.confirmAllAs(Role.karigar);
    await _openHome(tester, demo);

    _expectTiles(goldOut: '0.000 g', open: '0', flagged: '0');
    expect(find.text('Settled'), findsOneWidget);
    expect(find.text('Step 4 of 4 · Settled'), findsOneWidget);
  });

  testWidgets('a flagged entry: red count, Flagged chip on the job', (
    tester,
  ) async {
    final demo = _Demo();
    await demo.auth.signInAsDemo(Role.karigar);
    final issue = (await demo.ledger.waitingForMe()).single;
    await demo.ledger.flag(issue.id, 'Scale showed 49.500 g');
    await _openHome(tester, demo);

    _expectTiles(goldOut: '0.000 g', open: '1', flagged: '1');
    final tile = tester.widget<StatTile>(
      find.byKey(const ValueKey('stat-flagged')),
    );
    expect(tile.tone, StatusKind.flagged);

    final chip = find.ancestor(
      of: find.text('Flagged'),
      matching: find.byType(StatusChip),
    );
    expect(tester.widget<StatusChip>(chip).kind, StatusKind.flagged);
  });

  testWidgets('no flags: the flagged count is not red', (tester) async {
    await _openHome(tester, _Demo());
    final tile = tester.widget<StatTile>(
      find.byKey(const ValueKey('stat-flagged')),
    );
    expect(tile.tone, isNull);
  });

  testWidgets('a balance that fails to load shows the error view', (
    tester,
  ) async {
    final demo = _Demo();
    await _openHome(tester, demo, ledger: _FailingBalanceLedger(demo.store));

    expect(find.text('Could not load jobs. Please try again.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  // P2.5: from 1000 px the tiles move to a left column (see
  // jeweller_dashboard_wide_test.dart); one row is for 600-999 px.
  testWidgets('tablet width: the three tiles sit in one row', (tester) async {
    tester.view.physicalSize = const Size(800, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _openHome(tester, _Demo());

    final tops = [
      for (final key in ['stat-gold-out', 'stat-open-jobs', 'stat-flagged'])
        tester.getTopLeft(find.byKey(ValueKey(key))).dy,
    ];
    expect(tops.toSet(), hasLength(1));
  });

  for (final code in ['en', 'kn', 'hi', 'ta']) {
    testWidgets('phone "$code": gold out on top, counts side by side, first '
        'job card starts on screen', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await _openHome(tester, _Demo());

      final gold = tester.getRect(find.byKey(const ValueKey('stat-gold-out')));
      final open = tester.getRect(find.byKey(const ValueKey('stat-open-jobs')));
      final flagged = tester.getRect(
        find.byKey(const ValueKey('stat-flagged')),
      );
      expect(open.top, greaterThan(gold.bottom));
      expect(open.top, flagged.top);
      expect(tester.getTopLeft(find.text('A-214')).dy, lessThan(640));
      expect(tester.takeException(), isNull);
    });
  }
}
