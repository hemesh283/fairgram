import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/app_localizations.dart';

/// The four stages of a job, in order.
enum JobStage { issued, returned, bothConfirmed, settled }

/// Which stage a job is at, from what the repositories already say:
/// - settled once a settlement is agreed (`JobStatus.settled`);
/// - both confirmed once a return is agreed and no entry is still waiting
///   or flagged;
/// - returned once a return is agreed (`JobStatus.returned`);
/// - issued otherwise.
///
/// No weights or money: only the job's status and its entries' statuses.
JobStage jobStageOf(JobStatus status, Iterable<EntryStatus> entryStatuses) {
  return switch (status) {
    JobStatus.settled => JobStage.settled,
    JobStatus.returned
        when entryStatuses.every((s) => s == EntryStatus.agreed) =>
      JobStage.bothConfirmed,
    JobStatus.returned => JobStage.returned,
    JobStatus.open => JobStage.issued,
  };
}

String jobStageLabel(AppLocalizations strings, JobStage stage) =>
    switch (stage) {
      JobStage.issued => strings.stepIssued,
      JobStage.returned => strings.stepReturned,
      JobStage.bothConfirmed => strings.stepBothConfirmed,
      JobStage.settled => strings.stepSettled,
    };

/// Issued → Returned → Both confirmed → Settled, as a row of dots joined by
/// lines. Stages before [current] are done (gold ✓), [current] is ringed,
/// later ones are grey. When the job is settled every stage is done.
/// [needsAttention] (an entry is flagged) turns the current dot red with ⚑.
///
/// Screen readers hear one sentence, such as
/// "Issued, done. Returned, now. Both confirmed. Settled."
class ProgressStepper extends StatelessWidget {
  const ProgressStepper({
    super.key,
    required this.current,
    this.needsAttention = false,
    this.compact = false,
  });

  final JobStage current;
  final bool needsAttention;

  /// A slim bar of four segments with no labels, for job cards in a list.
  /// Screen readers hear the same sentence as the full stepper.
  final bool compact;

  bool _isDone(JobStage stage) =>
      stage.index < current.index || current == JobStage.settled;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    final spoken = [
      for (final stage in JobStage.values)
        _isDone(stage)
            ? '${jobStageLabel(strings, stage)}, ${strings.stepDone}'
            : stage == current
            ? '${jobStageLabel(strings, stage)}, '
                  '${needsAttention ? strings.stepNeedsAttention : strings.stepNow}'
            : jobStageLabel(strings, stage),
    ].join('. ');

    return Semantics(
      container: true,
      label: '$spoken.',
      excludeSemantics: true,
      child: compact
          ? _compactBar(context)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final stage in JobStage.values)
                  Expanded(
                    child: _Step(
                      label: jobStageLabel(strings, stage),
                      number: stage.index + 1,
                      done: _isDone(stage),
                      isCurrent: stage == current && !_isDone(stage),
                      attention: needsAttention && stage == current,
                      lineBefore: stage != JobStage.values.first,
                      lineAfter: stage != JobStage.values.last,
                      lineBeforeDone: stage.index <= current.index,
                      lineAfterDone: _isDone(stage),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _compactBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final stage in JobStage.values) ...[
          if (stage != JobStage.values.first) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: _isDone(stage)
                    ? scheme.primary
                    : stage == current
                    ? (needsAttention
                          ? scheme.error
                          : scheme.primary.withValues(alpha: 0.45))
                    : scheme.outlineVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.number,
    required this.done,
    required this.isCurrent,
    required this.attention,
    required this.lineBefore,
    required this.lineAfter,
    required this.lineBeforeDone,
    required this.lineAfterDone,
  });

  final String label;
  final int number;
  final bool done;
  final bool isCurrent;
  final bool attention;
  final bool lineBefore;
  final bool lineAfter;
  final bool lineBeforeDone;
  final bool lineAfterDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = attention ? scheme.error : scheme.primary;

    Widget line(bool visible, bool filled) => Expanded(
      child: Container(
        height: 2,
        color: !visible
            ? Colors.transparent
            : filled
            ? scheme.primary
            : scheme.outlineVariant,
      ),
    );

    final Widget dot;
    if (done) {
      dot = CircleAvatar(
        radius: 14,
        backgroundColor: scheme.primary,
        child: Icon(Icons.check, size: 18, color: scheme.onPrimary),
      );
    } else if (isCurrent) {
      dot = Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surface,
          border: Border.all(color: accent, width: 2.5),
        ),
        child: attention
            ? Icon(Icons.flag, size: 16, color: accent)
            : Text(
                '$number',
                style: theme.textTheme.labelMedium?.copyWith(color: accent),
              ),
      );
    } else {
      dot = Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outline),
        ),
        child: Text(
          '$number',
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            line(lineBefore, lineBeforeDone),
            dot,
            line(lineAfter, lineAfterDone),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
              color: done || isCurrent
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
