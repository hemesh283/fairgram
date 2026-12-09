import 'package:material_ui/material_ui.dart';

/// The gold accent used across the app.
const Color goldAccent = Color(0xFFB8860B);

/// Smallest height for anything a karigar has to tap (CLAUDE.md: 56 px+).
const double minTouchTarget = 56;

/// App-wide look: gold colours and large, readable text.
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: goldAccent);
  final base = ThemeData(colorScheme: scheme);
  final text = base.textTheme;

  return base.copyWith(
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
      titleLarge: text.titleLarge?.copyWith(fontSize: 24),
      bodyLarge: text.bodyLarge?.copyWith(fontSize: 20),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 18),
      labelLarge: text.labelLarge?.copyWith(fontSize: 20),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      centerTitle: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(minTouchTarget, 72),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        iconSize: 32,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(minTouchTarget, minTouchTarget),
      ),
    ),
  );
}
