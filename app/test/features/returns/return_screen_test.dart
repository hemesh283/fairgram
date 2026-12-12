import 'package:fairgram/core/router.dart';
import 'package:fairgram/core/weight_engine.dart' as engine;
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/features/jobs/job_timeline_screen.dart';
import 'package:fairgram/features/returns/return_screen.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> _openReturnScreen(
  WidgetTester tester, {
  FakeStore? store,
  Role role = Role.jeweller,
  bool signIn = true,
  bool viaTimeline = false,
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
  if (viaTimeline) {
    container.read(routerProvider).go(AppRoutes.jobTimelinePath(targetJobId));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Return'));
    await tester.pumpAndSettle();
  } else {
    container.read(routerProvider).go(AppRoutes.jobReturnPath(targetJobId));
    await tester.pumpAndSettle();
  }
  return container;
}

Finder _fieldWithLabel(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(TextFormField),
    );

void main() {
  testWidgets('loads job context and defaults to Pieces and job purity (22K)',
      (tester) async {
    await _openReturnScreen(tester);

    expect(find.byType(ReturnScreen), findsOneWidget);
    expect(find.text('A-214'), findsOneWidget);
    expect(find.text('Bridal necklace'), findsOneWidget);
    expect(find.text('Pieces'), findsOneWidget);
    expect(find.text('Scrap'), findsOneWidget);
    expect(find.text('22K (916)'), findsOneWidget);
    expect(find.text('18K (750)'), findsOneWidget);
    expect(find.text('24K (999)'), findsOneWidget);
  });

  testWidgets('shows live formatMg and fineMg preview with stones and purity',
      (tester) async {
    await _openReturnScreen(tester);

    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '47.7');
    await tester.pump();

    expect(find.text('Weight: 47.700 g'), findsOneWidget);
    expect(
      find.text(
        'Fine gold: ${engine.formatMg(engine.fineMg(47700, 0, 916))}',
      ),
      findsOneWidget,
    );

    await tester.enterText(_fieldWithLabel('Stone weight (g, optional)'), '1.2');
    await tester.pump();

    expect(find.text('Stones: 1.200 g'), findsOneWidget);
    expect(
      find.text(
        'Fine gold: ${engine.formatMg(engine.fineMg(47700, 1200, 916))}',
      ),
      findsOneWidget,
    );

    final chip18k = find.text('18K (750)');
    await tester.ensureVisible(chip18k);
    await tester.pumpAndSettle();
    await tester.tap(chip18k);
    await tester.pump();

    expect(
      find.text(
        'Fine gold: ${engine.formatMg(engine.fineMg(47700, 1200, 750))}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('rejects invalid weights and stone weight exceeding gold weight',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openReturnScreen(tester, store: store);

    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '12.3456');
    await tester.pump();
    final submitButton = find.widgetWithText(FilledButton, 'Record return');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Enter a valid weight with up to 3 decimals (e.g. 20.000).'),
      findsOneWidget,
    );
    expect(store.entries.length, 1);

    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '10');
    await tester.enterText(
      _fieldWithLabel('Stone weight (g, optional)'),
      '12',
    );
    await tester.pump();
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Stone weight cannot exceed gold weight.'), findsOneWidget);
    expect(store.entries.length, 1);
  });

  testWidgets(
      'records piece return from timeline, pops back, and refreshes timeline',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openReturnScreen(tester, store: store, viaTimeline: true);

    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '47.7');
    await tester.enterText(
      _fieldWithLabel('Note (optional)'),
      'Finished necklace',
    );
    await tester.pump();

    final submitButton = find.widgetWithText(FilledButton, 'Record return');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.byType(JobTimelineScreen), findsOneWidget);
    expect(store.entries.length, 2);
    final added = store.entries[1];
    expect(added.kind, EntryKind.returnPiece);
    expect(added.grossMg, 47700);
    expect(added.stoneMg, 0);
    expect(added.purityPpt, 916);
    expect(added.note, 'Finished necklace');

    await tester.scrollUntilVisible(
      find.text('47.700 g'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Entry #2'), findsOneWidget);
    expect(find.text('Pieces returned'), findsOneWidget);
  });

  testWidgets('records scrap return when Scrap option is selected',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openReturnScreen(tester, store: store, role: Role.karigar);

    await tester.tap(find.text('Scrap'));
    await tester.pumpAndSettle();
    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '0.55');
    await tester.pump();

    final submitButton = find.widgetWithText(FilledButton, 'Record return');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(store.entries.length, 2);
    final added = store.entries[1];
    expect(added.kind, EntryKind.returnScrap);
    expect(added.grossMg, 550);
    expect(added.purityPpt, 916);
  });

  testWidgets('shows error state and retries when loading job fails',
      (tester) async {
    final container = await _openReturnScreen(tester, signIn: false);

    expect(
      find.text('Could not load job details. Please try again.'),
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

    await _openReturnScreen(tester);

    expect(find.text('A-214'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('renders without error in "$code" locale', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await _openReturnScreen(tester);

      expect(find.text('A-214'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
