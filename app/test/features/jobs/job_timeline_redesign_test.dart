// P2.3(c): the job timeline's new look. Overview and Timeline sections,
// the four-step stepper driven by the job's real state, entry cards that
// say who has confirmed, and Confirm as the one gold action on a card.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/core/theme.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/app_buttons.dart';
import 'package:fairgram/widgets/app_card.dart';
import 'package:fairgram/widgets/progress_stepper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/profile_language.dart';

Future<void> _openTimeline(
  WidgetTester tester,
  FakeStore store, {
  Role role = Role.jeweller,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(store)),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );
  await container.read(authRepositoryProvider).signInAsDemo(role);
  container
      .read(routerProvider)
      .go(AppRoutes.jobTimelinePath(store.jobs.single.id));
  await tester.pumpAndSettle();
}

FakeStore _store() => FakeStore(clock: () => DateTime(2026, 12, 9));

void _useSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _showEntry(WidgetTester tester, String text) =>
    tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );

JobStage _stepperStage(WidgetTester tester) =>
    tester.widget<ProgressStepper>(find.byType(ProgressStepper)).current;

void main() {
  testWidgets('Overview and Timeline sections, stepper at Issued', (
    tester,
  ) async {
    _useSize(tester, const Size(1000, 1200));
    await _openTimeline(tester, _store());

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Record verified'), findsOneWidget);
    expect(_stepperStage(tester), JobStage.issued);
    expect(find.text('Both confirmed'), findsOneWidget, reason: 'step label');
  });

  testWidgets('each entry says who confirmed: jeweller yes, karigar not yet', (
    tester,
  ) async {
    _useSize(tester, const Size(1000, 1200));
    await _openTimeline(tester, _store());

    expect(find.text('Jeweller confirmed'), findsOneWidget);
    expect(find.text('Karigar: not yet'), findsOneWidget);
  });

  testWidgets('after the karigar confirms: both confirmed, Both agreed chip', (
    tester,
  ) async {
    _useSize(tester, const Size(1000, 1200));
    final store = _store();
    final auth = FakeAuthRepository(store);
    final ledger = FakeLedgerRepository(store);
    await auth.signInAsDemo(Role.karigar);
    await ledger.confirm((await ledger.waitingForMe()).single.id);
    await _openTimeline(tester, store);

    expect(find.text('Jeweller confirmed'), findsOneWidget);
    expect(find.text('Karigar confirmed'), findsOneWidget);
    expect(find.text('✓✓ Both agreed'), findsOneWidget);
  });

  testWidgets('stepper follows A-214 to Both confirmed after the returns', (
    tester,
  ) async {
    _useSize(tester, const Size(1000, 1600));
    final store = _store();
    final auth = FakeAuthRepository(store);
    final ledger = FakeLedgerRepository(store);
    final jobId = store.jobs.single.id;
    await auth.signInAsDemo(Role.karigar);
    await ledger.confirm((await ledger.waitingForMe()).single.id);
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
    await _openTimeline(tester, store);

    expect(_stepperStage(tester), JobStage.bothConfirmed);
  });

  testWidgets('a flagged entry marks the stepper for attention', (
    tester,
  ) async {
    _useSize(tester, const Size(1000, 1200));
    final store = _store();
    final auth = FakeAuthRepository(store);
    final ledger = FakeLedgerRepository(store);
    await auth.signInAsDemo(Role.karigar);
    await ledger.flag(
      (await ledger.waitingForMe()).single.id,
      'Scale showed 49.500 g',
    );
    await _openTimeline(tester, store);

    final stepper = tester.widget<ProgressStepper>(
      find.byType(ProgressStepper),
    );
    expect(stepper.needsAttention, isTrue);
  });

  testWidgets(
    'waiting for me: a gold-bordered card, gold Confirm, red-outlined '
    "Something's wrong",
    (tester) async {
      _useSize(tester, const Size(1000, 1200));
      await _openTimeline(tester, _store(), role: Role.karigar);

      final card = find.ancestor(
        of: find.text('Entry #1'),
        matching: find.byType(AppCard),
      );
      expect(tester.widget<AppCard>(card).highlighted, isTrue);
      expect(
        find.descendant(of: card, matching: find.byType(GoldButton)),
        findsOneWidget,
      );
      final flag = tester.widget<SecondaryButton>(
        find.descendant(of: card, matching: find.byType(SecondaryButton)),
      );
      expect(flag.destructive, isTrue);
    },
  );

  testWidgets('not waiting for me: no buttons, no gold border', (tester) async {
    _useSize(tester, const Size(1000, 1200));
    await _openTimeline(tester, _store());

    final card = find.ancestor(
      of: find.text('Entry #1'),
      matching: find.byType(AppCard),
    );
    expect(tester.widget<AppCard>(card).highlighted, isFalse);
    expect(
      find.descendant(of: card, matching: find.byType(GoldButton)),
      findsNothing,
    );
  });

  testWidgets('phone: Confirm sits above Something\'s wrong, both 56 px+', (
    tester,
  ) async {
    _useSize(tester, const Size(360, 740));
    await _openTimeline(tester, _store(), role: Role.karigar);
    await _showEntry(tester, 'Confirm');

    final confirm = tester.getRect(find.widgetWithText(GoldButton, 'Confirm'));
    final flag = tester.getRect(
      find.widgetWithText(SecondaryButton, "Something's wrong"),
    );
    expect(confirm.bottom, lessThanOrEqualTo(flag.top));
    expect(confirm.height, greaterThanOrEqualTo(minTouchTarget));
    expect(flag.height, greaterThanOrEqualTo(minTouchTarget));
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide: the two buttons sit side by side', (tester) async {
    _useSize(tester, const Size(1000, 1200));
    await _openTimeline(tester, _store(), role: Role.karigar);

    final confirm = tester.getRect(find.widgetWithText(GoldButton, 'Confirm'));
    final flag = tester.getRect(
      find.widgetWithText(SecondaryButton, "Something's wrong"),
    );
    expect(confirm.top, flag.top);
    expect(flag.right, lessThan(confirm.left));
  });

  testWidgets('bottom bar: Return is calm, Reconcile is the gold action', (
    tester,
  ) async {
    await _openTimeline(tester, _store());

    expect(find.widgetWithText(SecondaryButton, 'Return'), findsOneWidget);
    expect(find.widgetWithText(GoldButton, 'Reconcile'), findsOneWidget);
  });

  testWidgets('Kannada: who-confirmed line is translated', (tester) async {
    _useSize(tester, const Size(1000, 1200));
    tester.platformDispatcher.localesTestValue = [const Locale('kn')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await _openTimeline(tester, _store());

    expect(find.text('ಜ್ಯುವೆಲರ್ ದೃಢೀಕರಿಸಿದ್ದಾರೆ'), findsOneWidget);
    expect(find.text('ಕಾರಿಗರ್: ಇನ್ನೂ ಇಲ್ಲ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
