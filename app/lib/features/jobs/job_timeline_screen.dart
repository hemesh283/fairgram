import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../core/weight_engine.dart' as engine;
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/theme_toggle.dart';
import '../../widgets/settlement_labels.dart';

/// One job's timeline: every entry with two-party status, tamper verification
/// banner, and Return / Reconcile navigation (task K4).
class JobTimelineScreen extends ConsumerStatefulWidget {
  const JobTimelineScreen({super.key, required this.jobId});

  /// The job this screen is about, from the `/job/:id` address.
  final String jobId;

  @override
  ConsumerState<JobTimelineScreen> createState() => _JobTimelineScreenState();
}

class _JobTimelineScreenState extends ConsumerState<JobTimelineScreen> {
  late Future<_TimelineData> _timelineFuture;
  final Set<String> _busyEntryIds = {};

  @override
  void initState() {
    super.initState();
    _timelineFuture = _loadTimeline();
  }

  Future<_TimelineData> _loadTimeline() async {
    final ledger = ref.read(ledgerRepositoryProvider);
    final (entries, tamperedEntryNumbers, job) = await (
      ledger.timeline(widget.jobId),
      ledger.tamperedEntryNumbers(widget.jobId),
      _findJobSummary(),
    ).wait;

    return _TimelineData(
      job: job,
      entries: entries,
      tamperedEntryNumbers: tamperedEntryNumbers,
    );
  }

  Future<JobSummary?> _findJobSummary() async {
    try {
      final jobs = await ref.read(jobsRepositoryProvider).myJobs();
      for (final job in jobs) {
        if (job.id == widget.jobId) return job;
      }
    } catch (_) {
      // Header summary is optional; the timeline entries still render.
    }
    return null;
  }

