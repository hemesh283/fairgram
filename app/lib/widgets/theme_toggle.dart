/// The light/dark switch: a sun or moon button in the app bars.
///
/// The app starts by following the device (light or dark). Tapping the
/// button picks the other look for the rest of the session.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../l10n/app_localizations.dart';

/// Which theme the app shows. [ThemeMode.system] = follow the device.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Switches to the opposite of what is on screen now ([current]).
  void toggleFrom(Brightness current) {
    state = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// The label for the theme switch: what tapping it will turn on.
String themeToggleLabel(AppLocalizations strings, Brightness current) =>
    current == Brightness.dark ? strings.themeUseLight : strings.themeUseDark;

/// The icon for the theme switch: a sun in dark mode (tap for light), a
/// moon in light mode (tap for dark).
IconData themeToggleIcon(Brightness current) => current == Brightness.dark
    ? Icons.light_mode_outlined
    : Icons.dark_mode_outlined;

/// Sun/moon button, 56 px, with its label as a tooltip and for screen
/// readers.
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;

    return IconButton(
      tooltip: themeToggleLabel(strings, brightness),
      constraints: const BoxConstraints(
        minWidth: minTouchTarget,
        minHeight: minTouchTarget,
      ),
      onPressed: () =>
          ref.read(themeModeProvider.notifier).toggleFrom(brightness),
      icon: Icon(themeToggleIcon(brightness)),
    );
  }
}
