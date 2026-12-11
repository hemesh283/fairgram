// P2.1: the dark and light themes. Checks WCAG AA contrast for every text
// colour on the surfaces it is used on, the bundled fonts with tabular
// digits, and the status colours.

import 'package:fairgram/core/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// WCAG contrast ratio between two opaque colours (1 to 21).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final (name, theme) in [
    ('light', buildAppTheme()),
    ('dark', buildDarkTheme()),
  ]) {
    group('$name theme', () {
      final c = theme.colorScheme;
      final status = theme.extension<StatusColors>()!;
      // Every background text can sit on: the page, cards, raised panels.
      final surfaces = {
        'surface': c.surface,
        'surfaceContainerLow': c.surfaceContainerLow,
        'surfaceContainer': c.surfaceContainer,
        'surfaceContainerHigh': c.surfaceContainerHigh,
        'surfaceContainerHighest': c.surfaceContainerHighest,
      };

      test('body text and gold text reach 4.5:1 on every surface', () {
        for (final MapEntry(key: bgName, value: bg) in surfaces.entries) {
          for (final (fgName, fg) in [
            ('onSurface', c.onSurface),
            ('onSurfaceVariant', c.onSurfaceVariant),
            ('primary', c.primary),
            ('error', c.error),
            ('agreed', status.agreed.foreground),
            ('pending', status.pending.foreground),
            ('flagged', status.flagged.foreground),
          ]) {
            expect(
              contrast(fg, bg),
              greaterThanOrEqualTo(4.5),
              reason: '$fgName on $bgName',
            );
          }
        }
      });

      test('text on coloured fills reaches 4.5:1', () {
        for (final (pairName, fg, bg) in [
          ('onPrimary/primary', c.onPrimary, c.primary),
          (
            'onPrimaryContainer/primaryContainer',
            c.onPrimaryContainer,
            c.primaryContainer,
          ),
          (
            'onSecondaryContainer/secondaryContainer',
            c.onSecondaryContainer,
            c.secondaryContainer,
          ),
          (
            'onTertiaryContainer/tertiaryContainer',
            c.onTertiaryContainer,
            c.tertiaryContainer,
          ),
          ('onError/error', c.onError, c.error),
          (
            'onErrorContainer/errorContainer',
            c.onErrorContainer,
            c.errorContainer,
          ),
          ('agreed chip', status.agreed.onContainer, status.agreed.container),
          (
            'pending chip',
            status.pending.onContainer,
            status.pending.container,
          ),
          (
            'flagged chip',
            status.flagged.onContainer,
            status.flagged.container,
          ),
        ]) {
          expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: pairName);
        }
      });

      test('outlines of buttons and fields reach 3:1', () {
        for (final MapEntry(key: bgName, value: bg) in surfaces.entries) {
          expect(
            contrast(c.outline, bg),
            greaterThanOrEqualTo(3),
            reason: 'outline on $bgName',
          );
        }
      });

      test('the three statuses look different from each other', () {
        final fills = {
          status.agreed.container,
          status.pending.container,
          status.flagged.container,
        };
        expect(fills, hasLength(3));
      });

      test('text uses Inter, Noto for kn/hi, and tabular digits', () {
        for (final style in [
          theme.textTheme.displaySmall,
          theme.textTheme.headlineLarge,
          theme.textTheme.titleLarge,
          theme.textTheme.bodyLarge,
          theme.textTheme.bodyMedium,
          theme.textTheme.labelLarge,
        ]) {
          expect(style?.fontFamily, latinFont);
          expect(
            style?.fontFamilyFallback,
            containsAll([
              'NotoSansKannada',
              'NotoSansDevanagari',
              'NotoSansTamil',
            ]),
          );
          expect(
            style?.fontFeatures,
            contains(const FontFeature.tabularFigures()),
          );
        }
      });

      test('keeps the large karigar sizes', () {
        expect(theme.textTheme.bodyLarge?.fontSize, 20);
        expect(theme.textTheme.bodyMedium?.fontSize, 18);
        expect(theme.textTheme.titleLarge?.fontSize, 24);
      });
    });
  }

  test('dark is dark and light is light', () {
    expect(buildDarkTheme().brightness, Brightness.dark);
    expect(buildAppTheme().brightness, Brightness.light);
    expect(buildDarkTheme().extension<StatusColors>(), same(StatusColors.dark));
  });

  testWidgets('StatusColors.of follows the theme on screen', (tester) async {
    late StatusColors seen;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDarkTheme(),
        home: Builder(
          builder: (context) {
            seen = StatusColors.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, same(StatusColors.dark));
  });
}
