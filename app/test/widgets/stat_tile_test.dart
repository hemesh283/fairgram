import 'package:fairgram/core/theme.dart';
import 'package:fairgram/core/weight_engine.dart' as engine;
import 'package:fairgram/widgets/stat_tile.dart';
import 'package:fairgram/widgets/status_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_widget.dart';

void main() {
  testWidgets('shows the value it is given, large, with its label', (
    tester,
  ) async {
    // A-214: 45.800 g of fine gold issued, formatted by the engine.
    final value = engine.formatMg(45800);
    await pumpInApp(
      tester,
      StatTile(
        value: value,
        label: 'Gold out with karigars',
        icon: Icons.scale_outlined,
        caption: 'fine gold',
      ),
    );

    expect(find.text('45.800 g'), findsOneWidget);
    expect(find.text('Gold out with karigars'), findsOneWidget);
    expect(find.text('fine gold'), findsOneWidget);
    expect(find.byIcon(Icons.scale_outlined), findsOneWidget);

    final big = tester.widget<Text>(find.text('45.800 g'));
    expect(big.style?.fontSize, greaterThanOrEqualTo(32));
    expect(
      big.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
  });

  testWidgets('screen readers hear label, value and caption together', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const StatTile(value: '3', label: 'Open jobs', caption: 'this month'),
    );

    expect(find.bySemanticsLabel('Open jobs, 3, this month'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a flagged tone colours the number red', (tester) async {
    await pumpInApp(
      tester,
      const StatTile(
        value: '1',
        label: 'Entries flagged',
        tone: StatusKind.flagged,
      ),
      dark: true,
    );
    expect(
      tester.widget<Text>(find.text('1')).style?.color,
      StatusColors.dark.flagged.foreground,
    );
  });

  testWidgets('a long value shrinks to fit a narrow tile', (tester) async {
    await pumpInApp(
      tester,
      const StatTile(value: '12345.678 g', label: 'Gold'),
      width: 140,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('onTap makes the tile tappable', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      StatTile(value: '3', label: 'Open jobs', onTap: () => taps++),
    );
    await tester.tap(find.byType(StatTile));
    expect(taps, 1);
  });
}
