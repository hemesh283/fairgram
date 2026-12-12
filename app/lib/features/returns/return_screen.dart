import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/weight_engine.dart' as engine;
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_card.dart';
import '../../widgets/form_parts.dart';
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
      await ref
          .read(ledgerRepositoryProvider)
          .addReturn(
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
    final canPreviewFine =
        grossMg != null && grossMg > 0 && stoneMg != null && stoneMg <= grossMg;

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
                FormSection(
                  title: strings.formSectionReturnKind,
                  icon: Icons.assignment_return_outlined,
                  children: [
                    FieldLabel(strings.returnKindLabel),
                    ChoiceTiles<EntryKind>(
                      expand: true,
                      options: [
                        (
                          value: EntryKind.returnPiece,
                          label: strings.returnPiecesOption,
                          icon: Icons.diamond_outlined,
                        ),
                        (
                          value: EntryKind.returnScrap,
                          label: strings.returnScrapOption,
                          icon: Icons.grain,
                        ),
                      ],
                      selected: _kind,
                      enabled: !_submitting,
                      onChanged: (kind) => setState(() => _kind = kind),
                    ),
                    FieldLabel(strings.purityLabel),
                    ChoiceTiles<int>(
                      options: [
                        for (final ppt in purityOptions)
                          (
                            value: ppt,
                            label: _purityLabel(strings, ppt),
                            icon: null,
                          ),
                      ],
                      selected: _purityPpt,
                      enabled: !_submitting,
                      onChanged: (ppt) => setState(() => _purityPpt = ppt),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FormSection(
                  title: strings.formSectionWeight,
                  icon: Icons.scale_outlined,
                  children: [
                    TextFormField(
                      controller: _goldWeightController,
                      enabled: !_submitting,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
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
                        if (parsed <= 0) {
                          return strings.goldWeightMustBePositive;
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: _stoneWeightController,
                      enabled: !_submitting,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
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
                        if (parsedStone == null) {
                          return strings.stoneWeightInvalid;
                        }
                        final parsedGross = engine.parseGramsToMg(
                          _goldWeightController.text,
                        );
                        if (parsedGross != null && parsedStone > parsedGross) {
                          return strings.stoneWeightExceedsGold;
                        }
                        return null;
                      },
                    ),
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
                    if (grossMg != null && grossMg > 0)
                      WeightPreviewCard(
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
                ),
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
                GoldButton(
                  icon: Icons.check_circle_outline,
                  label: strings.saveReturnButton,
                  busy: _submitting,
                  onPressed: _submit,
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

    return AppCard(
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
