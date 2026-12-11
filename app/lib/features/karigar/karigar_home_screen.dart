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

/// Karigar's home screen, in two sections:
/// 1. "Waiting for you": one large card per ledger entry he still has to
///    confirm or flag, with Confirm and "Something's wrong" (and Listen when
///    the voice switch is on). Tapping the card opens its job.
/// 2. "My jobs": every job he has (product rule 4: he sees his full account),
///    with its status and how many entries wait for him. Tapping a job opens
///    its timeline, and from there Reconcile.
class KarigarHomeScreen extends ConsumerStatefulWidget {
  const KarigarHomeScreen({super.key});

  @override
  ConsumerState<KarigarHomeScreen> createState() => _KarigarHomeScreenState();
}

/// What the karigar home shows: entries waiting for him and all his jobs.
typedef _KarigarHomeData = ({
  List<LedgerEntryView> waiting,
  List<JobSummary> jobs,
});

class _KarigarHomeScreenState extends ConsumerState<KarigarHomeScreen> {
  late Future<_KarigarHomeData> _dataFuture;
  final Set<String> _busyEntryIds = {};
  final Set<String> _listeningEntryIds = {};

  @override
  void initState() {
    super.initState();
    _dataFuture = _load();
  }

  /// Loads both lists at the same time. `.wait` on a record of futures waits
  /// for both and fails if either fails, so there is one loading state and
  /// one error state for the whole screen.
  Future<_KarigarHomeData> _load() async {
    final (waiting, jobs) = await (
      ref.read(ledgerRepositoryProvider).waitingForMe(),
      ref.read(jobsRepositoryProvider).myJobs(),
    ).wait;
    return (waiting: waiting, jobs: jobs);
  }

