// "Reset demo" on the login screen: the confirmation dialog, a reset on the
// fake data, a failure message and the busy state. With env.json the same
// button calls the reset-demo Edge Function through SupabaseDemoRepository.

import 'dart:async';

import 'package:fairgram/data/providers.dart';
import 'package:fairgram/data/repositories.dart';
import 'package:fairgram/data/supabase_repositories.dart';
import 'package:fairgram/features/login/login_screen.dart';
import 'package:fairgram/features/login/reset_demo_button.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<ProviderContainer> startApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(overrides: overrides, child: const FairGramApp()),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(LoginScreen)));
}

/// A DemoRepository that counts calls and answers however the test says.
class RecordingDemo implements DemoRepository {
  RecordingDemo([this.answer]);
  final Future<void> Function()? answer;
  int calls = 0;

  @override
  Future<void> resetDemo() {
    calls++;
    return answer?.call() ?? Future.value();
  }
}

final resetButton = find.byType(ResetDemoButton);

Future<void> openDialog(WidgetTester tester) async {
  await tester.ensureVisible(resetButton);
  await tester.tap(resetButton);
  await tester.pumpAndSettle();
  expect(find.byType(AlertDialog), findsOneWidget);
}

FilledButton filledButtonWith(WidgetTester tester, String text) =>
    tester.widget<FilledButton>(
      find.ancestor(of: find.text(text), matching: find.byType(FilledButton)),
    );

void main() {
  testWidgets('shown when nobody is signed in, at least 56 px tall', (
    tester,
  ) async {
    await startApp(tester);
    expect(resetButton, findsOneWidget);
    expect(tester.getSize(resetButton).height, greaterThanOrEqualTo(56));
  });

  testWidgets('labelled "Reset demo"; the dialog says what a reset does', (
    tester,
  ) async {
    await startApp(tester);
    expect(
      find.descendant(of: resetButton, matching: find.text('Reset demo')),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsNothing);

    await openDialog(tester);
    expect(find.text('Reset the demo?'), findsOneWidget);
    expect(find.textContaining('Nothing is deleted'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
  });

  testWidgets('Cancel closes the dialog and resets nothing', (tester) async {
    final demo = RecordingDemo();
    await startApp(
      tester,
      overrides: [demoRepositoryProvider.overrideWithValue(demo)],
    );
    await openDialog(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(demo.calls, 0);
  });

  testWidgets('Confirm resets the fake demo: old A-214 archived, fresh one '
      'live, and a tick is shown', (tester) async {
    final container = await startApp(tester);
    final store = container.read(fakeStoreProvider);
    final oldA214 = store.jobs.single;

    await openDialog(tester);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(oldA214.archived, isTrue);
    final live = store.jobs.where((j) => !j.archived).toList();
    expect(live.map((j) => j.code), ['A-214']);
    expect(live.single.id, isNot(oldA214.id));
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byIcon(Icons.check_circle),
      ),
      findsOneWidget,
    );
    expect(find.text('Demo reset. A fresh A-214 is ready.'), findsOneWidget);
  });

  testWidgets('a failed reset shows the reason and the buttons work again', (
    tester,
  ) async {
    final demo = RecordingDemo(
      () => Future.error(const DemoResetException(403)),
    );
    await startApp(
      tester,
      overrides: [demoRepositoryProvider.overrideWithValue(demo)],
    );
    await openDialog(tester);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(demo.calls, 1);
    expect(
      find.text(
        'Could not reset the demo: Only the demo accounts can reset the demo.',
      ),
      findsOneWidget,
    );
    expect(filledButtonWith(tester, 'Try as Jeweller').onPressed, isNotNull);
    expect(
      tester
          .widget<TextButton>(
            find.descendant(
              of: resetButton,
              matching: find.byWidgetPredicate((w) => w is TextButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('while resetting: spinner, and no sign-in or second reset', (
    tester,
  ) async {
    final done = Completer<void>();
    final demo = RecordingDemo(() => done.future);
    await startApp(
      tester,
      overrides: [demoRepositoryProvider.overrideWithValue(demo)],
    );
    await openDialog(tester);
    await tester.tap(find.text('Reset'));
    await tester.pump(); // the dialog closes, the reset is still running
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(filledButtonWith(tester, 'Try as Jeweller').onPressed, isNull);
    expect(filledButtonWith(tester, 'Try as Karigar').onPressed, isNull);
    await tester.tap(resetButton, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AlertDialog), findsNothing);

    done.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(filledButtonWith(tester, 'Try as Jeweller').onPressed, isNotNull);
    expect(demo.calls, 1);
  });
}