  Future<void> _refresh() async {
    final future = _loadTimeline();
    setState(() {
      _timelineFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // Errors are displayed by the FutureBuilder.
    }
  }

  Future<void> _openAndRefresh(String path) async {
    await context.push(path);
    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _confirm(LedgerEntryView entry) async {
    if (_busyEntryIds.contains(entry.id)) return;
    final strings = AppLocalizations.of(context);

    setState(() => _busyEntryIds.add(entry.id));
    try {
      await ref.read(ledgerRepositoryProvider).confirm(entry.id);
      if (!mounted) return;
      _showSnackBar(strings.entryConfirmedMessage);
      await _refresh();
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(strings.entryActionFailed, isError: true);
    } finally {
      if (mounted) {
        setState(() => _busyEntryIds.remove(entry.id));
      }
    }
  }

  Future<void> _flag(LedgerEntryView entry) async {
    if (_busyEntryIds.contains(entry.id)) return;
    final comment = await showDialog<String>(
      context: context,
      builder: (context) => const _FlagCommentDialog(),
    );
    if (comment == null || !mounted) return;

    final strings = AppLocalizations.of(context);
    setState(() => _busyEntryIds.add(entry.id));
    try {
      await ref.read(ledgerRepositoryProvider).flag(entry.id, comment);
      if (!mounted) return;
      _showSnackBar(strings.entryFlaggedMessage);
      await _refresh();
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(strings.entryActionFailed, isError: true);
    } finally {
      if (mounted) {
        setState(() => _busyEntryIds.remove(entry.id));
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    final scheme = Theme.of(context).colorScheme;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? scheme.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return FutureBuilder<_TimelineData>(
      future: _timelineFuture,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final hasLoaded =
            snapshot.hasData && !snapshot.hasError && data != null;
        final title =
            data?.job?.code ??
            (data?.entries.isNotEmpty == true
                ? data!.entries.first.jobCode
                : strings.jobTimelineTitle);

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: const [ThemeToggleButton()],
          ),
          bottomNavigationBar: hasLoaded
              ? _TimelineActionsBar(
                  onReturn: () =>
                      _openAndRefresh(AppRoutes.jobReturnPath(widget.jobId)),
                  onReconcile: () =>
                      _openAndRefresh(AppRoutes.jobReconcilePath(widget.jobId)),
                )
              : null,
          body: _buildBody(context, strings, snapshot),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations strings,
    AsyncSnapshot<_TimelineData> snapshot,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting &&
        !snapshot.hasData &&
        !snapshot.hasError) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError || !snapshot.hasData) {
      return _ErrorView(
        message: strings.couldNotLoadTimeline,
        retryLabel: strings.retry,
        onRetry: _refresh,
      );
    }

    final data = snapshot.data!;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _VerificationBanner(
                tamperedEntryNumbers: data.tamperedEntryNumbers,
              ),
              if (data.job != null) ...[
                const SizedBox(height: 12),
                _JobHeaderCard(job: data.job!),
              ],
              const SizedBox(height: 16),
              if (data.entries.isEmpty)
                _EmptyEntriesCard(
                  title: strings.noEntriesYet,
                  subtitle: strings.noEntriesSubtitle,
                )
              else
                for (var i = 0; i < data.entries.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _TimelineEntryCard(
                    entry: data.entries[i],
                    busy: _busyEntryIds.contains(data.entries[i].id),
                    onConfirm: () => _confirm(data.entries[i]),
                    onFlag: () => _flag(data.entries[i]),
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineData {
  const _TimelineData({
    required this.job,
    required this.entries,
    required this.tamperedEntryNumbers,
  });

  final JobSummary? job;
  final List<LedgerEntryView> entries;
  final List<int> tamperedEntryNumbers;
}

class _VerificationBanner extends StatelessWidget {
  const _VerificationBanner({required this.tamperedEntryNumbers});

  final List<int> tamperedEntryNumbers;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (tamperedEntryNumbers.isEmpty) {
      final agreed = StatusColors.of(context).agreed;
      final bg = agreed.container;
      final fg = agreed.onContainer;
      final border = agreed.foreground;

      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.verified_user_outlined, size: 18, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  strings.recordVerified,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: fg,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final entryList = tamperedEntryNumbers.map((n) => '#$n').join(', ');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.error, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: scheme.error, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.tamperWarningTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.tamperWarningMessage(entryList),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JobHeaderCard extends StatelessWidget {
  const _JobHeaderCard({required this.job});

  final JobSummary job;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    job.description.isNotEmpty ? job.description : job.code,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _JobStatusBadge(status: job.status),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _MetaItem(
                  icon: Icons.person_outline,
                  text: job.counterpartName,
                ),
                _MetaItem(
                  icon: Icons.workspace_premium_outlined,
                  text: _purityLabel(strings, job.purityPpt),
                ),
                _MetaItem(
                  icon: Icons.percent,
                  text: strings.wastageSummary(_formatWastageBp(job.wastageBp)),
                ),
                if (job.dueDate != null)
                  _MetaItem(
                    icon: Icons.event_outlined,
                    text: strings.dueDateLabel(
                      DateFormat.yMMMd(strings.localeName).format(job.dueDate!),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineEntryCard extends StatelessWidget {
  const _TimelineEntryCard({
    required this.entry,
    required this.busy,
    required this.onConfirm,
    required this.onFlag,
  });

  final LedgerEntryView entry;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onFlag;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dateText = DateFormat.yMMMd(strings.localeName)
        .format(entry.createdAt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      strings.entryNumberLabel(entry.entryNo),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _PillBadge(
                      label: _entryKindLabel(strings, entry.kind),
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                    ),
                  ],
                ),
                _EntryStatusBadge(entry: entry),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                _MetaItem(
                  icon: Icons.person_outline,
                  text: entry.createdByName,
                ),
                _MetaItem(icon: Icons.event_outlined, text: dateText),
              ],
            ),
            if (entry.grossMg != null || entry.amountPaise != null) ...[
              const SizedBox(height: 12),
              _AmountOrWeightPanel(entry: entry),
            ],
            if (entry.note != null && entry.note!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                entryNoteText(strings, entry),
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (entry.status == EntryStatus.flagged &&
                entry.flagComment != null &&
                entry.flagComment!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.flag_outlined, size: 18, color: scheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        strings.flaggedReasonLabel(entry.flagComment!),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (entry.waitingForMe) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : onFlag,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(minTouchTarget, minTouchTarget),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        foregroundColor: scheme.error,
                        side: BorderSide(color: scheme.error),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.flag_outlined, size: 20),
                      label: Text(
                        strings.flagButton,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: busy ? null : onConfirm,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(minTouchTarget, minTouchTarget),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        iconSize: 20,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.check),
                      label: Text(
                        strings.confirmButton,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EntryStatusBadge extends StatelessWidget {
  const _EntryStatusBadge({required this.entry});

  final LedgerEntryView entry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    if (entry.status == EntryStatus.agreed) {
      return _PillBadge(
        label: strings.statusBothAgreed,
        backgroundColor: StatusColors.of(context).agreed.container,
        foregroundColor: StatusColors.of(context).agreed.onContainer,
      );
    }

    if (entry.status == EntryStatus.flagged) {
      return _PillBadge(
        label: strings.statusFlagged,
        backgroundColor: StatusColors.of(context).flagged.container,
        foregroundColor: StatusColors.of(context).flagged.onContainer,
      );
    }

    final waitingLabel = switch ((
      entry.jewellerConfirmed,
      entry.karigarConfirmed,
    )) {
      (false, false) => strings.statusWaitingForBoth,
      (true, false) => strings.statusWaitingForKarigar,
      (false, true) => strings.statusWaitingForJeweller,
      (true, true) => strings.statusBothAgreed,
    };

    return _PillBadge(
      label: waitingLabel,
      backgroundColor: StatusColors.of(context).pending.container,
      foregroundColor: StatusColors.of(context).pending.onContainer,
      icon: Icons.hourglass_top,
    );
  }
}

class _JobStatusBadge extends StatelessWidget {
  const _JobStatusBadge({required this.status});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    final (label, bg, fg) = switch (status) {
      JobStatus.open => (
        strings.jobStatusOpen,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      JobStatus.returned => (
        strings.jobStatusReturned,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      JobStatus.settled => (
        strings.jobStatusSettled,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    };

    return _PillBadge(label: label, backgroundColor: bg, foregroundColor: fg);
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountOrWeightPanel extends StatelessWidget {
  const _AmountOrWeightPanel({required this.entry});

  final LedgerEntryView entry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (entry.grossMg != null) ...[
            Text(
              engine.formatMg(entry.grossMg!),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (entry.purityPpt != null ||
                entry.stoneMg > 0 ||
                entry.fineMg != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  if (entry.purityPpt != null)
                    Text(
                      _purityLabel(strings, entry.purityPpt!),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                  if (entry.stoneMg > 0)
                    Text(
                      strings.stoneWeightPreview(
                        engine.formatMg(entry.stoneMg),
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (entry.fineMg != null)
                    Text(
                      strings.fineGoldPreview(engine.formatMg(entry.fineMg!)),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ] else if (entry.amountPaise != null) ...[
            Text(
              _formatPaise(entry.amountPaise!),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimelineActionsBar extends StatelessWidget {
  const _TimelineActionsBar({
    required this.onReturn,
    required this.onReconcile,
  });

  final VoidCallback onReturn;
  final VoidCallback onReconcile;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Material(
      elevation: 4,
      color: scheme.surface,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onReturn,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(minTouchTarget, minTouchTarget),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(
                        Icons.assignment_return_outlined,
                        size: 22,
                      ),
                      label: Text(
                        strings.returnGoldButton,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onReconcile,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(minTouchTarget, minTouchTarget),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        iconSize: 22,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.balance_outlined),
                      label: Text(
                        strings.reconcileButton,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlagCommentDialog extends StatefulWidget {
  const _FlagCommentDialog();

  @override
  State<_FlagCommentDialog> createState() => _FlagCommentDialogState();
}

class _FlagCommentDialogState extends State<_FlagCommentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(strings.flagDialogTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLines: 3,
          minLines: 2,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: strings.flagCommentLabel,
            hintText: strings.flagCommentHint,
            border: const OutlineInputBorder(),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return strings.flagCommentRequired;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancelButton),
        ),
        FilledButton.icon(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            minimumSize: const Size(minTouchTarget, minTouchTarget),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          icon: const Icon(Icons.flag),
          label: Text(strings.sendFlagButton),
        ),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: muted),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}

class _EmptyEntriesCard extends StatelessWidget {
  const _EmptyEntriesCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(retryLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _entryKindLabel(AppLocalizations strings, EntryKind kind) {
  return switch (kind) {
    EntryKind.issue => strings.entryKindIssue,
    EntryKind.returnPiece => strings.entryKindReturnPiece,
    EntryKind.returnScrap => strings.entryKindReturnScrap,
    EntryKind.adjustment => strings.entryKindAdjustment,
    EntryKind.settlement => strings.entryKindSettlement,
    EntryKind.payment => strings.entryKindPayment,
  };
}

String _purityLabel(AppLocalizations strings, int purityPpt) {
  return switch (purityPpt) {
    916 => strings.purity22k,
    750 => strings.purity18k,
    999 => strings.purity24k,
    _ => strings.purityOtherPpt(purityPpt),
  };
}

String _formatWastageBp(int bp) {
  final whole = bp ~/ 100;
  final frac = bp % 100;
  if (frac == 0) return '$whole';
  final trimmed = frac
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0$'), '');
  return '$whole.$trimmed';
}

String _formatPaise(int paise) {
  final sign = paise < 0 ? '-' : '';
  final abs = paise.abs();
  final rupees = abs ~/ 100;
  final rem = (abs % 100).toString().padLeft(2, '0');
  return '$sign₹$rupees.$rem';
}
