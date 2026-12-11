import 'package:fairgram/core/router.dart';
import 'package:fairgram/core/weight_engine.dart' as engine;
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/features/issue/new_job_screen.dart';
import 'package:fairgram/features/jobs/jeweller_home_screen.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> _openNewJobScreen(
  WidgetTester tester, {
  FakeStore? store,
  bool signIn = true,
  bool viaJewellerHome = false,
}) async {
  final fakeStore = store ?? FakeStore(clock: () => DateTime(2026, 12, 9));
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
    await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
  }
  if (viaJewellerHome) {
    container.read(routerProvider).go(AppRoutes.jewellerHome);
    await tester.pumpAndSettle();
    await tester.tap(find.text('New job'));
    await tester.pumpAndSettle();
  } else {
    container.read(routerProvider).go(AppRoutes.newJob);
    await tester.pumpAndSettle();
  }
  return container;
}

Finder _fieldWithLabel(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(TextFormField),
    );

void main() {
  testWidgets('loads karigar, default wastage, and purity chips',
      (tester) async {
    await _openNewJobScreen(tester);

    expect(find.byType(NewJobScreen), findsOneWidget);
    expect(find.text('Manjunath (Demo Karigar)'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('22K (916)'), findsOneWidget);
    expect(find.text('18K (750)'), findsOneWidget);
    expect(find.text('24K (999)'), findsOneWidget);
  });

  testWidgets('shows typed weight back with formatMg and updates with stone/purity',
      (tester) async {
    await _openNewJobScreen(tester);

    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '20');
    await tester.pump();

    expect(find.text('Weight: 20.000 g'), findsOneWidget);
    expect(
      find.text('Fine gold: ${engine.formatMg(engine.fineMg(20000, 0, 916))}'),
      findsOneWidget,
    );

    await tester.enterText(_fieldWithLabel('Stone weight (g, optional)'), '1.5');
    await tester.pump();

    expect(find.text('Stones: 1.500 g'), findsOneWidget);
    expect(
      find.text(
        'Fine gold: ${engine.formatMg(engine.fineMg(20000, 1500, 916))}',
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
        'Fine gold: ${engine.formatMg(engine.fineMg(20000, 1500, 750))}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('rejects "12.3456" weight and does not create a job',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openNewJobScreen(tester, store: store);

    await tester.enterText(_fieldWithLabel('Job code'), 'A-215');
    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '12.3456');
    await tester.pump();

    final submitButton = find.text('Create job & issue gold');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Enter a valid weight with up to 3 decimals (e.g. 20.000).'),
      findsOneWidget,
    );
    expect(find.byType(NewJobScreen), findsOneWidget);
    expect(store.jobs.length, 1);
  });

  testWidgets('rejects stone weight greater than gold weight', (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    await _openNewJobScreen(tester, store: store);

    await tester.enterText(_fieldWithLabel('Job code'), 'A-215');
    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '10');
    await tester.enterText(_fieldWithLabel('Stone weight (g, optional)'), '12');
    await tester.pump();

    final submitButton = find.text('Create job & issue gold');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Stone weight cannot exceed gold weight.'), findsOneWidget);
    expect(store.jobs.length, 1);
  });

  testWidgets('creating A-215 with 20.000 g makes it appear in jeweller list',
      (tester) async {
    final store = FakeStore(clock: () => DateTime(2026, 12, 9));
    final container = await _openNewJobScreen(
      tester,
      store: store,
      viaJewellerHome: true,
    );

    await tester.enterText(_fieldWithLabel('Job code'), 'A-215');
    await tester.enterText(_fieldWithLabel('Description'), 'Gold bangles');
    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '20.000');
    await tester.pump();

    expect(find.text('Weight: 20.000 g'), findsOneWidget);

    final submitButton = find.text('Create job & issue gold');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.byType(JewellerHomeScreen), findsOneWidget);
    expect(find.text('A-215'), findsOneWidget);
    expect(find.text('Gold bangles'), findsOneWidget);

    final created = (await container.read(jobsRepositoryProvider).myJobs())
        .firstWhere((j) => j.code == 'A-215');
    final timeline =
        await container.read(ledgerRepositoryProvider).timeline(created.id);
    expect(timeline.single.grossMg, 20000);
    expect(timeline.single.purityPpt, 916);
  });

  testWidgets('shows error banner when job code already exists', (tester) async {
    await _openNewJobScreen(tester);

    await tester.enterText(_fieldWithLabel('Job code'), 'A-214');
    await tester.enterText(_fieldWithLabel('Gold weight (g)'), '20');
    await tester.pump();

    final submitButton = find.text('Create job & issue gold');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Job A-214 already exists'),
      findsOneWidget,
    );
    expect(find.byType(NewJobScreen), findsOneWidget);
  });

  testWidgets('shows error state and retries when loading karigars fails',
      (tester) async {
    final container = await _openNewJobScreen(tester, signIn: false);

    expect(
      find.text('Could not load karigars. Please try again.'),
      findsOneWidget,
    );

    await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Manjunath (Demo Karigar)'), findsOneWidget);
  });

  testWidgets('renders cleanly on a 360 px wide screen', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _openNewJobScreen(tester);

    expect(find.text('Create job & issue gold'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('renders without error in "$code" locale', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await _openNewJobScreen(tester);

      final strings = lookupAppLocalizations(Locale(code));
      expect(find.text(strings.issueGoldButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
