// P2.3(f): the calm karigar home. Waiting cards have a gold border, the
// kind as a chip, the big weight, and Confirm as the one gold action with
// "Something's wrong" calm below it. Section headings show counts. No
// motion here.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/core/theme.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/app_buttons.dart';
import 'package:fairgram/widgets/app_card.dart';
import 'package:fairgram/widgets/status_chip.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/profile_language.dart';

Future<FakeStore> _openHome(
  WidgetTester tester, {
  FakeStore? store,
  Size size = const Size(800, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final fake = speakDeviceLanguage(
    store ?? FakeStore(clock: () => DateTime(2026, 12, 9)),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [fakeStoreProvider.overrideWithValue(fake)],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );
  await container.read(authRepositoryProvider).signInAsDemo(Role.karigar);
  container.read(routerProvider).go(AppRoutes.karigarHome);
  await tester.pumpAndSettle();
  return fake;
}

Finder _waitingCard() => find.ancestor(
  of: find.text('A-214 · Entry #1'),
  matching: find.byType(AppCard),
);

void main() {
  testWidgets('waiting card: gold border, kind chip, Confirm is the one gold '
      'action', (tester) async {
    await _openHome(tester);

    expect(tester.widget<AppCard>(_waitingCard()).highlighted, isTrue);
    final kind = find.ancestor(
      of: find.text('Gold issued'),
      matching: find.byType(StatusChip),
    );
    expect(tester.widget<StatusChip>(kind).kind, StatusKind.info);
    expect(
      find.descendant(of: _waitingCard(), matching: find.byType(GoldButton)),
      findsOneWidget,
    );
    final flag = tester.widget<SecondaryButton>(
      find.descendant(
        of: _waitingCard(),
        matching: find.byType(SecondaryButton),
      ),
    );
    expect(flag.destructive, isTrue);
  });

  testWidgets('Confirm is full width with Something\'s wrong below it', (
    tester,
  ) async {
    await _openHome(tester);

    final confirm = tester.getRect(find.byType(GoldButton));
    final flag = tester.getRect(find.byType(SecondaryButton));
    expect(confirm.width, closeTo(flag.width, 0.5));
    expect(confirm.bottom, lessThan(flag.top));
  });

  testWidgets('section headings show how many items they hold', (tester) async {
    await _openHome(tester);

    Finder count(String title) => find.descendant(
      of: find.byKey(ValueKey('count-$title')),
      matching: find.text('1'),
    );
    expect(count('Waiting for you'), findsOneWidget);
    expect(count('My jobs'), findsOneWidget);
  });

  testWidgets('nothing waiting: All caught up, and no count badge', (
    tester,
  ) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final auth = FakeAuthRepository(store);
    final ledger = FakeLedgerRepository(store);
    await auth.signInAsDemo(Role.karigar);
    await ledger.confirm((await ledger.waitingForMe()).single.id);
    await _openHome(tester, store: store);

    expect(find.text('All caught up'), findsOneWidget);
    expect(find.byKey(const ValueKey('count-Waiting for you')), findsNothing);
  });

  testWidgets('job card: shared status chip and amber waiting chip', (
    tester,
  ) async {
    await _openHome(tester);

    expect(find.byType(JobStatusChip), findsOneWidget);
    final waiting = find.ancestor(
      of: find.text('Waiting (1)'),
      matching: find.byType(StatusChip),
    );
    expect(tester.widget<StatusChip>(waiting).kind, StatusKind.pending);
  });

  testWidgets('calm: nothing keeps moving once the screen has loaded', (
    tester,
  ) async {
    await _openHome(tester);
    expect(tester.hasRunningAnimations, isFalse);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('phone "$code": Confirm and flag are 56 px+, no overflow', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await _openHome(tester, size: const Size(360, 900));

      final strings = lookupAppLocalizations(Locale(code));
      for (final label in [strings.confirmButton, strings.flagButton]) {
        await tester.ensureVisible(find.text(label));
        expect(
          tester
              .getSize(
                find.ancestor(
                  of: find.text(label),
                  matching: find.byWidgetPredicate(
                    (w) => w is GoldButton || w is SecondaryButton,
                  ),
                ),
              )
              .height,
          greaterThanOrEqualTo(minTouchTarget),
          reason: label,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
