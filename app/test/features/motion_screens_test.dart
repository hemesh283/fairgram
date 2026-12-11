// P2.4: where the motion is used. Dashboard tiles and job cards fade in
// and tilt; timeline entries fade in; confirming shows the success tick.
// The karigar home stays calm: none of it there.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/motion.dart';
import 'package:fairgram/widgets/stat_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/profile_language.dart';

Future<void> _open(
  WidgetTester tester,
  Role role,
  String Function(String jobId) route,
) async {
  tester.view.physicalSize = const Size(900, 1800);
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
  await container.read(authRepositoryProvider).signInAsDemo(role);
  container.read(routerProvider).go(route(store.jobs.single.id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dashboard: every tile and job card fades in and tilts', (
    tester,
  ) async {
    await _open(tester, Role.jeweller, (_) => AppRoutes.jewellerHome);

    for (final tile in find.byType(StatTile).evaluate()) {
      final finder = find.byWidget(tile.widget);
      expect(
        find.ancestor(of: finder, matching: find.byType(TiltOnHover)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: finder, matching: find.byType(FadeSlideIn)),
        findsOneWidget,
      );
    }
    expect(
      find.ancestor(of: find.text('A-214'), matching: find.byType(TiltOnHover)),
      findsOneWidget,
    );
  });

  testWidgets('timeline: entries fade in; confirming shows the success tick '
      'then it goes', (tester) async {
    await _open(tester, Role.karigar, AppRoutes.jobTimelinePath);

    expect(
      find.ancestor(
        of: find.text('Entry #1'),
        matching: find.byType(FadeSlideIn),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(SuccessTick), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(SuccessTick), findsNothing);
  });

  testWidgets('reduced motion: confirming shows no tick, only the message', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(tester, Role.karigar, AppRoutes.jobTimelinePath);

    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(SuccessTick), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Confirmed.'), findsOneWidget);
  });

  testWidgets('karigar home stays calm: no fade-ins, tilt or tick', (
    tester,
  ) async {
    await _open(tester, Role.karigar, (_) => AppRoutes.karigarHome);

    expect(find.byType(FadeSlideIn), findsNothing);
    expect(find.byType(TiltOnHover), findsNothing);
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(SuccessTick), findsNothing);
  });
}
