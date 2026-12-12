// P2.3(a): the login hero. The FairGram mark, name and tagline over a gold
// backdrop; the demo buttons are big gold buttons visible without
// scrolling on a phone; a short entrance motion that is skipped when the
// device asks for reduced motion.

import 'package:fairgram/core/theme.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/features/login/login_screen.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/app_buttons.dart';
import 'package:fairgram/widgets/fairgram_mark.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/profile_language.dart';

Future<void> _pumpLogin(WidgetTester tester, {bool settle = true}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(FakeStore())),
      ],
      child: const FairGramApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

void _usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// How visible the app name is (the product of every fade above it).
double _titleOpacity(WidgetTester tester) {
  var opacity = 1.0;
  for (final fade in tester.widgetList<FadeTransition>(
    find.ancestor(
      of: find.text('FairGram'),
      matching: find.byType(FadeTransition),
    ),
  )) {
    opacity *= fade.opacity.value;
  }
  return opacity;
}

void main() {
  testWidgets('mark, name and tagline', (tester) async {
    await _pumpLogin(tester);

    expect(find.byType(FairGramMark), findsOneWidget);
    expect(find.text('FairGram'), findsOneWidget);
    expect(
      find.text('One gold ledger for jeweller and karigar'),
      findsOneWidget,
    );
  });

  testWidgets('the mark is decoration: screen readers skip it', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpLogin(tester);

    final markSemantics = tester.getSemantics(find.byType(FairGramMark));
    expect(markSemantics.label, isNot(contains('FairGram')));
    expect(find.bySemanticsLabel('FairGram'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('phone: both demo buttons are gold, 56 px+, on screen without '
      'scrolling', (tester) async {
    _usePhone(tester);
    await _pumpLogin(tester);

    for (final label in ['Try as Jeweller', 'Try as Karigar']) {
      final button = find.ancestor(
        of: find.text(label),
        matching: find.byType(GoldButton),
      );
      expect(button, findsOneWidget, reason: label);
      final rect = tester.getRect(button);
      expect(rect.height, greaterThanOrEqualTo(minTouchTarget), reason: label);
      expect(rect.bottom, lessThanOrEqualTo(640), reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the entrance fades in and finishes within 400 ms', (
    tester,
  ) async {
    await _pumpLogin(tester, settle: false);
    await tester.pump();
    expect(_titleOpacity(tester), lessThan(1));

    await tester.pump(const Duration(milliseconds: 400));
    expect(_titleOpacity(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('reduced motion: everything is in place at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await _pumpLogin(tester, settle: false);
    await tester.pump();
    expect(_titleOpacity(tester), 1);
  });

  testWidgets('Switch role appears only while someone is signed in', (
    tester,
  ) async {
    await _pumpLogin(tester);
    expect(find.byIcon(Icons.swap_horiz), findsNothing);
  });

  for (final dark in [false, true]) {
    for (final code in ['en', 'kn', 'hi', 'ta']) {
      testWidgets('renders on a phone, ${dark ? 'dark' : 'light'}, "$code"', (
        tester,
      ) async {
        _usePhone(tester);
        tester.platformDispatcher.localesTestValue = [Locale(code)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        if (dark) {
          tester.platformDispatcher.platformBrightnessTestValue =
              Brightness.dark;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
        }
        await _pumpLogin(tester);

        final strings = lookupAppLocalizations(Locale(code));
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.text(strings.tryAsKarigar), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the mark draws at small and large sizes', (tester) async {
    for (final size in [24.0, 104.0, 240.0]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildDarkTheme(),
          home: Center(child: FairGramMark(size: size)),
        ),
      );
      expect(tester.getSize(find.byType(FairGramMark)), Size(size, size));
      expect(tester.takeException(), isNull);
    }
  });
}