  Future<void> _refresh() async {
    final future = _load();
    setState(() {
      _dataFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // Errors are displayed by the FutureBuilder.
    }
  }

  Future<void> _logOut() async {
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  /// Opens a job's timeline; reloads when he comes back, because he may have
  /// confirmed, returned or settled something there.
  Future<void> _openJob(String jobId) async {
    await context.push(AppRoutes.jobTimelinePath(jobId));
    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _listen(LedgerEntryView entry) async {
    if (_listeningEntryIds.contains(entry.id)) return;
    final strings = AppLocalizations.of(context);
    final language =
        ref.read(authRepositoryProvider).currentProfile?.language ??
        strings.localeName;

    setState(() => _listeningEntryIds.add(entry.id));
    try {
      await ref.read(aiRepositoryProvider).readAloud(entry.id, language);
      if (!mounted) return;
      _showSnackBar(strings.voiceReadyMessage);
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(strings.listenFailedMessage, isError: true);
    } finally {
      if (mounted) {
        setState(() => _listeningEntryIds.remove(entry.id));
      }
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
    final voiceEnabled = ref.watch(voiceEnabledProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.karigarHomeTitle),
        actions: [
          TextButton.icon(
            onPressed: _logOut,
            icon: const Icon(Icons.logout),
            label: Text(strings.logOut),
          ),
        ],
      ),
      body: FutureBuilder<_KarigarHomeData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData &&
              !snapshot.hasError) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErrorView(
              message: strings.karigarHomeLoadFailed,
              retryLabel: strings.retry,
              onRetry: _refresh,
            );
          }

          final waiting = snapshot.data?.waiting ?? const <LedgerEntryView>[];
          final jobs = snapshot.data?.jobs ?? const <JobSummary>[];

          return RefreshIndicator(
            onRefresh: _refresh,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    _SectionHeader(
                      icon: Icons.pending_actions_outlined,
                      title: strings.karigarWaitingSectionTitle,
                    ),
                    if (waiting.isEmpty)
                      _AllCaughtUpCard(
                        title: strings.karigarAllCaughtUp,
                        subtitle: strings.karigarNoWaitingEntries,
                      ),
                    for (final entry in waiting) ...[
                      _WaitingEntryCard(
                        entry: entry,
                        busy: _busyEntryIds.contains(entry.id),
                        listening: _listeningEntryIds.contains(entry.id),
                        onListen: voiceEnabled ? () => _listen(entry) : null,
                        onConfirm: () => _confirm(entry),
                        onFlag: () => _flag(entry),
                        onOpenJob: () => _openJob(entry.jobId),
                      ),
                      const SizedBox(height: 16),
                    ],
                    const SizedBox(height: 16),
                    _SectionHeader(
                      icon: Icons.work_outline,
                      title: strings.karigarMyJobsTitle,
                    ),
                    if (jobs.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          strings.karigarNoJobs,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    for (final job in jobs) ...[
                      _KarigarJobCard(job: job, onOpen: () => _openJob(job.id)),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Icon(icon, size: 26, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaitingEntryCard extends StatelessWidget {
  const _WaitingEntryCard({
    required this.entry,
    required this.busy,
    required this.listening,
    required this.onListen,
    required this.onConfirm,
    required this.onFlag,
    required this.onOpenJob,
  });

  final LedgerEntryView entry;
  final bool busy;
  final bool listening;

  /// Null when the voice switch is off: the Listen button is not shown.
  final VoidCallback? onListen;
  final VoidCallback onConfirm;
  final VoidCallback onFlag;

  /// Tapping the card (not a button) opens the entry's job.
  final VoidCallback onOpenJob;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final kindLabel = _entryKindLabel(strings, entry.kind);
    final dateText = DateFormat.yMMMd(strings.localeName)
        .format(entry.createdAt);

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenJob,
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          strings.jobEntryLabel(entry.jobCode, entry.entryNo),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      kindLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.storefront_outlined,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.createdByName,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dateText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (entry.grossMg != null || entry.amountPaise != null) ...[
                const SizedBox(height: 12),
                _AmountOrWeightPanel(entry: entry),
              ],
              if (entry.note != null && entry.note!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(entry.note!, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: 14),
              if (onListen != null) ...[
                FilledButton.tonalIcon(
                  onPressed: busy || listening ? null : onListen,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(minTouchTarget, minTouchTarget),
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                    iconSize: 28,
                  ),
                  icon: listening
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : const Icon(Icons.play_arrow),
                  label: Text(strings.listenButton),
                ),
                const SizedBox(height: 10),
              ],
              FilledButton.icon(
                onPressed: busy ? null : onConfirm,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(minTouchTarget, minTouchTarget),
                ),
                icon: const Icon(Icons.check),
                label: Text(strings.confirmButton),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: busy ? null : onFlag,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(minTouchTarget, minTouchTarget),
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error, width: 1.5),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                  iconSize: 28,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.flag_outlined),
                label: Text(strings.flagButton),
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (entry.grossMg != null) ...[
            Text(
              engine.formatMg(entry.grossMg!),
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
            if (entry.purityPpt != null ||
                entry.stoneMg > 0 ||
                entry.fineMg != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  if (entry.purityPpt != null)
                    Text(
                      _purityLabel(strings, entry.purityPpt!),
                      style: theme.textTheme.bodyLarge?.copyWith(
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
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
          ],
        ],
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

/// Shown under "Waiting for you" when nothing waits for him.
class _AllCaughtUpCard extends StatelessWidget {
  const _AllCaughtUpCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.task_alt, size: 40, color: theme.colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of his jobs: code, what it is, the jeweller, its status, and whether
/// anything waits for him. The whole card is one tap target that opens the
/// job's timeline.
class _KarigarJobCard extends StatelessWidget {
  const _KarigarJobCard({required this.job, required this.onOpen});

  final JobSummary job;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      job.code,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _JobStatusChip(status: job.status),
                    if (job.waitingForMe > 0)
                      _Chip(
                        label: strings.waitingBadge(job.waitingForMe),
                        icon: Icons.hourglass_top,
                        background: scheme.errorContainer,
                        foreground: scheme.onErrorContainer,
                      ),
                  ],
                ),
                if (job.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(job.description, style: theme.textTheme.bodyLarge),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        job.counterpartName,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    Text(
                      strings.karigarOpenJob,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(Icons.chevron_right, color: scheme.primary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Open / returned / settled, as an icon and a word (never colour alone).
class _JobStatusChip extends StatelessWidget {
  const _JobStatusChip({required this.status});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    final (label, icon, bg, fg) = switch (status) {
      JobStatus.open => (
        strings.jobStatusOpen,
        Icons.handyman_outlined,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      JobStatus.returned => (
        strings.jobStatusReturned,
        Icons.assignment_return_outlined,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      JobStatus.settled => (
        strings.jobStatusSettled,
        Icons.verified_outlined,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    };

    return _Chip(label: label, icon: icon, background: bg, foreground: fg);
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
          ),
        ],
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

String _formatPaise(int paise) {
  final sign = paise < 0 ? '-' : '';
  final abs = paise.abs();
  final rupees = abs ~/ 100;
  final rem = (abs % 100).toString().padLeft(2, '0');
  return '$sign₹$rupees.$rem';
}
