import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/features/reconcile/reconcile_screen.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

Future<FakeStore> _createAgreedDemoStore({
  int pieceGrossMg = 47700,
  int scrapGrossMg = 550,
}) async {
  final store = FakeStore(clock: () => DateTime(2026, 12, 9));
  final auth = FakeAuthRepository(store);
  final jobs = FakeJobsRepository(store);
  final ledger = FakeLedgerRepository(store);

  await auth.signInAsDemo(Role.karigar);
  final jobId = (await jobs.myJobs()).single.id;
  for (final entry in await ledger.waitingForMe()) {
    await ledger.confirm(entry.id);
  }
  if (pieceGrossMg > 0) {
    await ledger.addReturn(
      jobId,
      EntryKind.returnPiece,
      grossMg: pieceGrossMg,
      purityPpt: 916,
    );
  }
  if (scrapGrossMg > 0) {
    await ledger.addReturn(
      jobId,
      EntryKind.returnScrap,
      grossMg: scrapGrossMg,
      purityPpt: 916,
    );
  }

  await auth.signInAsDemo(Role.jeweller);
  for (final entry in await ledger.waitingForMe()) {
    await ledger.confirm(entry.id);
  }
  return store;
}

Future<ProviderContainer> _openReconcile(
  WidgetTester tester, {
  FakeStore? store,
  Role role = Role.jeweller,
  bool signIn = true,
  String? jobId,
}) async {
  final fakeStore = store ?? FakeStore(clock: () => DateTime(2026, 12, 9));
  final targetJobId = jobId ?? fakeStore.jobs.single.id;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [fakeStoreProvider.overrideWithValue(speakDeviceLanguage(fakeStore))],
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
  container.read(routerProvider).go(AppRoutes.jobReconcilePath(targetJobId));
  await tester.pumpAndSettle();
  return container;
}

Finder _fieldWithLabel(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(TextFormField),
    );


