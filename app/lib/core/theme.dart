/// FairGram's look: a dark theme (charcoal surfaces, warm gold accent, thin
/// subtle borders) and a light theme (white and cream, the same gold).
///
/// - Colours for whole-app roles live in each theme's [ColorScheme].
/// - Colours for an entry's status (agreed / pending / flagged) live in
///   [StatusColors], a theme extension: read them with
///   `StatusColors.of(context)`. A status is always shown with a word too,
///   never by colour alone.
/// - Text uses the bundled fonts: Inter for Latin letters and digits, with
///   Noto Sans Kannada, Noto Sans Devanagari and Noto Sans Tamil filling in
///   for kn, hi and ta.
///   Digits are tabular (every digit the same width), so weights line up.
///
/// Every text/background pair used here meets WCAG AA (4.5:1 for text,
/// 3:1 for outlines); `test/core/theme_test.dart` checks them.
library;

import 'package:material_ui/material_ui.dart';

/// The brand gold (the light theme's buttons use a deeper shade of it, so
/// white text on it stays readable).
const Color goldAccent = Color(0xFFD4A64A);

/// Smallest height for anything a karigar has to tap (CLAUDE.md: 56 px+).
const double minTouchTarget = 56;

/// The bundled font families (see `fonts:` in pubspec.yaml).
const String latinFont = 'Inter';
const List<String> fallbackFonts = [
  'NotoSansKannada',
  'NotoSansDevanagari',
  'NotoSansTamil',
];

/// Digits of equal width, so weights in a column line up.
const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

/// One status's colours: [foreground] for text/icons on a normal surface,
/// [container] as a chip or banner background, [onContainer] for text on it.
@immutable
class StatusColorSet {
  const StatusColorSet({
    required this.foreground,
    required this.container,
    required this.onContainer,
  });

  final Color foreground;
  final Color container;
  final Color onContainer;

  StatusColorSet lerp(StatusColorSet other, double t) => StatusColorSet(
    foreground: Color.lerp(foreground, other.foreground, t)!,
    container: Color.lerp(container, other.container, t)!,
    onContainer: Color.lerp(onContainer, other.onContainer, t)!,
  );
}

/// Status colours: agreed = green, pending = amber, flagged = red.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.agreed,
    required this.pending,
    required this.flagged,
  });

  final StatusColorSet agreed;
  final StatusColorSet pending;
  final StatusColorSet flagged;

  static const dark = StatusColors(
    agreed: StatusColorSet(
      foreground: Color(0xFF5AD19A),
      container: Color(0xFF12301F),
      onContainer: Color(0xFFB3F2CF),
    ),
    pending: StatusColorSet(
      foreground: Color(0xFFF2B94B),
      container: Color(0xFF3A2C0B),
      onContainer: Color(0xFFFCE3A6),
    ),
    flagged: StatusColorSet(
      foreground: Color(0xFFFF7A7E),
      container: Color(0xFF3D1618),
      onContainer: Color(0xFFFFC9CB),
    ),
  );

  static const light = StatusColors(
    agreed: StatusColorSet(
      foreground: Color(0xFF1B7347),
      container: Color(0xFFDDF3E6),
      onContainer: Color(0xFF0D4A2C),
    ),
    pending: StatusColorSet(
      foreground: Color(0xFF8A5800),
      container: Color(0xFFFBEBC4),
      onContainer: Color(0xFF573800),
    ),
    flagged: StatusColorSet(
      foreground: Color(0xFFB3261E),
      container: Color(0xFFFBE0DE),
      onContainer: Color(0xFF7A1610),
    ),
  );

  /// The status colours of the current theme.
  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  StatusColors copyWith({
    StatusColorSet? agreed,
    StatusColorSet? pending,
    StatusColorSet? flagged,
  }) => StatusColors(
    agreed: agreed ?? this.agreed,
    pending: pending ?? this.pending,
    flagged: flagged ?? this.flagged,
  );

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      agreed: agreed.lerp(other.agreed, t),
      pending: pending.lerp(other.pending, t),
      flagged: flagged.lerp(other.flagged, t),
    );
  }
}

/// Dark: near-black charcoal surfaces getting lighter as they rise, warm
/// white text, gold accent.
const ColorScheme darkColors = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFFE2B85A),
  onPrimary: Color(0xFF1C1405),
  primaryContainer: Color(0xFF3B2F14),
  onPrimaryContainer: Color(0xFFF6E2AE),
  secondary: Color(0xFFCBBF9F),
  onSecondary: Color(0xFF1F1B12),
  secondaryContainer: Color(0xFF34302A),
  onSecondaryContainer: Color(0xFFEDE3C8),
  tertiary: Color(0xFF9CC7E0),
  onTertiary: Color(0xFF0F2430),
  tertiaryContainer: Color(0xFF1C3442),
  onTertiaryContainer: Color(0xFFCDE6F5),
  error: Color(0xFFFF7A7E),
  onError: Color(0xFF3A0A0C),
  errorContainer: Color(0xFF3D1618),
  onErrorContainer: Color(0xFFFFC9CB),
  surface: Color(0xFF111113),
  onSurface: Color(0xFFEFEBE3),
  onSurfaceVariant: Color(0xFFB0AA9F),
  surfaceContainerLowest: Color(0xFF0B0B0C),
  surfaceContainerLow: Color(0xFF161618),
  surfaceContainer: Color(0xFF1B1B1E),
  surfaceContainerHigh: Color(0xFF222226),
  surfaceContainerHighest: Color(0xFF2A2A2F),
  outline: Color(0xFF7C776E),
  outlineVariant: Color(0xFF2F2F34),
  inverseSurface: Color(0xFFEFEBE3),
  onInverseSurface: Color(0xFF1B1B1E),
  inversePrimary: Color(0xFF7D5B0F),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  surfaceTint: Color(0x00000000),
);

