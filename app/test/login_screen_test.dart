// The login screen on the fake data: sign-in errors and "Switch role".
// The same screen signs in to Supabase when the app runs with env.json.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/data/repositories.dart';
import 'package:fairgram/features/jobs/jeweller_home_screen.dart';
import 'package:fairgram/features/karigar/karigar_home_screen.dart';
import 'package:fairgram/features/login/login_screen.dart';
import 'package:fairgram/features/login/switch_role_button.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:fairgram/data/fake_repositories.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> startApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(FakeStore())),
        ...overrides,
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(LoginScreen)));
}

/// A login that always fails, like a wrong password or no internet.
class FailingAuth implements AuthRepository {
  @override
  Profile? get currentProfile => null;

  @override
  Future<Profile> signInAsDemo(Role role) async =>
      throw StateError('Invalid login credentials');

  @override
  Future<void> signOut() async {}
}

final switchButton = find.byType(SwitchRoleButton);
Finder switchLabel(String text) =>
    find.descendant(of: switchButton, matching: find.text(text));

void main() {
  test('the other role and its home', () {
    expect(otherRole(Role.jeweller), Role.karigar);
    expect(otherRole(Role.karigar), Role.jeweller);
    expect(homeOf(Role.jeweller), AppRoutes.jewellerHome);
    expect(homeOf(Role.karigar), AppRoutes.karigarHome);
  });

  testWidgets('nobody signed in: no Switch role button', (tester) async {
    await startApp(tester);
    expect(find.byIcon(Icons.swap_horiz), findsNothing);
  });

  testWidgets('signed in as jeweller: Switch role signs in as karigar', (
    tester,
  ) async {
    final container = await startApp(tester);
    await tester.tap(find.text('Try as Jeweller'));
    await tester.pumpAndSettle();
    expect(find.byType(JewellerHomeScreen), findsOneWidget);

    // Back to the login screen, still signed in.
    container.read(routerProvider).go(AppRoutes.login);
    await tester.pumpAndSettle();
    expect(switchLabel('Try as Karigar'), findsOneWidget);
    expect(tester.getSize(switchButton).height, greaterThanOrEqualTo(56));

    await tester.tap(switchButton);
    await tester.pumpAndSettle();
    expect(find.byType(KarigarHomeScreen), findsOneWidget);
    expect(
      container.read(authRepositoryProvider).currentProfile?.role,
      Role.karigar,
    );

    // And back again.
    container.read(routerProvider).go(AppRoutes.login);
    await tester.pumpAndSettle();
    expect(switchLabel('Try as Jeweller'), findsOneWidget);
    await tester.tap(switchButton);
    await tester.pumpAndSettle();
    expect(find.byType(JewellerHomeScreen), findsOneWidget);
  });

  testWidgets('a failed sign-in shows the error and stays on login', (
    tester,
  ) async {
    await startApp(
      tester,
      overrides: [authRepositoryProvider.overrideWithValue(FailingAuth())],
    );
    await tester.tap(find.text('Try as Karigar'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('Invalid login credentials'), findsOneWidget);

    // The buttons work again afterwards.
    final button = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Try as Karigar'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.onPressed, isNotNull);
  });
}