/// P2.3(d): the Reconcile hero shows the excess as a big number under the
/// heading "Over the agreed wastage"; the full verdict sentence ("Excess
/// loss: 0.250 g (22K)") is now the screen-reader label of that number.
Finder _semanticsLabel(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

void main() {
  testWidgets(
      'shows demo job A-214 balance in fine gold and 22K with 0.250 g excess',
      (tester) async {
    final store = await _createAgreedDemoStore();
    await _openReconcile(tester, store: store);

    expect(find.byType(ReconcileScreen), findsOneWidget);
    expect(find.text('Over the agreed wastage'), findsOneWidget);
    expect(find.text('Excess loss in 22K'), findsOneWidget);
    expect(_semanticsLabel('Excess loss: 0.250 g (22K)'), findsOneWidget);
    expect(
      find.text('0.229 g fine gold above the 3% allowance'),
      findsOneWidget,
    );

    expect(find.text('45.800 g'), findsOneWidget);
    expect(find.text('50.000 g'), findsOneWidget);
    expect(find.text('44.197 g'), findsOneWidget);
    expect(find.text('48.250 g'), findsOneWidget);
    expect(find.text('1.603 g'), findsOneWidget);
    expect(find.text('1.750 g'), findsOneWidget);
    expect(find.text('1.374 g'), findsOneWidget);
    expect(find.text('1.500 g'), findsOneWidget);
    expect(find.text('0.229 g'), findsOneWidget);
    expect(find.text('0.250 g'), findsOneWidget);
  });

  testWidgets('shows AI Explanation card and loads Help us settle options',
      (tester) async {
    final store = await _createAgreedDemoStore();
    await _openReconcile(tester, store: store);

    await tester.scrollUntilVisible(
      find.text('Explanation'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Explanation'), findsOneWidget);
    expect(
      find.textContaining('Sample explanation: FairGram compared'),
      findsOneWidget,
    );

    final helpButton = find.text('Help us settle');
    await tester.scrollUntilVisible(
      helpButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(helpButton);
    await tester.pumpAndSettle();
    await tester.tap(helpButton);
    await tester.pumpAndSettle();

    expect(find.text('Both sides'), findsOneWidget);
    expect(find.text('Fair options'), findsOneWidget);
    expect(
      find.textContaining('Jeweller: more gold was lost'),
      findsOneWidget,
    );
    expect(find.text('Karigar returns the extra gold'), findsOneWidget);
    expect(
      find.text('Sample text. The AI only explains; you both decide.'),
      findsOneWidget,
    );
  });

  testWidgets('shows green Within agreed wastage verdict when loss is small',
      (tester) async {
    final store = await _createAgreedDemoStore(
      pieceGrossMg: 48500,
      scrapGrossMg: 500,
    );
    await _openReconcile(tester, store: store);

    expect(find.text('Within agreed wastage'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Settle with no excess'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Settle with no excess'), findsOneWidget);
  });

  testWidgets(
      'shows red looksWrong verdict and negative loss safely when returned > issued',
      (tester) async {
    final store = await _createAgreedDemoStore(
      pieceGrossMg: 51000,
      scrapGrossMg: 0,
    );
    await _openReconcile(tester, store: store);

    expect(
      find.text('Check entries — more returned than issued'),
      findsOneWidget,
    );
    expect(find.text('-0.916 g'), findsOneWidget);
    expect(find.text('-1.000 g'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows no agreed entries verdict and pending notice on fresh A-214',
      (tester) async {
    await _openReconcile(tester);

    expect(find.text('No agreed entries yet'), findsOneWidget);
    expect(
      find.text('1 pending entries are not counted until both sides confirm.'),
      findsOneWidget,
    );
    expect(find.text('Propose settlement'), findsNothing);
  });

  testWidgets(
      'demo job A-214 can be settled by both parties with labour deduction',
      (tester) async {
    final store = await _createAgreedDemoStore();
    final container = await _openReconcile(
      tester,
      store: store,
      role: Role.jeweller,
    );

    await tester.scrollUntilVisible(
      find.text('Deduct value from labour'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deduct value from labour'));
    await tester.pumpAndSettle();

    await tester.enterText(_fieldWithLabel('Fine gold rate (₹ / g)'), '8000');
    await tester.pump();

    expect(find.text('Deduction amount: ₹1832.00'), findsOneWidget);

    final proposeButton = find.text('Propose settlement');
    await tester.scrollUntilVisible(
      proposeButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(proposeButton);
    await tester.pumpAndSettle();
    await tester.tap(proposeButton);
    await tester.pumpAndSettle();

    expect(find.text('Proposed settlement'), findsOneWidget);
    expect(find.text('Waiting for karigar'), findsOneWidget);
    expect(find.text('Amount: ₹1832.00'), findsOneWidget);

    // Switch to karigar and confirm the proposed settlement on ReconcileScreen.
    final jobId = store.jobs.single.id;
    container.read(routerProvider).go(AppRoutes.login);
    await tester.pumpAndSettle();
    await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);
    container.read(routerProvider).go(AppRoutes.jobReconcilePath(jobId));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Confirm'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Confirm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('Settlement agreed'), findsOneWidget);
    expect(find.text('✓✓ Both agreed'), findsOneWidget);
    expect(store.jobStatusOf(store.jobs.single), JobStatus.settled);
  });

  testWidgets(
      'requires reason for Accept excess with reason and allows flagging settlement',
      (tester) async {
    final store = await _createAgreedDemoStore();
    final container = await _openReconcile(
      tester,
      store: store,
      role: Role.jeweller,
    );

    await tester.scrollUntilVisible(
      find.text('Accept excess with reason'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Accept excess with reason'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept excess with reason'));
    await tester.pumpAndSettle();

    final proposeButton = find.text('Propose settlement');
    await tester.scrollUntilVisible(
      proposeButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(proposeButton);
    await tester.pumpAndSettle();
    await tester.tap(proposeButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Please write a reason for accepting the excess.'),
      findsOneWidget,
    );

    await tester.enterText(
      _fieldWithLabel('Reason (required)'),
      'Heavy filigree work',
    );
    await tester.pump();
    await tester.ensureVisible(proposeButton);
    await tester.pumpAndSettle();
    await tester.tap(proposeButton);
    await tester.pumpAndSettle();

    expect(find.text('Proposed settlement'), findsOneWidget);

    // Karigar flags the settlement proposal.
    final jobId = store.jobs.single.id;
    container.read(routerProvider).go(AppRoutes.login);
    await tester.pumpAndSettle();
    await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);
    container.read(routerProvider).go(AppRoutes.jobReconcilePath(jobId));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text("Something's wrong"),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text("Something's wrong"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Something's wrong"));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextFormField),
      ),
      'Prefer returning gold',
    );
    await tester.tap(find.text('Send flag'));
    await tester.pumpAndSettle();

    expect(find.text('⚑ Flagged'), findsOneWidget);
    expect(find.text('Reason: Prefer returning gold'), findsOneWidget);
    expect(find.text('Propose settlement'), findsOneWidget);
  });

  testWidgets('shows error state and retries when loading balance fails',
      (tester) async {
    final container = await _openReconcile(tester, signIn: false);

    expect(
      find.text('Could not load balance. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsOneWidget);

    await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('No agreed entries yet'), findsOneWidget);
  });

  testWidgets('renders cleanly on a 360 px wide screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = await _createAgreedDemoStore();
    await _openReconcile(tester, store: store);

    expect(find.text('Over the agreed wastage'), findsOneWidget);
    expect(find.text('Excess loss in 22K'), findsOneWidget);
    expect(_semanticsLabel('Excess loss: 0.250 g (22K)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('renders without error in "$code" locale', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      final store = await _createAgreedDemoStore();
      await _openReconcile(tester, store: store);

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
      expect(tester.takeException(), isNull);
    });
  }
}
