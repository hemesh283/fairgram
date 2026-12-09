import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/weight_engine.dart' as engine;
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// A job's balance, explanation, dispute help, and two-party settlement
/// (task K5).
class ReconcileScreen extends ConsumerStatefulWidget {
  const ReconcileScreen({super.key, required this.jobId});

  /// The job this screen is about, from the `/job/:id/reconcile` address.
  final String jobId;

  @override
  ConsumerState<ReconcileScreen> createState() => _ReconcileScreenState();
}

class _ReconcileScreenState extends ConsumerState<ReconcileScreen> {
  static final RegExp _ratePattern = RegExp(r'^(\d{1,7})(?:[.,](\d{1,2}))?$');

  late Future<_ReconcileData> _dataFuture;
  Future<String>? _explanationFuture;
  Future<DisputeHelp>? _disputeHelpFuture;

  final _formKey = GlobalKey<FormState>();
  final _rateController = TextEditingController();
  final _noteController = TextEditingController();

  SettlementChoice? _selectedChoice;
  int? _lastExcessMg;
  bool _submitting = false;
  bool _busySettlementAction = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  @override
  void dispose() {
    _rateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _currentLanguage() =>
      ref.read(authRepositoryProvider).currentProfile?.language ?? 'en';

  Future<_ReconcileData> _loadData() async {
    final ledger = ref.read(ledgerRepositoryProvider);
    final language = _currentLanguage();

    final (balance, entries, job) = await (
      ledger.balance(widget.jobId),
      ledger.timeline(widget.jobId),
      _findJobSummary(),
    ).wait;

    _explanationFuture = ref
        .read(aiRepositoryProvider)
        .explainBalance(widget.jobId, language);

    return _ReconcileData(
      job: job,
      balance: balance,
      entries: entries,
      language: language,
    );
  }

  Future<JobSummary?> _findJobSummary() async {
    try {
      final jobs = await ref.read(jobsRepositoryProvider).myJobs();
      for (final job in jobs) {
        if (job.id == widget.jobId) return job;
      }
    } catch (_) {
      // Summary header is optional; balance and entries still load.
    }
    return null;
  }

  Future<void> _refresh() async {
    final future = _loadData();
    setState(() {
      _dataFuture = future;
      if (_disputeHelpFuture != null) {
        _disputeHelpFuture = ref
            .read(aiRepositoryProvider)
            .disputeHelp(widget.jobId, _currentLanguage());
      }
    });
    try {
      await future;
    } catch (_) {
      // Errors are rendered by FutureBuilder.
    }
  }

  void _syncDefaultChoice(JobBalance balance) {
    final available = _availableChoices(balance);
    if (_lastExcessMg != balance.excessMg ||
        _selectedChoice == null ||
        !available.contains(_selectedChoice)) {
      _lastExcessMg = balance.excessMg;
      _selectedChoice = available.first;
    }
  }

  List<SettlementChoice> _availableChoices(JobBalance balance) {
    if (balance.excessMg > 0 || balance.looksWrong) {
      return const [
        SettlementChoice.karigarReturnsGold,
        SettlementChoice.deductFromLabour,
        SettlementChoice.acceptWithReason,
      ];
    }
    return const [SettlementChoice.noExcess];
  }

  int? _parseRupeesToPaise(String input) {
    final match = _ratePattern.firstMatch(input.trim());
    if (match == null) return null;
    final rupees = int.parse(match.group(1)!);
    final paise = int.parse((match.group(2) ?? '').padRight(2, '0'));
    return rupees * 100 + paise;
  }

  void _askDisputeHelp(String language) {
    setState(() {
      _disputeHelpFuture = ref
          .read(aiRepositoryProvider)
          .disputeHelp(widget.jobId, language);
    });
  }

  Future<void> _proposeSettlement(JobBalance balance) async {
    setState(() => _submitError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final choice = _selectedChoice ?? _availableChoices(balance).first;
    var amountPaise = 0;
    if (choice == SettlementChoice.deductFromLabour) {
      final ratePaise = _parseRupeesToPaise(_rateController.text);
      if (ratePaise == null || ratePaise <= 0) return;
      amountPaise = engine.valuePaise(balance.excessMg, ratePaise);
    }

    setState(() => _submitting = true);
    try {
      await ref.read(ledgerRepositoryProvider).settle(
            widget.jobId,
            choice,
            amountPaise: amountPaise,
            note: _noteController.text.trim(),
          );
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      _showSnackBar(strings.settlementProposedMessage);
      _noteController.clear();
      _rateController.clear();
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      final reason = error is StateError ? error.message : error.toString();
      setState(() {
        _submitError =
            AppLocalizations.of(context).settlementSubmitFailed(reason);
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _confirmSettlement(LedgerEntryView entry) async {
    if (_busySettlementAction) return;
    final strings = AppLocalizations.of(context);
    setState(() => _busySettlementAction = true);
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
        setState(() => _busySettlementAction = false);
      }
    }
  }

  Future<void> _flagSettlement(LedgerEntryView entry) async {
    if (_busySettlementAction) return;
    final comment = await showDialog<String>(
      context: context,
      builder: (context) => const _FlagCommentDialog(),
    );
    if (comment == null || !mounted) return;

    final strings = AppLocalizations.of(context);
    setState(() => _busySettlementAction = true);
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
        setState(() => _busySettlementAction = false);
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

    return Scaffold(
      appBar: AppBar(title: Text(strings.reconcileScreenTitle)),
      body: FutureBuilder<_ReconcileData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData &&
              !snapshot.hasError) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return _ErrorView(
              message: strings.couldNotLoadBalance,
              retryLabel: strings.retry,
              onRetry: _refresh,
            );
          }

          final data = snapshot.data!;
          _syncDefaultChoice(data.balance);
          return _buildContent(context, strings, data);
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations strings,
    _ReconcileData data,
  ) {
    final balance = data.balance;
    final pendingCount = data.entries
        .where((e) =>
            e.kind != EntryKind.settlement &&
            e.status == EntryStatus.pending)
        .length;
    final latestSettlement = data.entries
        .where((e) => e.kind == EntryKind.settlement)
        .lastOrNull;
    final hasAgreedWeights =
        balance.issuedFineMg > 0 || balance.returnedFineMg > 0;
    final canProposeSettlement = hasAgreedWeights &&
        (latestSettlement == null ||
            latestSettlement.status == EntryStatus.flagged);

    return RefreshIndicator(
      onRefresh: _refresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (data.job != null) ...[
                _JobHeaderChip(job: data.job!),
                const SizedBox(height: 12),
              ],
              _VerdictBanner(balance: balance),
              if (pendingCount > 0) ...[
                const SizedBox(height: 12),
                _PendingNoticeBanner(count: pendingCount),
              ],
              const SizedBox(height: 16),
              _BalanceBreakdownCard(balance: balance),
              const SizedBox(height: 16),
              _ExplanationCard(future: _explanationFuture),
              const SizedBox(height: 16),
              if (_disputeHelpFuture == null)
                OutlinedButton.icon(
                  onPressed: () => _askDisputeHelp(data.language),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(minTouchTarget, minTouchTarget),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.support_agent_outlined, size: 22),
                  label: Text(strings.helpUsSettleButton),
                )
              else
                _DisputeHelpCard(
                  future: _disputeHelpFuture!,
                  onRetry: () => _askDisputeHelp(data.language),
                ),
              if (latestSettlement != null) ...[
                const SizedBox(height: 16),
                _SettlementStatusCard(
                  entry: latestSettlement,
                  busy: _busySettlementAction,
                  onConfirm: () => _confirmSettlement(latestSettlement),
                  onFlag: () => _flagSettlement(latestSettlement),
                ),
              ],
              if (canProposeSettlement) ...[
                const SizedBox(height: 16),
                _buildSettlementForm(context, strings, balance),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettlementForm(
    BuildContext context,
    AppLocalizations strings,
    JobBalance balance,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final choices = _availableChoices(balance);
    final choice = _selectedChoice ?? choices.first;
    final requiresReason = choice == SettlementChoice.acceptWithReason;
    final isDeductLabour = choice == SettlementChoice.deductFromLabour;

    final ratePaise = isDeductLabour
        ? _parseRupeesToPaise(_rateController.text)
        : null;
    final previewDeductionPaise = isDeductLabour &&
            ratePaise != null &&
            ratePaise > 0
        ? engine.valuePaise(balance.excessMg, ratePaise)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.settlementSectionTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < choices.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _SettlementChoiceTile(
                  label: _choiceLabel(strings, choices[i]),
                  selected: choice == choices[i],
                  enabled: !_submitting,
                  onTap: () => setState(() {
                    _selectedChoice = choices[i];
                    _submitError = null;
                  }),
                ),
              ],
              if (isDeductLabour) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _rateController,
                  enabled: !_submitting,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: strings.goldRatePerGramLabel,
                    hintText: strings.goldRatePerGramHint,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final parsed = _parseRupeesToPaise(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return strings.goldRateInvalid;
                    }
                    return null;
                  },
                ),
                if (previewDeductionPaise != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      strings.deductionAmountPreview(
                        _formatPaise(previewDeductionPaise),
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                enabled: !_submitting,
                maxLines: 2,
                minLines: 1,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: requiresReason
                      ? strings.settlementReasonRequiredLabel
                      : strings.settlementNoteLabel,
                  hintText: strings.settlementNoteHint,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (requiresReason && (value == null || value.trim().isEmpty)) {
                    return strings.settlementReasonRequiredError;
                  }
                  return null;
                },
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 14),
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
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _submitting ? null : () => _proposeSettlement(balance),
                icon: _submitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.handshake_outlined),
                label: Text(strings.proposeSettlementButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReconcileData {
  const _ReconcileData({
    required this.job,
    required this.balance,
    required this.entries,
    required this.language,
  });

  final JobSummary? job;
  final JobBalance balance;
  final List<LedgerEntryView> entries;
  final String language;
}

class _JobHeaderChip extends StatelessWidget {
  const _JobHeaderChip({required this.job});

  final JobSummary job;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final purity = _shortPurityLabel(strings, job.purityPpt);
    final wastage = strings.wastageSummary(_formatWastageBp(job.wastageBp));

    return Card(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              job.description.isNotEmpty
                  ? '${job.code} · ${job.description}'
                  : job.code,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${job.counterpartName} · $purity · $wastage',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerdictBanner extends StatelessWidget {
  const _VerdictBanner({required this.balance});

  final JobBalance balance;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    late final Color bg;
    late final Color fg;
    late final Color border;
    late final IconData icon;
    late final String title;
    late final String subtitle;

    if (balance.issuedFineMg == 0 && balance.returnedFineMg == 0) {
      bg = scheme.surfaceContainerHighest;
      fg = scheme.onSurface;
      border = scheme.outlineVariant;
      icon = Icons.hourglass_empty;
      title = strings.verdictNoAgreedEntriesTitle;
      subtitle = strings.verdictNoAgreedEntriesSubtitle;
    } else if (balance.looksWrong) {
      bg = scheme.errorContainer;
      fg = scheme.onErrorContainer;
      border = scheme.error;
      icon = Icons.error_outline;
      title = strings.verdictLooksWrongTitle;
      subtitle = strings.verdictLooksWrongSubtitle;
    } else if (balance.withinAllowance) {
      bg = const Color(0xFFE8F5E9);
      fg = const Color(0xFF1B5E20);
      border = const Color(0xFFA5D6A7);
      icon = Icons.check_circle_outline;
      title = strings.verdictWithinAllowanceTitle;
      subtitle = strings.verdictWithinAllowanceSubtitle;
    } else {
      final excessInPurity = engine.formatMg(
        engine.fineToGrossMg(balance.excessMg, balance.purityPpt),
      );
      final purityLabel = _shortPurityLabel(strings, balance.purityPpt);
      final fineWeight = engine.formatMg(balance.excessMg);
      final wastageText = '${_formatWastageBp(balance.wastageBp)}%';
      bg = const Color(0xFFFFF3E0);
      fg = const Color(0xFFE65100);
      border = const Color(0xFFFFCC80);
      icon = Icons.warning_amber_rounded;
      title = strings.verdictExcessTitle(excessInPurity, purityLabel);
      subtitle = strings.verdictExcessSubtitle(fineWeight, wastageText);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingNoticeBanner extends StatelessWidget {
  const _PendingNoticeBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              strings.pendingEntriesNotice(count),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSecondaryContainer,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceBreakdownCard extends StatelessWidget {
  const _BalanceBreakdownCard({required this.balance});

  final JobBalance balance;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final purityHeader = _shortPurityLabel(strings, balance.purityPpt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.balanceTableTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(flex: 3, child: SizedBox.shrink()),
                Expanded(
                  flex: 2,
                  child: Text(
                    strings.balanceFineColumn,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Text(
                    strings.balanceJobPurityColumn(purityHeader),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            _BalanceRow(
              label: strings.balanceIssuedLabel,
              fineText: engine.formatMg(balance.issuedFineMg),
              purityText: engine.formatMg(
                engine.fineToGrossMg(balance.issuedFineMg, balance.purityPpt),
              ),
            ),
            const SizedBox(height: 8),
            _BalanceRow(
              label: strings.balanceReturnedLabel,
              fineText: engine.formatMg(balance.returnedFineMg),
              purityText: engine.formatMg(
                engine.fineToGrossMg(balance.returnedFineMg, balance.purityPpt),
              ),
            ),
            const SizedBox(height: 8),
            _BalanceRow(
              label: strings.balanceLossLabel,
              fineText: engine.formatMg(balance.lossMg),
              purityText: _formatSignedGrossMg(
                balance.lossMg,
                balance.purityPpt,
              ),
            ),
            const SizedBox(height: 8),
            _BalanceRow(
              label: strings.balanceAllowanceLabel,
              fineText: engine.formatMg(balance.allowanceMg),
              purityText: engine.formatMg(
                engine.fineToGrossMg(balance.allowanceMg, balance.purityPpt),
              ),
            ),
            const Divider(height: 16),
            _BalanceRow(
              label: strings.balanceExcessLabel,
              fineText: engine.formatMg(balance.excessMg),
              purityText: engine.formatMg(
                engine.fineToGrossMg(balance.excessMg, balance.purityPpt),
              ),
              highlight: balance.excessMg > 0,
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceRow extends StatelessWidget {
  const _BalanceRow({
    required this.label,
    required this.fineText,
    required this.purityText,
    this.highlight = false,
  });

  final String label;
  final String fineText;
  final String purityText;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
      color: highlight ? const Color(0xFFE65100) : null,
      fontSize: 16,
    );

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              fontSize: 16,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(fineText, textAlign: TextAlign.end, style: valueStyle),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: Text(purityText, textAlign: TextAlign.end, style: valueStyle),
        ),
      ],
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({required this.future});

  final Future<String>? future;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.explanationCardTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FutureBuilder<String>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData &&
                    !snapshot.hasError) {
                  return const LinearProgressIndicator();
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return Text(
                    strings.explanationLoadFailed,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  );
                }
                return Text(
                  snapshot.data!,
                  style: theme.textTheme.bodyMedium,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DisputeHelpCard extends StatelessWidget {
  const _DisputeHelpCard({
    required this.future,
    required this.onRetry,
  });

  final Future<DisputeHelp> future;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.support_agent_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.helpUsSettleTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<DisputeHelp>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData &&
                    !snapshot.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.disputeHelpLoadFailed,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh),
                        label: Text(strings.retry),
                      ),
                    ],
                  );
                }

                final help = snapshot.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.disputePositionsLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final pos in help.positions) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $pos', style: theme.textTheme.bodyMedium),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      strings.disputeOptionsLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final opt in help.options) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt.option,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              opt.whenFair,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (help.note.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        help.note,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettlementStatusCard extends StatelessWidget {
  const _SettlementStatusCard({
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
    final isAgreed = entry.status == EntryStatus.agreed;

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
                Text(
                  isAgreed
                      ? strings.settlementAgreedTitle
                      : strings.settlementEntryTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _EntryStatusPill(entry: entry),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              entry.createdByName,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (entry.note != null && entry.note!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _formatSettlementNote(strings, entry.note!),
                style: theme.textTheme.bodyLarge,
              ),
            ],
            if (entry.amountPaise != null && entry.amountPaise! > 0) ...[
              const SizedBox(height: 6),
              Text(
                strings.settlementDeductionAmount(
                  _formatPaise(entry.amountPaise!),
                ),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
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
                child: Text(
                  strings.flaggedReasonLabel(entry.flagComment!),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
            if (entry.waitingForMe) ...[
              const SizedBox(height: 14),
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

class _EntryStatusPill extends StatelessWidget {
  const _EntryStatusPill({required this.entry});

  final LedgerEntryView entry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    late final String label;
    late final Color bg;
    late final Color fg;

    if (entry.status == EntryStatus.agreed) {
      label = strings.statusBothAgreed;
      bg = const Color(0xFFE8F5E9);
      fg = const Color(0xFF1B5E20);
    } else if (entry.status == EntryStatus.flagged) {
      label = strings.statusFlagged;
      bg = scheme.errorContainer;
      fg = scheme.onErrorContainer;
    } else {
      label = switch ((entry.jewellerConfirmed, entry.karigarConfirmed)) {
        (false, false) => strings.statusWaitingForBoth,
        (true, false) => strings.statusWaitingForKarigar,
        (false, true) => strings.statusWaitingForJeweller,
        (true, true) => strings.statusBothAgreed,
      };
      bg = const Color(0xFFFFF3E0);
      fg = const Color(0xFFE65100);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _SettlementChoiceTile extends StatelessWidget {
  const _SettlementChoiceTile({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 17,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? scheme.onPrimaryContainer : null,
                ),
              ),
            ),
          ],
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

String _shortPurityLabel(AppLocalizations strings, int purityPpt) {
  return switch (purityPpt) {
    916 => '22K',
    750 => '18K',
    999 => '24K',
    _ => strings.purityOtherPpt(purityPpt),
  };
}

String _formatWastageBp(int bp) {
  final whole = bp ~/ 100;
  final frac = bp % 100;
  if (frac == 0) return '$whole';
  final trimmed = frac.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '');
  return '$whole.$trimmed';
}

String _formatSignedGrossMg(int fineMg, int purityPpt) {
  if (fineMg < 0) {
    final absGross = engine.fineToGrossMg(-fineMg, purityPpt);
    return '-${engine.formatMg(absGross)}';
  }
  return engine.formatMg(engine.fineToGrossMg(fineMg, purityPpt));
}

String _formatPaise(int paise) {
  final sign = paise < 0 ? '-' : '';
  final abs = paise.abs();
  final rupees = abs ~/ 100;
  final rem = (abs % 100).toString().padLeft(2, '0');
  return '$sign₹$rupees.$rem';
}

String _choiceLabel(AppLocalizations strings, SettlementChoice choice) {
  return switch (choice) {
    SettlementChoice.karigarReturnsGold => strings.settlementChoiceReturnGold,
    SettlementChoice.deductFromLabour => strings.settlementChoiceDeductLabour,
    SettlementChoice.acceptWithReason => strings.settlementChoiceAcceptReason,
    SettlementChoice.noExcess => strings.settlementChoiceNoExcess,
  };
}

String _formatSettlementNote(AppLocalizations strings, String rawNote) {
  for (final choice in SettlementChoice.values) {
    final prefix = '${choice.name}: ';
    if (rawNote == choice.name) {
      return _choiceLabel(strings, choice);
    }
    if (rawNote.startsWith(prefix)) {
      final detail = rawNote.substring(prefix.length).trim();
      final label = _choiceLabel(strings, choice);
      return detail.isEmpty ? label : '$label: $detail';
    }
  }
  return rawNote;
}
