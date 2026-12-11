import 'package:fairgram/core/theme.dart';
import 'package:fairgram/widgets/app_buttons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_widget.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('GoldButton', () {
    testWidgets('icon and label, at least 56 px, taps call onPressed', (
      tester,
    ) async {
      var taps = 0;
      await pumpInApp(
        tester,
        GoldButton(
          icon: Icons.check,
          label: 'Confirm',
          onPressed: () => taps++,
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      expect(
        tester.getSize(find.byType(GoldButton)).height,
        greaterThanOrEqualTo(minTouchTarget),
      );
      await tester.tap(find.byType(GoldButton));
      expect(taps, 1);
    });

    testWidgets('busy: a spinner, and taps do nothing', (tester) async {
      var taps = 0;
      await pumpInApp(
        tester,
        GoldButton(
          icon: Icons.check,
          label: 'Confirm',
          busy: true,
          onPressed: () => taps++,
        ),
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNothing);
      await tester.tap(find.byType(GoldButton), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('null onPressed disables it', (tester) async {
      await pumpInApp(
        tester,
        const GoldButton(icon: Icons.check, label: 'Confirm', onPressed: null),
      );
      final button = tester.widget<ButtonStyleButton>(
        find.descendant(
          of: find.byType(GoldButton),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      );
      expect(button.enabled, isFalse);
    });

    test('the label stays readable on both ends of the gold gradient', () {
      for (final scheme in [lightColors, darkColors]) {
        final (start, end) = GoldButton.gradientOf(scheme);
        expect(
          _contrast(scheme.onPrimary, start),
          greaterThanOrEqualTo(4.5),
          reason: '${scheme.brightness} start',
        );
        expect(
          _contrast(scheme.onPrimary, end),
          greaterThanOrEqualTo(4.5),
          reason: '${scheme.brightness} end',
        );
      }
    });
  });

  group('SecondaryButton', () {
    testWidgets('outlined, icon and label, at least 56 px', (tester) async {
      var taps = 0;
      await pumpInApp(
        tester,
        SecondaryButton(
          icon: Icons.assignment_return_outlined,
          label: 'Return gold',
          onPressed: () => taps++,
        ),
      );

      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.text('Return gold'), findsOneWidget);
      expect(
        tester.getSize(find.byType(SecondaryButton)).height,
        greaterThanOrEqualTo(minTouchTarget),
      );
      await tester.tap(find.byType(SecondaryButton));
      expect(taps, 1);
    });

    testWidgets('destructive turns it red', (tester) async {
      await pumpInApp(
        tester,
        SecondaryButton(
          icon: Icons.flag_outlined,
          label: "Something's wrong",
          destructive: true,
          onPressed: () {},
        ),
      );
      final style = tester
          .widget<OutlinedButton>(find.byType(OutlinedButton))
          .style!;
      expect(style.foregroundColor?.resolve({}), lightColors.error);
    });
  });

  testWidgets('dense buttons are smaller but still at least 56 px', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      Row(
        children: [
          Expanded(
            child: SecondaryButton(
              icon: Icons.assignment_return_outlined,
              label: 'Return',
              dense: true,
              onPressed: () {},
            ),
          ),
          Expanded(
            child: GoldButton(
              icon: Icons.balance_outlined,
              label: 'Reconcile',
              dense: true,
              onPressed: () {},
            ),
          ),
        ],
      ),
      width: 344,
    );

    for (final type in [SecondaryButton, GoldButton]) {
      expect(
        tester.getSize(find.byType(type)).height,
        greaterThanOrEqualTo(minTouchTarget),
      );
    }
    expect(tester.takeException(), isNull);
  });
}
