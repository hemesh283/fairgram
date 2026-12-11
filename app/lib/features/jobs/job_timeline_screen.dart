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
import '../../widgets/app_buttons.dart';
import '../../widgets/app_card.dart';
import '../../widgets/listen_button.dart';
import '../../widgets/motion.dart';
import '../../widgets/progress_stepper.dart';
import '../../widgets/settlement_labels.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/theme_toggle.dart';

/// One job's timeline: every entry with two-party status, tamper verification
/// banner, and Return / Reconcile navigation (task K4).
///
/// Layout (P2.3c): an "Overview" section (the verification badge, then the
/// job card with the four-step progress stepper) and a "Timeline" section
/// (entries as cards on a vertical rail, each showing who has confirmed).
/// Reconcile is its own screen, opened from the gold button at the bottom.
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
      showSuccessTick(context);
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
              // Heading and the small green "verified" badge share a line;
              // a tamper warning is a full-width banner below the heading.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  _SectionTitle(strings.timelineOverviewTitle),
                  if (data.tamperedEntryNumbers.isEmpty)
                    const _VerificationBanner(tamperedEntryNumbers: []),
                ],
              ),
              if (data.tamperedEntryNumbers.isNotEmpty) ...[
                const SizedBox(height: 10),
                _VerificationBanner(
                  tamperedEntryNumbers: data.tamperedEntryNumbers,
                ),
              ],
              if (data.job != null) ...[
                const SizedBox(height: 12),
                _JobHeaderCard(job: data.job!, entries: data.entries),
              ],
              const SizedBox(height: 24),
              _SectionTitle(strings.timelineEntriesTitle),
              const SizedBox(height: 10),
              if (data.entries.isEmpty)
                _EmptyEntriesCard(
                  title: strings.noEntriesYet,
                  subtitle: strings.noEntriesSubtitle,
                )
              else
                for (var i = 0; i < data.entries.length; i++)
                  FadeSlideIn(
                    // Keyed by entry, so a refresh doesn't replay it.
                    key: ValueKey('entry-${data.entries[i].id}'),
                    index: i,
                    child: _TimelineRail(
                      status: data.entries[i].status,
                      isLast: i == data.entries.length - 1,
                      child: _TimelineEntryCard(
                        entry: data.entries[i],
                        busy: _busyEntryIds.contains(data.entries[i].id),
                        showListen: ref.watch(voiceEnabledProvider),
                        onConfirm: () => _confirm(data.entries[i]),
                        onFlag: () => _flag(data.entries[i]),
                      ),
                    ),
                  ),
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

      return Container(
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(
        text,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// The job at a glance: description, status chip, the four-step stepper,
/// then karigar/jeweller, purity, wastage and due date.
class _JobHeaderCard extends StatelessWidget {
  const _JobHeaderCard({required this.job, required this.entries});

  final JobSummary job;
  final List<LedgerEntryView> entries;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final statuses = entries.map((e) => e.status);

    return AppCard(
      padding: const EdgeInsets.all(18),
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
              JobStatusChip(status: job.status),
            ],
          ),
          const SizedBox(height: 16),
          ProgressStepper(
            current: jobStageOf(job.status, statuses),
            needsAttention: statuses.contains(EntryStatus.flagged),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _MetaItem(icon: Icons.person_outline, text: job.counterpartName),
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
    );
  }
}

/// The left rail of the timeline: a dot in the entry's status colour and a
/// line down to the next entry.
class _TimelineRail extends StatelessWidget {
  const _TimelineRail({
    required this.status,
    required this.isLast,
    required this.child,
  });

  final EntryStatus status;
  final bool isLast;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = StatusColors.of(context);
    final dot = switch (status) {
      EntryStatus.agreed => colors.agreed.foreground,
      EntryStatus.pending => colors.pending.foreground,
      EntryStatus.flagged => colors.flagged.foreground,
    };

    // A Stack sizes itself to the card; the line and dot are drawn beside
    // it. (IntrinsicHeight can't measure the card's LayoutBuilder.)
    return Stack(
      children: [
        Positioned(
          left: 11,
          top: 20,
          bottom: 0,
          child: Container(
            width: 2,
            color: isLast ? Colors.transparent : scheme.outlineVariant,
          ),
        ),
        Positioned(
          left: 5,
          top: 20,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: dot,
              shape: BoxShape.circle,
              border: Border.all(color: scheme.surface, width: 2),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: 32, bottom: isLast ? 0 : 12),
          child: child,
        ),
      ],
    );
  }
}

class _TimelineEntryCard extends StatelessWidget {
  const _TimelineEntryCard({
    required this.entry,
    required this.busy,
    required this.showListen,
    required this.onConfirm,
    required this.onFlag,
  });

