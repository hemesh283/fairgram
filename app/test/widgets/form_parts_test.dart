import 'dart:ui' show Tristate;

import 'package:fairgram/core/theme.dart';
import 'package:fairgram/widgets/form_parts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_widget.dart';

/// A ChoiceTiles inside a scrolling column, like the forms.
Widget _tiles({
  required int selected,
  required ValueChanged<int> onChanged,
  bool enabled = true,
  bool expand = false,
  String secondLabel = '18K (750)',
}) => SingleChildScrollView(
  child: ChoiceTiles<int>(
    options: [
      (value: 916, label: '22K (916)', icon: null),
      (value: 750, label: secondLabel, icon: Icons.grain),
    ],
    selected: selected,
    onChanged: onChanged,
    enabled: enabled,
    expand: expand,
  ),
);

Finder _tileOf(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(InkWell));

void main() {
  group('ChoiceTiles', () {
    testWidgets('tiles are at least 56 px and a tap picks that value', (
      tester,
    ) async {
      int? picked;
      await pumpInApp(
        tester,
        _tiles(selected: 916, onChanged: (v) => picked = v),
      );

      for (final label in ['22K (916)', '18K (750)']) {
        expect(
          tester.getSize(_tileOf(label)).height,
          greaterThanOrEqualTo(minTouchTarget),
        );
      }
      await tester.tap(find.text('18K (750)'));
      expect(picked, 750);
    });

    testWidgets('the chosen tile shows a check; others show their icon', (
      tester,
    ) async {
      await pumpInApp(tester, _tiles(selected: 916, onChanged: (_) {}));

      expect(
        find.descendant(
          of: _tileOf('22K (916)'),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _tileOf('18K (750)'),
          matching: find.byIcon(Icons.grain),
        ),
        findsOneWidget,
      );
    });

    testWidgets('screen readers hear which tile is selected', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(tester, _tiles(selected: 750, onChanged: (_) {}));

      final chosen = tester.getSemantics(find.text('18K (750)'));
      final other = tester.getSemantics(find.text('22K (916)'));
      expect(chosen.flagsCollection.isSelected, Tristate.isTrue);
      expect(other.flagsCollection.isSelected, isNot(Tristate.isTrue));
      handle.dispose();
    });

    testWidgets('disabled: taps do nothing', (tester) async {
      int? picked;
      await pumpInApp(
        tester,
        _tiles(selected: 916, enabled: false, onChanged: (v) => picked = v),
      );
      await tester.tap(find.text('18K (750)'));
      expect(picked, isNull);
    });

    testWidgets('expand: equal width and equal height in a scrolling form, '
        'even when one label wraps', (tester) async {
      await pumpInApp(
        tester,
        _tiles(
          selected: 916,
          onChanged: (_) {},
          expand: true,
          secondLabel: 'ಚೂರು ಚಿನ್ನ ಮತ್ತು ಉಳಿದ ಸಣ್ಣ ತುಂಡುಗಳು',
        ),
        width: 344,
      );

      final a = tester.getSize(_tileOf('22K (916)'));
      final b = tester.getSize(_tileOf('ಚೂರು ಚಿನ್ನ ಮತ್ತು ಉಳಿದ ಸಣ್ಣ ತುಂಡುಗಳು'));
      expect(a.width, closeTo(b.width, 0.5));
      expect(a.height, b.height);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('FormSection: a heading, then its fields', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const FormSection(
        title: 'Weight',
        icon: Icons.scale_outlined,
        children: [Text('field one'), Text('field two')],
      ),
    );

    expect(find.byIcon(Icons.scale_outlined), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Weight')).flagsCollection.isHeader,
      isTrue,
    );
    expect(
      tester.getTopLeft(find.text('field one')).dy,
      greaterThan(tester.getTopLeft(find.text('Weight')).dy),
    );
    expect(find.text('field two'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('WeightPreviewCard: fine gold is the large gold line', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const WeightPreviewCard(
        grossFormatted: '50.000 g',
        stoneFormatted: '1.500 g',
        fineFormatted: '44.426 g',
      ),
      dark: true,
    );

    expect(find.text('Weight: 50.000 g'), findsOneWidget);
    expect(find.text('Fine gold: 44.426 g'), findsOneWidget);
    final fine = tester.widget<Text>(find.text('Fine gold: 44.426 g'));
    expect(fine.style?.fontSize, greaterThanOrEqualTo(24));
    expect(fine.style?.color, darkColors.primary);
  });

  testWidgets('WeightPreviewCard: no fine line until it can be worked out', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const WeightPreviewCard(
        grossFormatted: '50.000 g',
        stoneFormatted: null,
        fineFormatted: null,
      ),
    );
    expect(find.textContaining('Fine gold'), findsNothing);
  });
}
