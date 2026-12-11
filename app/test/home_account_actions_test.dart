// "Switch role" and "Log out" in both home screens' app bars: inline on a
// wide screen, in a ⋮ menu (still icon + label) on a phone.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/features/jobs/jeweller_home_screen.dart';
import 'package:fairgram/features/karigar/karigar_home_screen.dart';
import 'package:fairgram/features/login/login_screen.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> _openHome(WidgetTester tester, Role role) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(FakeStore())),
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
      .go(
        role == Role.jeweller ? AppRoutes.jewellerHome : AppRoutes.karigarHome,
      );
  await tester.pumpAndSettle();
  return container;
}

void _usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Finder _inAppBar(Finder f) =>
    find.descendant(of: find.byType(AppBar), matching: f);

void main() {
  group('wide screen (800 px)', () {
    testWidgets('jeweller home: Switch role opens the karigar home', (
      tester,
    ) async {
      final container = await _openHome(tester, Role.jeweller);

      expect(_inAppBar(find.text('Switch role')), findsOneWidget);
      expect(_inAppBar(find.text('Log out')), findsOneWidget);

      await tester.tap(find.text('Switch role'));
      await tester.pumpAndSettle();

      expect(find.byType(KarigarHomeScreen), findsOneWidget);
      expect(
        container.read(authRepositoryProvider).currentProfile?.role,
        Role.karigar,
      );
    });

    testWidgets('karigar home: Switch role opens the jeweller home', (
      tester,
    ) async {
      await _openHome(tester, Role.karigar);

      await tester.tap(find.text('Switch role'));
      await tester.pumpAndSettle();

      expect(find.byType(JewellerHomeScreen), findsOneWidget);
    });

    testWidgets('buttons are at least 56 px tall', (tester) async {
      await _openHome(tester, Role.karigar);
      for (final label in ['Switch role', 'Log out']) {
        final button = find.ancestor(
          of: find.text(label),
          matching: find.byType(TextButton),
        );
        expect(tester.getSize(button).height, greaterThanOrEqualTo(56));
      }
    });
  });

  group('phone (360 px)', () {
    testWidgets('actions sit in a menu with icons and labels', (tester) async {
      _usePhoneSize(tester);
      await _openHome(tester, Role.karigar);

      expect(_inAppBar(find.text('Switch role')), findsNothing);
      final menu = _inAppBar(find.byIcon(Icons.more_vert));
      expect(menu, findsOneWidget);
      expect(tester.getSize(menu.first).height, greaterThanOrEqualTo(24));

      await tester.tap(menu);
      await tester.pumpAndSettle();

      expect(find.text('Switch role'), findsOneWidget);
      expect(find.text('Try as Jeweller'), findsOneWidget);
      expect(find.byIcon(Icons.swap_horiz), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
      expect(find.byIcon(Icons.logout), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Switch role from the menu opens the other home', (
      tester,
    ) async {
      _usePhoneSize(tester);
      await _openHome(tester, Role.jeweller);

      await tester.tap(_inAppBar(find.byIcon(Icons.more_vert)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Switch role'));
      await tester.pumpAndSettle();

      expect(find.byType(KarigarHomeScreen), findsOneWidget);
    });

    testWidgets('Log out from the menu returns to login', (tester) async {
      _usePhoneSize(tester);
      final container = await _openHome(tester, Role.karigar);

      await tester.tap(_inAppBar(find.byIcon(Icons.more_vert)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(container.read(authRepositoryProvider).currentProfile, isNull);
    });
  });
}
