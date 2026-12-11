import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'app_card.dart';
import 'status_chip.dart';

/// One big number with its label, for dashboards ("Open jobs: 3").
///
/// [value] is shown exactly as given: pass text that the weight engine or a
/// repository already produced (`formatMg(...)`, a count). This widget
/// never works anything out.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.caption,
    this.tone,
    this.onTap,
  });

  final String value;
  final String label;
  final IconData? icon;

  /// A smaller line under the number, such as "in 22K".
  final String? caption;

  /// Colours the number: null = normal text, or a status colour.
  final StatusKind? tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final valueColor = switch (tone) {
      null => scheme.onSurface,
      StatusKind.agreed => status.agreed.foreground,
      StatusKind.pending => status.pending.foreground,
      StatusKind.flagged => status.flagged.foreground,
      StatusKind.info => scheme.primary,
    };

    return Semantics(
      container: true,
      label: [label, value, ?caption].join(', '),
      excludeSemantics: true,
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (caption != null) ...[
              const SizedBox(height: 4),
              Text(
                caption!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 15,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
