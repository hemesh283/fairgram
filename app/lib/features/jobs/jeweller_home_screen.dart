import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/weight_engine.dart' as engine;
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_card.dart';
import '../../widgets/motion.dart';
import '../../widgets/progress_stepper.dart';
import '../../widgets/stat_tile.dart';
import '../../widgets/status_chip.dart';
import '../login/home_account_actions.dart';

/// Jeweller's home screen, a dashboard (P2.3b):
/// - three stat tiles: open jobs, fine gold still out with karigars (from
///   the weight engine's `goldOutMg`), and entries flagged;
/// - a card per job with its status chip, a "waiting" chip when entries
///   need the jeweller's confirmation, a slim progress bar, the karigar
///   and the due date.
class JewellerHomeScreen extends ConsumerStatefulWidget {
  const JewellerHomeScreen({super.key});

  /// From this width the dashboard uses two columns (P2.5).
  static const twoColumnWidth = 1000.0;

  /// The widest the two-column dashboard grows; it stays centred beyond.
  static const wideMaxWidth = 1200.0;

  /// The left column of numbers.
  static const statsColumnWidth = 340.0;

  @override
  ConsumerState<JewellerHomeScreen> createState() => _JewellerHomeScreenState();
}

/// One job on the dashboard with what its card needs.
typedef _JobRow = ({
  JobSummary job,
  JobStage stage,
  bool hasFlag,
  JobBalance balance,
});

/// Everything the dashboard shows, loaded together.
typedef _Dashboard = ({List<_JobRow> jobs, int goldOutMg, int flaggedCount});

class _JewellerHomeScreenState extends ConsumerState<JewellerHomeScreen> {
  late Future<_Dashboard> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _load();
  }

  /// Loads the jobs, then each job's entries and agreed balance at once.
  Future<_Dashboard> _load() async {
    final ledger = ref.read(ledgerRepositoryProvider);
    final jobs = await ref.read(jobsRepositoryProvider).myJobs();
    final rows = await Future.wait(
      jobs.map((job) async {
        final (entries, balance) = await (
          ledger.timeline(job.id),
          ledger.balance(job.id),
        ).wait;
        final statuses = entries.map((e) => e.status);
        return (
          job: job,
          stage: jobStageOf(job.status, statuses),
          hasFlag: statuses.contains(EntryStatus.flagged),
          balance: balance,
          flagged: statuses.where((s) => s == EntryStatus.flagged).length,
        );
      }),
    );
    return (
      jobs: [
        for (final r in rows)
          (job: r.job, stage: r.stage, hasFlag: r.hasFlag, balance: r.balance),
      ],
      goldOutMg: engine.goldOutMg([
        for (final r in rows)
          if (r.job.status != JobStatus.settled)
            (
              issuedFineMg: r.balance.issuedFineMg,
              returnedFineMg: r.balance.returnedFineMg,
            ),
      ]),
      flaggedCount: rows.fold(0, (sum, r) => sum + r.flagged),
    );
  }

  Future<void> _refresh() async {
    final future = _load();
    setState(() {
      _dashboardFuture = future;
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

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return FutureBuilder<_Dashboard>(
      future: _dashboardFuture,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final showFab =
            snapshot.hasData &&
            !snapshot.hasError &&
            (data?.jobs.isNotEmpty ?? false);

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.jewellerHomeTitle),
            actions: const [HomeAccountActions()],
          ),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: () => _openAndRefresh(AppRoutes.newJob),
                  icon: const Icon(Icons.add),
                  label: Text(strings.newJob),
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
    AsyncSnapshot<_Dashboard> snapshot,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting &&
        !snapshot.hasData &&
        !snapshot.hasError) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return _ErrorView(
        message: strings.couldNotLoadJobs,
        retryLabel: strings.retry,
        onRetry: _refresh,
      );
    }

    final data = snapshot.data!;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: data.jobs.isEmpty
          ? _EmptyJobsView(
              title: strings.noJobsYet,
              subtitle: strings.noJobsSubtitle,
              newJobLabel: strings.newJob,
              onNewJob: () => _openAndRefresh(AppRoutes.newJob),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final jobsTitle = Text(
                  strings.dashboardJobsTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                );
                final jobCards = [
                  for (final (index, row) in data.jobs.indexed) ...[
                    if (index > 0) const SizedBox(height: 12),
                    FadeSlideIn(
                      index: index + 3,
                      child: TiltOnHover(
                        child: _JobCard(
                          row: row,
                          onTap: () => _openAndRefresh(
                            AppRoutes.jobTimelinePath(row.job.id),
                          ),
                        ),
                      ),
                    ),
                  ],
                ];

                // Wide (P2.5): numbers in a left column, jobs on the right.
                if (constraints.maxWidth >= JewellerHomeScreen.twoColumnWidth) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: JewellerHomeScreen.wideMaxWidth,
                      ),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                key: const ValueKey('dashboard-stats-column'),
                                width: JewellerHomeScreen.statsColumnWidth,
                                child: _StatTiles(data: data),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                key: const ValueKey('dashboard-jobs-column'),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    jobsTitle,
                                    const SizedBox(height: 12),
                                    ...jobCards,
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Phones and tablets: one column, as before.
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      children: [
                        _StatTiles(data: data),
                        const SizedBox(height: 24),
                        jobsTitle,
                        const SizedBox(height: 12),
                        ...jobCards,
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// The three numbers at the top. On a phone, gold out gets the full width
/// (its number is the longest) and the two counts share a row below,
/// without icons so their labels have room; from 600 px, all three sit in
/// one row with icons.
class _StatTiles extends StatelessWidget {
  const _StatTiles({required this.data});

  final _Dashboard data;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final openJobs = data.jobs
        .where((r) => r.job.status != JobStatus.settled)
        .length;

    final goldOut = StatTile(
      key: const ValueKey('stat-gold-out'),
      icon: Icons.scale_outlined,
      label: strings.dashboardGoldOut,
      value: engine.formatMg(data.goldOutMg),
      caption: strings.dashboardGoldOutCaption,
      tone: StatusKind.info,
    );
    StatTile open({required bool wide}) => StatTile(
      key: const ValueKey('stat-open-jobs'),
      icon: wide ? Icons.work_outline : null,
      label: strings.dashboardOpenJobs,
      value: '$openJobs',
    );
    StatTile flagged({required bool wide}) => StatTile(
      key: const ValueKey('stat-flagged'),
      icon: wide ? Icons.flag_outlined : null,
      label: strings.dashboardFlagged,
      value: '${data.flaggedCount}',
      tone: data.flaggedCount > 0 ? StatusKind.flagged : null,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: _animated(0, goldOut)),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: _animated(1, open(wide: true))),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: _animated(2, flagged(wide: true))),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _animated(0, goldOut),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _animated(1, open(wide: false))),
                  const SizedBox(width: 12),
                  Expanded(child: _animated(2, flagged(wide: false))),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A dashboard tile with its motion (P2.4): fades in at [index] in the
