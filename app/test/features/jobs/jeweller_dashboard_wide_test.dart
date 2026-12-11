// P2.5: wide screens. From 1000 px the jeweller dashboard has two columns
// (numbers on the left, jobs on the right), centred and no wider than
// 1200 px. Phones keep the single column.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/features/jobs/jeweller_home_screen.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/form_parts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/profile_language.dart';

Future<void> _openAt(
  WidgetTester tester,
  Size size, {
  String route = AppRoutes.jewellerHome,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final store = speakDeviceLanguage(
    FakeStore(clock: () => DateTime(2026, 12, 9)),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [fakeStoreProvider.overrideWithValue(store)],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );
  await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
  container.read(routerProvider).go(route);
  await tester.pumpAndSettle();
}

const _statsColumn = ValueKey('dashboard-stats-column');
const _jobsColumn = ValueKey('dashboard-jobs-column');

void main() {
  testWidgets('1280 px: numbers on the left, jobs on the right', (
    tester,
  ) async {
    await _openAt(tester, const Size(1280, 900));

    final stats = tester.getRect(find.byKey(_statsColumn));
    final jobs = tester.getRect(find.byKey(_jobsColumn));
    expect(stats.width, JewellerHomeScreen.statsColumnWidth);
    expect(stats.right, lessThan(jobs.left));
    expect(stats.top, jobs.top);

    // Every tile is in the left column, the job card in the right.
    for (final key in ['stat-gold-out', 'stat-open-jobs', 'stat-flagged']) {
      expect(
        find.descendant(
          of: find.byKey(_statsColumn),
          matching: find.byKey(ValueKey(key)),
        ),
        findsOneWidget,
        reason: key,
      );
    }
    expect(
      find.descendant(
        of: find.byKey(_jobsColumn),
        matching: find.text('A-214'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('very wide (1920 px): stays 1200 px and centred', (tester) async {
    await _openAt(tester, const Size(1920, 1000));

    final left = tester.getRect(find.byKey(_statsColumn)).left;
    final right = tester.getRect(find.byKey(_jobsColumn)).right;
    expect(right - left, lessThanOrEqualTo(JewellerHomeScreen.wideMaxWidth));
    // Equal space on both sides.
    expect(left, closeTo(1920 - right, 1));
  });

  for (final size in [const Size(360, 740), const Size(800, 900)]) {
    testWidgets('${size.width.toInt()} px: single column as before', (
      tester,
    ) async {
      await _openAt(tester, size);

      expect(find.byKey(_statsColumn), findsNothing);
      expect(find.byKey(_jobsColumn), findsNothing);
      final gold = tester.getRect(find.byKey(const ValueKey('stat-gold-out')));
      expect(
        tester.getTopLeft(find.text('A-214')).dy,
        greaterThan(gold.bottom),
      );
    });
  }

  testWidgets('just below 1000 px: still one column; at 1000: two', (
    tester,
  ) async {
    await _openAt(tester, const Size(999, 900));
    expect(find.byKey(_statsColumn), findsNothing);

    tester.view.physicalSize = const Size(1000, 900);
    await tester.pumpAndSettle();
    expect(find.byKey(_statsColumn), findsOneWidget);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('two columns render cleanly in "$code"', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await _openAt(tester, const Size(1280, 900));

      expect(find.byKey(_statsColumn), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the new job form on a 1920 px screen is centred, 640 px '
      'wide', (tester) async {
    await _openAt(tester, const Size(1920, 1000), route: AppRoutes.newJob);
    final section = tester.getRect(find.byType(FormSection).first);
    expect(section.width, lessThanOrEqualTo(640));
    expect(section.left, closeTo(1920 - section.right, 1));
  });
}
