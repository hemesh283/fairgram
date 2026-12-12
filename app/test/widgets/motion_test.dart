import 'package:fairgram/core/theme.dart';
import 'package:fairgram/widgets/motion.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_widget.dart';

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

double _opacityOf(WidgetTester tester, Finder fadeSlideIn) => tester
    .widget<FadeTransition>(
      find.descendant(of: fadeSlideIn, matching: find.byType(FadeTransition)),
    )
    .opacity
    .value;

void main() {
  group('FadeSlideIn', () {
    test('a whole staggered list is in place within 400 ms', () {
      expect(
        FadeSlideIn.longest,
        lessThanOrEqualTo(const Duration(milliseconds: 400)),
      );
    });

    testWidgets('starts hidden and is fully in after its time', (tester) async {
      await pumpInApp(
        tester,
        const FadeSlideIn(child: Text('card')),
        settle: false,
      );
      final item = find.byType(FadeSlideIn);
      expect(_opacityOf(tester, item), 0);

      await tester.pump(FadeSlideIn.itemDuration);
      expect(_opacityOf(tester, item), 1);
    });

    testWidgets('a later item waits for its turn', (tester) async {
      await pumpInApp(
        tester,
        const Column(
          children: [
            FadeSlideIn(key: ValueKey('first'), child: Text('first')),
            FadeSlideIn(
              key: ValueKey('fourth'),
              index: 3,
              child: Text('fourth'),
            ),
          ],
        ),
        settle: false,
      );
      // 60 ms in: the first has started, the fourth (starts at 90 ms) not.
      await tester.pump(const Duration(milliseconds: 60));
      expect(
        _opacityOf(tester, find.byKey(const ValueKey('first'))),
        greaterThan(0),
      );
      expect(_opacityOf(tester, find.byKey(const ValueKey('fourth'))), 0);

      await tester.pump(FadeSlideIn.longest);
      expect(_opacityOf(tester, find.byKey(const ValueKey('fourth'))), 1);
    });

    testWidgets('reduced motion: fully in on the first frame', (tester) async {
      _reduceMotion(tester);
      await pumpInApp(
        tester,
        const FadeSlideIn(index: 5, child: Text('card')),
        settle: false,
      );
      expect(_opacityOf(tester, find.byType(FadeSlideIn)), 1);
    });
  });

  group('TiltOnHover', () {
    Widget card() => const TiltOnHover(
      child: SizedBox(width: 200, height: 100, child: Text('card')),
    );

    testWidgets('leans towards the mouse and back when it leaves', (
      tester,
    ) async {
      await pumpInApp(tester, card());
      final state = tester.state<TiltOnHoverState>(find.byType(TiltOnHover));
      final box = tester.getRect(find.byType(TiltOnHover));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(box.centerRight - const Offset(2, 0));
      await tester.pumpAndSettle();
      expect(state.tilt.dx, greaterThan(0.9));

      final transform = tester.widget<Transform>(
        find
            .descendant(
              of: find.byType(TiltOnHover),
              matching: find.byType(Transform),
            )
            .last,
      );
      expect(transform.transform, isNot(Matrix4.identity()));

      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(state.tilt, Offset.zero);
    });

    testWidgets('pressing shrinks it slightly; letting go restores it', (
      tester,
    ) async {
      await pumpInApp(tester, card());
      AnimatedScale scale() => tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byType(TiltOnHover),
          matching: find.byType(AnimatedScale),
        ),
      );

      final finger = await tester.startGesture(
        tester.getCenter(find.byType(TiltOnHover)),
      );
      await tester.pump();
      expect(scale().scale, TiltOnHover.pressedScale);
      await finger.up();
      await tester.pump();
      expect(scale().scale, 1);
    });

    testWidgets('reduced motion: no tilt and no press effect at all', (
      tester,
    ) async {
      _reduceMotion(tester);
      await pumpInApp(tester, card());
      expect(
        find.descendant(
          of: find.byType(TiltOnHover),
          matching: find.byType(AnimatedScale),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(TiltOnHover),
          matching: find.byType(MouseRegion),
        ),
        findsNothing,
      );
    });
  });

  group('showSuccessTick', () {
    Widget launcher() => Builder(
      builder: (context) => TextButton(
        onPressed: () => showSuccessTick(context),
        child: const Text('go'),
      ),
    );

    testWidgets('pops in within 400 ms, then removes itself', (tester) async {
      await pumpInApp(tester, launcher());
      await tester.tap(find.text('go'));
      await tester.pump();
      expect(find.byType(SuccessTick), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 330));
      final scale = tester.widget<ScaleTransition>(
        find.descendant(
          of: find.byType(SuccessTick),
          matching: find.byType(ScaleTransition),
        ),
      );
      expect(scale.scale.value, closeTo(1, 0.001));

      await tester.pump(SuccessTick.total);
      await tester.pump();
      expect(find.byType(SuccessTick), findsNothing);
    });

    testWidgets('never blocks taps underneath', (tester) async {
      await pumpInApp(tester, launcher());
      await tester.tap(find.text('go'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.descendant(
          of: find.byType(SuccessTick),
          matching: find.byType(IgnorePointer),
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('reduced motion: nothing is shown', (tester) async {
      _reduceMotion(tester);
      await pumpInApp(tester, launcher());
      await tester.tap(find.text('go'));
      await tester.pump();
      expect(find.byType(SuccessTick), findsNothing);
    });
  });

  group('Page transitions', () {
    test('every platform uses the FairGram transition, under 400 ms', () {
      for (final theme in [buildAppTheme(), buildDarkTheme()]) {
        for (final platform in TargetPlatform.values) {
          final builder = theme.pageTransitionsTheme.builders[platform];
          expect(builder, isA<FairGramPageTransitionsBuilder>());
          expect(
            builder!.transitionDuration,
            lessThan(const Duration(milliseconds: 400)),
          );
        }
      }
    });

    Future<void> pushSecondPage(WidgetTester tester) async {
      await pumpInApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const Text('second')),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('the new screen fades in, and is in place after 300 ms', (
      tester,
    ) async {
      await pushSecondPage(tester);
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('second'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, inExclusiveRange(0, 1));

      await tester.pump(const Duration(milliseconds: 250));
      expect(fade.opacity.value, 1);
    });

    testWidgets('reduced motion: the new screen just appears', (tester) async {
      _reduceMotion(tester);
      await pushSecondPage(tester);
      for (final fade in tester.widgetList<FadeTransition>(
        find.ancestor(
          of: find.text('second'),
          matching: find.byType(FadeTransition),
        ),
      )) {
        expect(fade.opacity.value, 1);
      }
    });
  });
}
