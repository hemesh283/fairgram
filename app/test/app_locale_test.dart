// P1.3: the screen language follows the logged-in profile's language, and
// the device's language before login (English if the device's language
// isn't one of ours).

import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final en = lookupAppLocalizations(const Locale('en'));
final kn = lookupAppLocalizations(const Locale('kn'));
final hi = lookupAppLocalizations(const Locale('hi'));
final ta = lookupAppLocalizations(const Locale('ta'));

Profile _profile(String language) =>
    Profile(id: 'p', role: Role.karigar, name: 'Ravi', language: language);

void _setDevice(WidgetTester tester, String code) {
  tester.platformDispatcher.localesTestValue = [Locale(code)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// The demo profiles as seeded: jeweller English, karigar Kannada.
Future<FakeStore> _startApp(WidgetTester tester) async {
  final store = FakeStore(clock: () => DateTime(2026, 12, 11));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [fakeStoreProvider.overrideWithValue(store)],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Future<void> _tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('appLocaleFor', () {
    test('nobody logged in: null, so the device language is used', () {
      expect(appLocaleFor(null), isNull);
    });

    test("a logged-in person's own language", () {
      expect(appLocaleFor(_profile('en')), const Locale('en'));
      expect(appLocaleFor(_profile('kn')), const Locale('kn'));
      expect(appLocaleFor(_profile('hi')), const Locale('hi'));
      expect(appLocaleFor(_profile('ta')), const Locale('ta'));
    });

    // Tamil was the example here until L1.2 added it; French is not offered.
    test('a language the app has no text for falls back to the device', () {
      expect(appLocaleFor(_profile('fr')), isNull);
    });
  });

  testWidgets('before login the device language is used', (tester) async {
    _setDevice(tester, 'hi');
    await _startApp(tester);

    expect(find.text(hi.tryAsKarigar), findsOneWidget);
  });

  testWidgets('a device language we lack falls back to English', (
    tester,
  ) async {
    _setDevice(tester, 'fr');
    await _startApp(tester);

    expect(find.text(en.tryAsKarigar), findsOneWidget);
  });

  testWidgets('a Tamil device shows Tamil before login', (tester) async {
    _setDevice(tester, 'ta');
    await _startApp(tester);

    expect(find.text(ta.tryAsKarigar), findsOneWidget);
  });

  testWidgets('karigar (Kannada profile) on an English phone sees Kannada, '
      'and Switch role to the jeweller (English) switches back', (
    tester,
  ) async {
    await _startApp(tester);
    expect(find.text(en.tryAsKarigar), findsOneWidget);

    await _tapAndSettle(tester, find.text(en.tryAsKarigar));
    expect(find.text(kn.karigarHomeTitle), findsOneWidget);
    expect(find.text(kn.karigarWaitingSectionTitle), findsOneWidget);
    expect(find.text(en.karigarWaitingSectionTitle), findsNothing);

    await _tapAndSettle(tester, find.text(kn.switchRoleButton));
    expect(find.text(en.jewellerHomeTitle), findsOneWidget);
  });

  testWidgets('log out returns to the device language', (tester) async {
    _setDevice(tester, 'hi');
    await _startApp(tester);

    await _tapAndSettle(tester, find.text(hi.tryAsKarigar));
    expect(find.text(kn.karigarHomeTitle), findsOneWidget);

    await _tapAndSettle(tester, find.text(kn.logOut));
    expect(find.text(hi.tryAsKarigar), findsOneWidget);
  });

  testWidgets("the profile's language wins over the device's", (
    tester,
  ) async {
    _setDevice(tester, 'kn');
    final store = await _startApp(tester);
    final jeweller = store.profiles[demoJewellerId]!;
    store.profiles[demoJewellerId] = Profile(
      id: jeweller.id,
      role: jeweller.role,
      name: jeweller.name,
      language: 'hi',
    );

    await _tapAndSettle(tester, find.text(kn.tryAsJeweller));
    expect(find.text(hi.jewellerHomeTitle), findsOneWidget);
  });
}