/// stagger, tilts on hover.
Widget _animated(int index, Widget tile) => FadeSlideIn(
  index: index,
  child: TiltOnHover(child: tile),
);

class _JobCard extends StatelessWidget {
  const _JobCard({required this.row, required this.onTap});

  final _JobRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final job = row.job;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.code,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (job.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(job.description, style: theme.textTheme.bodyLarge),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              JobStatusChip(status: job.status),
              if (job.waitingForMe > 0)
                StatusChip(
                  label: strings.waitingBadge(job.waitingForMe),
                  kind: StatusKind.pending,
                ),
              if (row.hasFlag)
                StatusChip(
                  label: strings.dashboardFlaggedChip,
                  kind: StatusKind.flagged,
                ),
            ],
          ),
          const SizedBox(height: 14),
          ProgressStepper(
            current: row.stage,
            needsAttention: row.hasFlag,
            compact: true,
          ),
          const SizedBox(height: 6),
          Text(
            strings.jobStageStep(
              row.stage.index + 1,
              jobStageLabel(strings, row.stage),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _MetaItem(
                icon: Icons.handyman_outlined,
                text: job.counterpartName,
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
        Icon(icon, size: 18, color: muted),
        const SizedBox(width: 6),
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

class _EmptyJobsView extends StatelessWidget {
  const _EmptyJobsView({
    required this.title,
    required this.subtitle,
    required this.newJobLabel,
    required this.onNewJob,
  });

  final String title;
  final String subtitle;
  final String newJobLabel;
  final VoidCallback onNewJob;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 72,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: onNewJob,
                        icon: const Icon(Icons.add),
                        label: Text(newJobLabel),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
