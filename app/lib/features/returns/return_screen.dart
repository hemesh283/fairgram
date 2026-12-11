import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../core/weight_engine.dart' as engine;
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/theme_toggle.dart';

/// Record returned pieces or scrap for a job (task K5).
class ReturnScreen extends ConsumerStatefulWidget {
  const ReturnScreen({super.key, required this.jobId});

  /// The job this screen is about, from the `/job/:id/return` address.
  final String jobId;

  @override
  ConsumerState<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends ConsumerState<ReturnScreen> {
  late Future<JobSummary?> _jobFuture;
  final _formKey = GlobalKey<FormState>();

  final _goldWeightController = TextEditingController();
  final _stoneWeightController = TextEditingController();
  final _noteController = TextEditingController();

  EntryKind _kind = EntryKind.returnPiece;
  int _purityPpt = 916;
  bool _initializedPurity = false;
  bool _submitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _jobFuture = _loadJob();
  }

  @override
  void dispose() {
    _goldWeightController.dispose();
    _stoneWeightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<JobSummary?> _loadJob() async {
    final jobs = await ref.read(jobsRepositoryProvider).myJobs();
    for (final job in jobs) {
      if (job.id == widget.jobId) return job;
    }
    return null;
  }

  void _reloadJob() {
    setState(() {
      _initializedPurity = false;
      _jobFuture = _loadJob();
    });
  }

  void _ensureInitialPurity(JobSummary? job) {
    if (_initializedPurity) return;
    _initializedPurity = true;
    if (job != null) {
      _purityPpt = job.purityPpt;
    }
  }

  Future<void> _submit() async {
    setState(() => _submitError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final grossMg = engine.parseGramsToMg(_goldWeightController.text);
    final stoneText = _stoneWeightController.text.trim();
    final stoneMg = stoneText.isEmpty ? 0 : engine.parseGramsToMg(stoneText);
    if (grossMg == null ||
        grossMg <= 0 ||
        stoneMg == null ||
        stoneMg > grossMg) {
      return;
    }

    final noteText = _noteController.text.trim();
    setState(() => _submitting = true);
    try {
      await ref.read(ledgerRepositoryProvider).addReturn(
            widget.jobId,
            _kind,
            grossMg: grossMg,
            stoneMg: stoneMg,
            purityPpt: _purityPpt,
            note: noteText.isEmpty ? null : noteText,
          );
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(strings.returnSavedMessage)));
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go(AppRoutes.jobTimelinePath(widget.jobId));
      }
    } catch (error) {
      if (!mounted) return;
      final reason = error is StateError ? error.message : error.toString();
      setState(() {
        _submitError = AppLocalizations.of(context).saveReturnFailed(reason);
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.returnScreenTitle),
        actions: const [ThemeToggleButton()],
      ),
      body: FutureBuilder<JobSummary?>(
        future: _jobFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData &&
              !snapshot.hasError) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErrorState(
              message: strings.couldNotLoadJob,
              retryLabel: strings.retry,
              onRetry: _reloadJob,
            );
          }

