import 'package:fairgram/core/theme.dart';
import 'package:fairgram/widgets/app_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_widget.dart';

void main() {
  testWidgets('shows its child with a thin border from the theme', (
    tester,
  ) async {
    await pumpInApp(tester, const AppCard(child: Text('A-214')));

    expect(find.text('A-214'), findsOneWidget);
    final shape = tester.widget<Card>(find.byType(Card)).shape;
    expect(shape, isNull, reason: 'uses the theme card: thin outlineVariant');
    final themed = buildAppTheme().cardTheme.shape as RoundedRectangleBorder;
    expect(themed.side.color, lightColors.outlineVariant);
  });

  testWidgets('without onTap it is not tappable', (tester) async {
    await pumpInApp(tester, const AppCard(child: Text('A-214')));
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('with onTap the whole card is one tap target', (tester) async {
    var taps = 0;
    await pumpInApp(
      tester,
      AppCard(
        onTap: () => taps++,
        child: const SizedBox(height: 80, child: Text('A-214')),
      ),
    );

    await tester.tapAt(
      tester.getBottomRight(find.byType(Card)) - const Offset(24, 24),
    );
    expect(taps, 1);
  });

  testWidgets('highlighted draws a gold border', (tester) async {
    await pumpInApp(
      tester,
      const AppCard(highlighted: true, child: Text('Result')),
      dark: true,
    );
    final shape =
        tester.widget<Card>(find.byType(Card)).shape as RoundedRectangleBorder;
    expect(shape.side.color, darkColors.primary);
  });
}
