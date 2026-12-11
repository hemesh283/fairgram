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

/// New job: pick a karigar, enter job details, purity, wastage, dates, and
/// issue gold weight (task K2).
class NewJobScreen extends ConsumerStatefulWidget {
  const NewJobScreen({super.key});

  @override
  ConsumerState<NewJobScreen> createState() => _NewJobScreenState();
}

class _NewJobScreenState extends ConsumerState<NewJobScreen> {
  static final RegExp _wastagePattern = RegExp(r'^(\d{1,3})(?:[.,](\d{1,2}))?$');

  late Future<List<KarigarOption>> _karigarsFuture;
  final _formKey = GlobalKey<FormState>();

  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _wastageController = TextEditingController();
  final _goldWeightController = TextEditingController();
  final _stoneWeightController = TextEditingController();

  KarigarOption? _selectedKarigar;
  bool _initializedKarigar = false;
  int _purityPpt = 916;
  DateTime? _dueDate;
  DateTime? _occasionDate;
  bool _submitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _karigarsFuture = ref.read(jobsRepositoryProvider).myKarigars();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
    _wastageController.dispose();
    _goldWeightController.dispose();
    _stoneWeightController.dispose();
    super.dispose();
  }

  void _reloadKarigars() {
    setState(() {
      _initializedKarigar = false;
      _karigarsFuture = ref.read(jobsRepositoryProvider).myKarigars();
    });
  }

  void _ensureInitialKarigar(List<KarigarOption> karigars) {
    if (_initializedKarigar || karigars.isEmpty) return;
    _initializedKarigar = true;
    _selectedKarigar = karigars.first;
    _wastageController.text = _formatWastageBp(karigars.first.defaultWastageBp);
  }

  void _onKarigarChanged(KarigarOption? option) {
    if (option == null) return;
    setState(() {
      _selectedKarigar = option;
      _wastageController.text = _formatWastageBp(option.defaultWastageBp);
    });
  }

  int? _parseWastagePercentToBp(String input) {
    var text = input.trim();
    if (text.endsWith('%')) {
      text = text.substring(0, text.length - 1).trimRight();
    }
    final match = _wastagePattern.firstMatch(text);
    if (match == null) return null;

    final whole = int.parse(match.group(1)!);
    final hundredths = int.parse((match.group(2) ?? '').padRight(2, '0'));
    final bp = whole * 100 + hundredths;
    if (bp < 0 || bp > 10000) return null;
    return bp;
  }

  String _formatWastageBp(int bp) {
    final whole = bp ~/ 100;
    final frac = bp % 100;
    if (frac == 0) return '$whole';
    final trimmed = frac.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '');
    return '$whole.$trimmed';
  }

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime?> onPicked,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => onPicked(picked));
    }
  }

  Future<void> _submit() async {
    setState(() => _submitError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final karigar = _selectedKarigar;
    final wastageBp = _parseWastagePercentToBp(_wastageController.text);
    final grossMg = engine.parseGramsToMg(_goldWeightController.text);
    final stoneText = _stoneWeightController.text.trim();
    final stoneMg = stoneText.isEmpty ? 0 : engine.parseGramsToMg(stoneText);

    if (karigar == null ||
        wastageBp == null ||
        grossMg == null ||
        grossMg <= 0 ||
        stoneMg == null ||
        stoneMg > grossMg) {
      return;
    }

    setState(() => _submitting = true);
    try {
      final jobId = await ref.read(jobsRepositoryProvider).createJobWithIssue(
            NewJob(
              relationshipId: karigar.relationshipId,
              code: _codeController.text.trim(),
              description: _descriptionController.text.trim(),
              purityPpt: _purityPpt,
              wastageBp: wastageBp,
              dueDate: _dueDate,
              occasionDate: _occasionDate,
            ),
            grossMg: grossMg,
            stoneMg: stoneMg,
          );
      if (!mounted) return;
      if (context.canPop()) {
        context.pop(jobId);
      } else {
        context.go(AppRoutes.jewellerHome);
      }
    } catch (error) {
      if (!mounted) return;
      final reason = error is StateError ? error.message : error.toString();
      setState(() {
        _submitError = AppLocalizations.of(context).createJobFailed(reason);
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
        title: Text(strings.newJob),
        actions: const [ThemeToggleButton()],
      ),
      body: FutureBuilder<List<KarigarOption>>(
        future: _karigarsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData &&
              !snapshot.hasError) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _ErrorState(
              message: strings.couldNotLoadKarigars,
              retryLabel: strings.retry,
              onRetry: _reloadKarigars,
            );
          }

          final karigars = snapshot.data ?? const <KarigarOption>[];
          if (karigars.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  strings.noKarigarsYet,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            );
          }

          _ensureInitialKarigar(karigars);
          return _buildForm(context, strings, karigars);
        },
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    AppLocalizations strings,
    List<KarigarOption> karigars,
  ) {
    final theme = Theme.of(context);
    final grossMg = engine.parseGramsToMg(_goldWeightController.text);
    final stoneText = _stoneWeightController.text.trim();
    final stoneMg = stoneText.isEmpty ? 0 : engine.parseGramsToMg(stoneText);
    final canPreviewFine = grossMg != null &&
        grossMg > 0 &&
        stoneMg != null &&
        stoneMg <= grossMg;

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
                DropdownButtonFormField<KarigarOption>(
                  initialValue: _selectedKarigar,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: strings.karigarLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final k in karigars)
                      DropdownMenuItem(
                        value: k,
                        child: Text(k.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _submitting ? null : _onKarigarChanged,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _codeController,
                  enabled: !_submitting,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.jobCodeLabel,
                    hintText: strings.jobCodeHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final trimmed = (value ?? '').trim();
                    if (trimmed.isEmpty) return strings.jobCodeRequired;
                    if (trimmed.length > 20) return strings.jobCodeTooLong;
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  enabled: !_submitting,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.jobDescriptionLabel,
                    hintText: strings.jobDescriptionHint,
                    border: const OutlineInputBorder(),
                  ),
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
                    for (final option in [
                      (ppt: 916, label: strings.purity22k),
                      (ppt: 750, label: strings.purity18k),
                      (ppt: 999, label: strings.purity24k),
                    ])
                      ChoiceChip(
                        label: Text(option.label),
                        selected: _purityPpt == option.ppt,
                        onSelected: _submitting
                            ? null
                            : (selected) {
                                if (selected) {
                                  setState(() => _purityPpt = option.ppt);
                                }
                              },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _wastageController,
                  enabled: !_submitting,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.wastagePercentLabel,
                    hintText: strings.wastagePercentHint,
                    suffixText: '%',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_parseWastagePercentToBp(value ?? '') == null) {
                      return strings.wastagePercentInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _DatePickerField(
                  label: strings.dueDateFieldLabel,
                  value: _dueDate,
                  notSetText: strings.dateNotSet,
                  clearTooltip: strings.clearDateTooltip,
                  localeName: strings.localeName,
                  enabled: !_submitting,
                  onTap: () => _pickDate(
                    current: _dueDate,
                    onPicked: (date) => _dueDate = date,
                  ),
                  onClear: _dueDate == null
                      ? null
                      : () => setState(() => _dueDate = null),
                ),
                const SizedBox(height: 16),
                _DatePickerField(
                  label: strings.occasionDateFieldLabel,
                  value: _occasionDate,
                  notSetText: strings.dateNotSet,
                  clearTooltip: strings.clearDateTooltip,
                  localeName: strings.localeName,
                  enabled: !_submitting,
                  onTap: () => _pickDate(
                    current: _occasionDate,
                    onPicked: (date) => _occasionDate = date,
                  ),
                  onClear: _occasionDate == null
                      ? null
                      : () => setState(() => _occasionDate = null),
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
                  textInputAction: TextInputAction.done,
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
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _submitError!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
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
                  label: Text(strings.issueGoldButton),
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

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.value,
    required this.notSetText,
    required this.clearTooltip,
    required this.localeName,
    required this.enabled,
    required this.onTap,
    required this.onClear,
  });

  final String label;
  final DateTime? value;
  final String notSetText;
  final String clearTooltip;
  final String localeName;
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted =
        value == null ? notSetText : DateFormat.yMMMd(localeName).format(value!);

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.event_outlined),
          suffixIcon: onClear == null
              ? null
              : IconButton(
                  tooltip: clearTooltip,
                  onPressed: enabled ? onClear : null,
                  icon: const Icon(Icons.clear),
                ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minTouchTarget - 24),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              formatted,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: value == null
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.onSurface,
              ),
            ),
          ),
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