/// Light: white cards on a cream page, dark warm text, a deeper gold so
/// white text on gold buttons stays readable.
const ColorScheme lightColors = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF7D5B0F),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFF7E6BC),
  onPrimaryContainer: Color(0xFF3D2C05),
  secondary: Color(0xFF6B6250),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFEFE8D8),
  onSecondaryContainer: Color(0xFF2E281C),
  tertiary: Color(0xFF2F6380),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFDCEDF7),
  onTertiaryContainer: Color(0xFF0F3145),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFBE0DE),
  onErrorContainer: Color(0xFF7A1610),
  surface: Color(0xFFFBF8F2),
  onSurface: Color(0xFF1D1A15),
  onSurfaceVariant: Color(0xFF5C5547),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFFFFFFF),
  surfaceContainer: Color(0xFFF6F1E7),
  surfaceContainerHigh: Color(0xFFF1EADD),
  surfaceContainerHighest: Color(0xFFEBE3D3),
  outline: Color(0xFF857C6C),
  outlineVariant: Color(0xFFE4DBCA),
  inverseSurface: Color(0xFF2A2720),
  onInverseSurface: Color(0xFFF6F1E7),
  inversePrimary: Color(0xFFE2B85A),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  surfaceTint: Color(0x00000000),
);

/// The light theme (default when the device is in light mode).
ThemeData buildAppTheme() => _build(lightColors, StatusColors.light);

/// The dark theme (default when the device is in dark mode).
ThemeData buildDarkTheme() => _build(darkColors, StatusColors.dark);

ThemeData _build(ColorScheme scheme, StatusColors status) {
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: latinFont,
    fontFamilyFallback: fallbackFonts,
  );
  final text = base.textTheme;

  // Large, readable sizes (karigar screens), tabular digits everywhere.
  TextStyle? t(TextStyle? s, {double? size, FontWeight? weight}) => s?.copyWith(
    fontSize: size,
    fontWeight: weight,
    fontFeatures: tabularFigures,
    fontFamilyFallback: fallbackFonts,
  );

  final cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: BorderSide(color: scheme.outlineVariant),
  );

  return base.copyWith(
    extensions: [status],
    textTheme: text.copyWith(
      displayLarge: t(text.displayLarge, weight: FontWeight.w700),
      displayMedium: t(text.displayMedium, weight: FontWeight.w700),
      displaySmall: t(text.displaySmall, weight: FontWeight.w700),
      headlineLarge: t(text.headlineLarge, weight: FontWeight.w700),
      headlineMedium: t(text.headlineMedium, weight: FontWeight.w700),
      headlineSmall: t(text.headlineSmall, weight: FontWeight.w600),
      titleLarge: t(text.titleLarge, size: 24, weight: FontWeight.w600),
      titleMedium: t(text.titleMedium, weight: FontWeight.w600),
      titleSmall: t(text.titleSmall, weight: FontWeight.w600),
      bodyLarge: t(text.bodyLarge, size: 20),
      bodyMedium: t(text.bodyMedium, size: 18),
      bodySmall: t(text.bodySmall),
      labelLarge: t(text.labelLarge, size: 20, weight: FontWeight.w600),
      labelMedium: t(text.labelMedium, weight: FontWeight.w600),
      labelSmall: t(text.labelSmall),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      titleTextStyle: t(
        text.titleLarge,
        size: 22,
        weight: FontWeight.w600,
      )?.copyWith(color: scheme.onSurface),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: cardShape,
      margin: EdgeInsets.zero,
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(minTouchTarget, 72),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        iconSize: 32,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(minTouchTarget, minTouchTarget),
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(minTouchTarget, minTouchTarget),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      side: BorderSide(color: scheme.outlineVariant),
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    // P2.4: every platform uses the same short fade-and-rise between
    // screens (go_router's pages take their transition from here).
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const FairGramPageTransitionsBuilder(),
      },
    ),
  );
}

/// Moving between screens: the new screen fades in while rising 4% of its
/// height, in 300 ms. With reduced motion the screen simply appears.
class FairGramPageTransitionsBuilder extends PageTransitionsBuilder {
  const FairGramPageTransitionsBuilder();

  /// How far the new screen rises, as a fraction of its height.
  static const rise = 0.04;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 250);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, rise),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