  final LedgerEntryView entry;
  final bool busy;

  /// The voice switch: shows "Listen" on every entry.
  final bool showListen;
  final VoidCallback onConfirm;
  final VoidCallback onFlag;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dateText = DateFormat.yMMMd(strings.localeName)
        .format(entry.createdAt);

    return AppCard(
      highlighted: entry.waitingForMe,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                strings.entryNumberLabel(entry.entryNo),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              StatusChip(
                label: _entryKindLabel(strings, entry.kind),
                kind: StatusKind.info,
                icon: _entryKindIcon(entry.kind),
              ),
              _EntryStatusBadge(entry: entry),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _MetaItem(icon: Icons.person_outline, text: entry.createdByName),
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
          const SizedBox(height: 12),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 10),
          _WhoConfirmed(entry: entry),
          if (showListen) ...[
            const SizedBox(height: 14),
            ListenButton(entryId: entry.id, enabled: !busy),
          ],
          if (entry.waitingForMe) ...[
            const SizedBox(height: 14),
            _EntryActions(busy: busy, onConfirm: onConfirm, onFlag: onFlag),
          ],
        ],
      ),
    );
  }
}

/// "✓ Jeweller confirmed   ⌛ Karigar: not yet": both sides of the
/// two-party rule, always visible on every entry.
class _WhoConfirmed extends StatelessWidget {
  const _WhoConfirmed({required this.entry});

  final LedgerEntryView entry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        _PartyConfirmation(
          party: strings.partyJeweller,
          confirmed: entry.jewellerConfirmed,
        ),
        _PartyConfirmation(
          party: strings.karigarLabel,
          confirmed: entry.karigarConfirmed,
        ),
      ],
    );
  }
}

class _PartyConfirmation extends StatelessWidget {
  const _PartyConfirmation({required this.party, required this.confirmed});

  final String party;
  final bool confirmed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = StatusColors.of(context);
    final color = confirmed
        ? colors.agreed.foreground
        : theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          confirmed ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 20,
          color: confirmed
              ? colors.agreed.foreground
              : colors.pending.foreground,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            confirmed
                ? strings.partyConfirmed(party)
                : strings.partyNotYet(party),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontSize: 15,
              fontWeight: confirmed ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// Confirm (the one main action, gold) and "Something's wrong" (calm,
/// red outline). Side by side when there is room, otherwise Confirm on top.
class _EntryActions extends StatelessWidget {
  const _EntryActions({
    required this.busy,
    required this.onConfirm,
    required this.onFlag,
  });

  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onFlag;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final confirm = GoldButton(
      icon: Icons.check,
      label: strings.confirmButton,
      busy: busy,
      dense: true,
      onPressed: onConfirm,
    );
    final flag = SecondaryButton(
      icon: Icons.flag_outlined,
      label: strings.flagButton,
      destructive: true,
      dense: true,
      onPressed: busy ? null : onFlag,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 420) {
          return Row(
            children: [
              Expanded(child: flag),
              const SizedBox(width: 10),
              Expanded(child: confirm),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [confirm, const SizedBox(height: 10), flag],
        );
      },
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
      return StatusChip(
        label: strings.statusBothAgreed,
        kind: StatusKind.agreed,
        icon: Icons.handshake_outlined,
      );
    }

    if (entry.status == EntryStatus.flagged) {
      return StatusChip(label: strings.statusFlagged, kind: StatusKind.flagged);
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

    return StatusChip(label: waitingLabel, kind: StatusKind.pending);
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
              style: theme.textTheme.headlineSmall?.copyWith(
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
      color: scheme.surfaceContainerLow,
      shape: Border(top: BorderSide(color: scheme.outlineVariant)),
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
                    child: SecondaryButton(
                      icon: Icons.assignment_return_outlined,
                      label: strings.returnGoldButton,
                      dense: true,
                      onPressed: onReturn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GoldButton(
                      icon: Icons.balance_outlined,
                      label: strings.reconcileButton,
                      dense: true,
                      onPressed: onReconcile,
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
        Icon(icon, size: 16, color: muted),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: muted,
              fontSize: 15,
            ),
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

IconData _entryKindIcon(EntryKind kind) {
  return switch (kind) {
    EntryKind.issue => Icons.north_east,
    EntryKind.returnPiece => Icons.diamond_outlined,
    EntryKind.returnScrap => Icons.grain,
    EntryKind.adjustment => Icons.tune,
    EntryKind.settlement => Icons.gavel_outlined,
    EntryKind.payment => Icons.payments_outlined,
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
