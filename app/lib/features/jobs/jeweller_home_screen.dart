import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// Jeweller's home screen: lists all active jobs with status, due date,
/// karigar name, and a "waiting" badge when entries need confirmation.
class JewellerHomeScreen extends ConsumerStatefulWidget {
  const JewellerHomeScreen({super.key});

  @override
  ConsumerState<JewellerHomeScreen> createState() => _JewellerHomeScreenState();
}

class _JewellerHomeScreenState extends ConsumerState<JewellerHomeScreen> {
  late Future<List<JobSummary>> _jobsFuture;

  @override
  void initState() {
    super.initState();
    _jobsFuture = ref.read(jobsRepositoryProvider).myJobs();
  }

  Future<void> _refresh() async {
    final future = ref.read(jobsRepositoryProvider).myJobs();
    setState(() {
      _jobsFuture = future;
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

  Future<void> _logOut() async {
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return FutureBuilder<List<JobSummary>>(
      future: _jobsFuture,
      builder: (context, snapshot) {
        final jobs = snapshot.data;
        final showFab =
            snapshot.hasData && !snapshot.hasError && (jobs?.isNotEmpty ?? false);

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.jewellerHomeTitle),
            actions: [
              TextButton.icon(
                onPressed: _logOut,
                icon: const Icon(Icons.logout),
                label: Text(strings.logOut),
              ),
            ],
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
    AsyncSnapshot<List<JobSummary>> snapshot,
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

    final jobs = snapshot.data ?? const <JobSummary>[];

    return RefreshIndicator(
      onRefresh: _refresh,
      child: jobs.isEmpty
          ? _EmptyJobsView(
              title: strings.noJobsYet,
              subtitle: strings.noJobsSubtitle,
              newJobLabel: strings.newJob,
              onNewJob: () => _openAndRefresh(AppRoutes.newJob),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: jobs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final job = jobs[index];
                    return _JobCard(
                      job: job,
                      onTap: () =>
                          _openAndRefresh(AppRoutes.jobTimelinePath(job.id)),
                    );
                  },
                ),
              ),
            ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.onTap});

  final JobSummary job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    job.code,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.end,
                    children: [
                      if (job.waitingForMe > 0)
                        _Badge(
                          label: strings.waitingBadge(job.waitingForMe),
                          backgroundColor: scheme.errorContainer,
                          foregroundColor: scheme.onErrorContainer,
                          icon: Icons.hourglass_top,
                        ),
                      _StatusBadge(status: job.status),
                    ],
                  ),
                ],
              ),
              if (job.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(job.description, style: theme.textTheme.bodyLarge),
              ],
              const SizedBox(height: 12),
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
                        DateFormat.yMMMd(strings.localeName)
                            .format(job.dueDate!),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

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

    return _Badge(label: label, backgroundColor: bg, foregroundColor: fg);
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: foregroundColor),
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