          final job = snapshot.data;
          _ensureInitialPurity(job);
          return _buildForm(context, strings, job);
        },
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations strings,
    JobSummary? job,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final grossMg = engine.parseGramsToMg(_goldWeightController.text);
    final stoneText = _stoneWeightController.text.trim();
    final stoneMg = stoneText.isEmpty ? 0 : engine.parseGramsToMg(stoneText);
    final canPreviewFine = grossMg != null &&
        grossMg > 0 &&
        stoneMg != null &&
        stoneMg <= grossMg;

    final purityOptions = <int>[916, 750, 999];
    if (job != null && !purityOptions.contains(job.purityPpt)) {
      purityOptions.insert(0, job.purityPpt);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (job != null) ...[
                  _JobContextBanner(job: job),
                  const SizedBox(height: 16),
                ],
                Text(
                  strings.returnKindLabel,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _ReturnKindButton(
                        label: strings.returnPiecesOption,
                        icon: Icons.diamond_outlined,
                        selected: _kind == EntryKind.returnPiece,
                        enabled: !_submitting,
                        onPressed: () =>
                            setState(() => _kind = EntryKind.returnPiece),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ReturnKindButton(
                        label: strings.returnScrapOption,
                        icon: Icons.grain,
                        selected: _kind == EntryKind.returnScrap,
                        enabled: !_submitting,
                        onPressed: () =>
                            setState(() => _kind = EntryKind.returnScrap),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  strings.purityLabel,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final ppt in purityOptions)
                      ChoiceChip(
                        label: Text(_purityLabel(strings, ppt)),
                        selected: _purityPpt == ppt,
                        onSelected: _submitting
                            ? null
                            : (selected) {
                                if (selected) {
                                  setState(() => _purityPpt = ppt);
                                }
                              },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _goldWeightController,
                  enabled: !_submitting,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: strings.goldWeightLabel,
                    hintText: strings.goldWeightHint,
                    suffixText: 'g',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final parsed = engine.parseGramsToMg(value ?? '');
                    if (parsed == null) return strings.goldWeightInvalid;
                    if (parsed <= 0) return strings.goldWeightMustBePositive;
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _stoneWeightController,
                  enabled: !_submitting,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: strings.stoneWeightLabel,
                    hintText: strings.stoneWeightHint,
                    suffixText: 'g',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final trimmed = (value ?? '').trim();
                    if (trimmed.isEmpty) return null;
                    final parsedStone = engine.parseGramsToMg(trimmed);
                    if (parsedStone == null) return strings.stoneWeightInvalid;
                    final parsedGross =
                        engine.parseGramsToMg(_goldWeightController.text);
                    if (parsedGross != null && parsedStone > parsedGross) {
                      return strings.stoneWeightExceedsGold;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteController,
                  enabled: !_submitting,
                  maxLines: 2,
                  minLines: 1,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: strings.returnNoteLabel,
                    hintText: strings.returnNoteHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (grossMg != null && grossMg > 0) ...[
                  const SizedBox(height: 16),
                  _WeightPreviewCard(
                    grossFormatted: engine.formatMg(grossMg),
                    stoneFormatted: stoneMg != null && stoneMg > 0
                        ? engine.formatMg(stoneMg)
                        : null,
                    fineFormatted: canPreviewFine
                        ? engine.formatMg(
                            engine.fineMg(grossMg, stoneMg, _purityPpt),
                          )
                        : null,
                  ),
                ],
                if (_submitError != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _submitError!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(strings.saveReturnButton),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JobContextBanner extends StatelessWidget {
  const _JobContextBanner({required this.job});

  final JobSummary job;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(Icons.work_outline, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.code,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (job.description.isNotEmpty)
                    Text(
                      job.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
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

class _ReturnKindButton extends StatelessWidget {
  const _ReturnKindButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const textStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
    final onTap = enabled ? onPressed : null;

    if (selected) {
      return Semantics(
        selected: true,
        child: FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            minimumSize: const Size(minTouchTarget, minTouchTarget),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            textStyle: textStyle,
            iconSize: 22,
            shape: shape,
          ),
          icon: Icon(icon),
          label: Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    return Semantics(
      selected: false,
      child: OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          textStyle: textStyle,
          shape: shape,
        ),
        icon: Icon(icon, size: 22),
        label: Text(
          label,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _WeightPreviewCard extends StatelessWidget {
  const _WeightPreviewCard({
    required this.grossFormatted,
    required this.stoneFormatted,
    required this.fineFormatted,
  });

  final String grossFormatted;
  final String? stoneFormatted;
  final String? fineFormatted;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.enteredWeightPreview(grossFormatted),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (stoneFormatted != null) ...[
              const SizedBox(height: 4),
              Text(
                strings.stoneWeightPreview(stoneFormatted!),
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (fineFormatted != null) ...[
              const SizedBox(height: 4),
              Text(
                strings.fineGoldPreview(fineFormatted!),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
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

String _purityLabel(AppLocalizations strings, int purityPpt) {
  return switch (purityPpt) {
    916 => strings.purity22k,
    750 => strings.purity18k,
    999 => strings.purity24k,
    _ => strings.purityOtherPpt(purityPpt),
  };
}
