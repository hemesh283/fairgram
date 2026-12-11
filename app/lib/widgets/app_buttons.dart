import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// The one main action on a screen or card: a gold button with an icon
/// and a label, at least 56 px tall. While [busy] it shows a spinner and
/// can't be tapped twice. Null [onPressed] disables it.
///
/// Built on Flutter's FilledButton, so focus, keyboard and screen readers
/// work as usual; only the background is a soft gold gradient.
class GoldButton extends StatelessWidget {
  const GoldButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.dense = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  /// Smaller text and padding, for two buttons side by side on a phone.
  /// Still at least 56 px tall.
  final bool dense;

  /// The two ends of the gold gradient for [scheme]. Both keep
  /// `onPrimary` text readable (checked in the widget test).
  static (Color, Color) gradientOf(ColorScheme scheme) {
    final lift = scheme.brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
    return (Color.lerp(scheme.primary, lift, 0.12)!, scheme.primary);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !busy;
    final (start, end) = gradientOf(scheme);

    return FilledButton.icon(
      onPressed: enabled ? onPressed : null,
      style: FilledButton.styleFrom(
        minimumSize: const Size(minTouchTarget, minTouchTarget),
        padding: dense
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: TextStyle(
          fontSize: dense ? 16 : 20,
          fontWeight: FontWeight.w600,
        ),
        iconSize: dense ? 22 : 26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundBuilder: (context, states, child) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: states.contains(WidgetState.disabled)
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [start, end],
                  ),
          ),
          child: child,
        ),
      ),
      icon: busy
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: scheme.onSurface,
              ),
            )
          : Icon(icon),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// A calm second choice next to a [GoldButton]: outlined, icon and label,
/// at least 56 px tall. [destructive] makes it red, for actions such as
/// "Something's wrong".
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.destructive = false,
    this.dense = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool destructive;

  /// Smaller text and padding, for two buttons side by side on a phone.
  /// Still at least 56 px tall.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = destructive ? scheme.error : scheme.onSurface;

    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(minTouchTarget, minTouchTarget),
        padding: dense
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        foregroundColor: color,
        side: BorderSide(
          color: destructive ? scheme.error : scheme.outline,
          width: destructive ? 1.5 : 1,
        ),
        textStyle: TextStyle(
          fontSize: dense ? 16 : 20,
          fontWeight: FontWeight.w600,
        ),
        iconSize: dense ? 22 : 26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      icon: Icon(icon),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}
