// P2.3(e): the new job and return forms, grouped into sections, with big
// choice tiles, a gold live preview and a gold submit button.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/core/theme.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/app_buttons.dart';
import 'package:fairgram/widgets/form_parts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/profile_language.dart';

Future<FakeStore> _open(
  WidgetTester tester,
  Role role,
  String Function(String jobId) route, {
  Size size = const Size(900, 2000),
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
  await container.read(authRepositoryProvider).signInAsDemo(role);
  container.read(routerProvider).go(route(store.jobs.single.id));
  await tester.pumpAndSettle();
  return store;
}

Finder _section(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(FormSection));

void main() {
  group('New job', () {
    testWidgets('three sections, in order', (tester) async {
      await _open(tester, Role.jeweller, (_) => AppRoutes.newJob);

      final tops = [
        for (final t in ['Job details', 'Gold and terms', 'Weight'])
          tester.getTopLeft(_section(t)).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(
        find.descendant(
          of: _section('Job details'),
          matching: find.text('Job code'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _section('Gold and terms'),
          matching: find.text('22K (916)'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('typing a weight shows the gold preview inside Weight', (
      tester,
    ) async {
      await _open(tester, Role.jeweller, (_) => AppRoutes.newJob);
      final goldField = find.ancestor(
        of: find.text('Gold weight (g)'),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(goldField, '50');
      await tester.pump();

      // engine.fineMg(50000, 0, 916) = 45800
      expect(
        find.descendant(
          of: _section('Weight'),
          matching: find.text('Fine gold: 45.800 g'),
        ),
        findsOneWidget,
      );
      expect(find.byType(WeightPreviewCard), findsOneWidget);
    });

    testWidgets('the submit button is the gold button', (tester) async {
      await _open(tester, Role.jeweller, (_) => AppRoutes.newJob);
      expect(
        find.widgetWithText(GoldButton, 'Create job & issue gold'),
        findsOneWidget,
      );
    });
  });

  group('Return', () {
    testWidgets('two sections; Pieces is chosen first, tapping Scrap moves '
        'the check', (tester) async {
      await _open(tester, Role.karigar, AppRoutes.jobReturnPath);

      expect(_section('What is coming back'), findsOneWidget);
      expect(_section('Weight'), findsOneWidget);

      Finder checkIn(String label) => find.descendant(
        of: find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
        matching: find.byIcon(Icons.check_circle),
      );
      expect(checkIn('Pieces'), findsOneWidget);
      expect(checkIn('Scrap'), findsNothing);

      await tester.tap(find.text('Scrap'));
      await tester.pump();
      expect(checkIn('Scrap'), findsOneWidget);
      expect(checkIn('Pieces'), findsNothing);
    });

    testWidgets('the submit button is the gold button', (tester) async {
      await _open(tester, Role.karigar, AppRoutes.jobReturnPath);
      expect(find.widgetWithText(GoldButton, 'Record return'), findsOneWidget);
    });

    for (final code in ['en', 'kn', 'hi', 'ta']) {
      testWidgets('karigar phone "$code": Pieces and Scrap side by side, '
          'equal and at least 56 px', (tester) async {
        tester.platformDispatcher.localesTestValue = [Locale(code)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await _open(
          tester,
          Role.karigar,
          AppRoutes.jobReturnPath,
          size: const Size(360, 800),
        );

        final strings = lookupAppLocalizations(Locale(code));
        Rect tile(String label) => tester.getRect(
          find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
        );
        final pieces = tile(strings.returnPiecesOption);
        final scrap = tile(strings.returnScrapOption);
        expect(pieces.top, scrap.top);
        expect(pieces.height, scrap.height);
        expect(pieces.height, greaterThanOrEqualTo(minTouchTarget));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
