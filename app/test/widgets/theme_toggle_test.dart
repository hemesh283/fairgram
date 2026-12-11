// P2.1: the app follows the device's light/dark setting, and the sun/moon
// button in the app bars switches it.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/core/theme.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/theme_toggle.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/profile_language.dart';

Future<ProviderContainer> _startApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(FakeStore())),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(FairGramApp)));
}

Brightness _brightnessOnScreen(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

void _setDeviceDark(WidgetTester tester) {
  tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
}

Future<void> _goHome(
  WidgetTester tester,
  ProviderContainer container,
  Role role,
) async {
  await container.read(authRepositoryProvider).signInAsDemo(role);
  container
      .read(routerProvider)
      .go(
        role == Role.jeweller ? AppRoutes.jewellerHome : AppRoutes.karigarHome,
      );
  await tester.pumpAndSettle();
}

void main() {
  test('starts by following the device', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('toggling picks the opposite of what is on screen', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(themeModeProvider.notifier);

    notifier.toggleFrom(Brightness.light);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    notifier.toggleFrom(Brightness.dark);
    expect(container.read(themeModeProvider), ThemeMode.light);
  });

  testWidgets('a light device gets the light theme', (tester) async {
    await _startApp(tester);
    expect(_brightnessOnScreen(tester), Brightness.light);
  });

  testWidgets('a dark device gets the dark theme', (tester) async {
    _setDeviceDark(tester);
    await _startApp(tester);
    expect(_brightnessOnScreen(tester), Brightness.dark);
    expect(
      Theme.of(tester.element(find.byType(Scaffold).first)).colorScheme.surface,
      darkColors.surface,
    );
  });

  testWidgets('login: the moon button switches to dark, the sun back', (
    tester,
  ) async {
    await _startApp(tester);

    final toggle = find.byType(ThemeToggleButton);
    expect(toggle, findsOneWidget);
    expect(tester.getSize(toggle).height, greaterThanOrEqualTo(minTouchTarget));
    expect(find.byTooltip('Dark theme'), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(_brightnessOnScreen(tester), Brightness.dark);
    expect(find.byTooltip('Light theme'), findsOneWidget);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(_brightnessOnScreen(tester), Brightness.light);
  });

  testWidgets('on a dark device the first tap switches to light', (
    tester,
  ) async {
    _setDeviceDark(tester);
    await _startApp(tester);

    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();
    expect(_brightnessOnScreen(tester), Brightness.light);
  });

  testWidgets('the choice stays when moving to another screen', (tester) async {
    final container = await _startApp(tester);
    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();

    await _goHome(tester, container, Role.jeweller);
    expect(_brightnessOnScreen(tester), Brightness.dark);
  });

  testWidgets('wide home screens show the toggle in the app bar', (
    tester,
  ) async {
    final container = await _startApp(tester);
    for (final role in Role.values) {
      await _goHome(tester, container, role);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(ThemeToggleButton),
        ),
        findsOneWidget,
        reason: role.name,
      );
    }
  });

  testWidgets('job timeline shows the toggle in the app bar', (tester) async {
    final container = await _startApp(tester);
    await _goHome(tester, container, Role.jeweller);
    final jobId = container.read(fakeStoreProvider).jobs.single.id;
    container.read(routerProvider).go(AppRoutes.jobTimelinePath(jobId));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(ThemeToggleButton),
      ),
      findsOneWidget,
    );
  });

  testWidgets('phone: the ⋮ menu has the theme switch with its label', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = await _startApp(tester);
    await _goHome(tester, container, Role.karigar);

    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.more_vert),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dark theme'), findsOneWidget);

    await tester.tap(find.text('Dark theme'));
    await tester.pumpAndSettle();
    expect(_brightnessOnScreen(tester), Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}
