import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/providers.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

Future<void> startApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(FakeStore())),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login screen shows both demo buttons', (tester) async {
    await startApp(tester);
    expect(find.text('FairGram'), findsOneWidget);
    expect(find.text('Try as Jeweller'), findsOneWidget);
    expect(find.text('Try as Karigar'), findsOneWidget);
  });

  testWidgets('login buttons are big enough to tap', (tester) async {
    await startApp(tester);
    for (final label in ['Try as Jeweller', 'Try as Karigar']) {
      final size = tester.getSize(find.ancestor(
          of: find.text(label), matching: find.byType(FilledButton)));
      expect(size.height, greaterThanOrEqualTo(56), reason: label);
    }
  });

  testWidgets('Try as Jeweller opens the jeweller home, log out returns',
      (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Try as Jeweller'));
    await tester.pumpAndSettle();
    expect(find.text('Jeweller'), findsOneWidget);
    // The fake demo data has job A-214 (Bridal necklace).
    expect(find.text('A-214'), findsOneWidget);
    expect(find.text('Bridal necklace'), findsOneWidget);
    expect(find.text('Jobs will appear here soon.'), findsNothing);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Try as Jeweller'), findsOneWidget);
  });

  for (final code in ['kn', 'hi', 'ta']) {
    testWidgets('app starts with the phone set to "$code"', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(code)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await startApp(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(FilledButton), findsNWidgets(2));
    });
  }

  testWidgets('Try as Karigar opens the karigar home', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Try as Karigar'));
    await tester.pumpAndSettle();
    expect(find.text('Karigar'), findsOneWidget);
    // A-214's issue entry is confirmed by the jeweller only, so it waits
    // for the karigar with a Confirm button.
    expect(find.text('A-214 · Entry #1'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
    expect(find.text('Jobs will appear here soon.'), findsNothing);
  });
}
