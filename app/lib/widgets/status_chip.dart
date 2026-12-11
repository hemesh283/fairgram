import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';

/// What a chip means, which picks its colours: agreed = green,
/// pending = amber, flagged = red, info = gold (no judgement).
enum StatusKind { agreed, pending, flagged, info }

/// A small rounded label with an icon. Always a word plus an icon, never
/// colour alone, so it reads the same for colour-blind people.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.kind,
    this.icon,
  });

  final String label;
  final StatusKind kind;

  /// Defaults to ✓ / ⌛ / ⚑ / ● for the four kinds.
  final IconData? icon;

  static IconData defaultIcon(StatusKind kind) => switch (kind) {
    StatusKind.agreed => Icons.check_circle_outline,
    StatusKind.pending => Icons.hourglass_top,
    StatusKind.flagged => Icons.flag_outlined,
    StatusKind.info => Icons.circle_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final (bg, fg) = switch (kind) {
      StatusKind.agreed => (status.agreed.container, status.agreed.onContainer),
      StatusKind.pending => (
        status.pending.container,
        status.pending.onContainer,
      ),
      StatusKind.flagged => (
        status.flagged.container,
        status.flagged.onContainer,
      ),
      StatusKind.info => (scheme.primaryContainer, scheme.onPrimaryContainer),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? defaultIcon(kind), size: 18, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: fg,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A job's status as a chip: Open (gold), Returned (amber: still to be
/// reconciled and settled), Settled (green).
class JobStatusChip extends StatelessWidget {
  const JobStatusChip({super.key, required this.status});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return switch (status) {
      JobStatus.open => StatusChip(
        label: strings.jobStatusOpen,
        kind: StatusKind.info,
        icon: Icons.handyman_outlined,
      ),
      JobStatus.returned => StatusChip(
        label: strings.jobStatusReturned,
        kind: StatusKind.pending,
        icon: Icons.assignment_return_outlined,
      ),
      JobStatus.settled => StatusChip(
        label: strings.jobStatusSettled,
        kind: StatusKind.agreed,
        icon: Icons.verified_outlined,
      ),
    };
  }
}
