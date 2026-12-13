import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/weight_engine.dart' as engine;
import '../../data/models.dart';
import '../../data/language_choice.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_card.dart';
import '../../widgets/motion.dart';
import '../../widgets/settlement_labels.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/theme_toggle.dart';

/// A job's balance, explanation, dispute help, and two-party settlement
/// (task K5).
///
/// Look (P2.3d): a hero result card first, with the excess as the big
/// number and an animated gauge of loss against the allowance, then the
/// balance table, the AI explanation and the settle options.
/// Until a return has been agreed by both, the screen shows a calm
/// "Nothing returned yet" card instead: no verdict, no gauge, no AI text,
/// no dispute help and no settle options, because without a return every
/// gram issued would look like "excess".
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

  /// The language on screen (picked, else profile, else device), so the
  /// AI explains in the language the person is reading.
  String _currentLanguage() => aiLanguage(ref);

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
      await ref
          .read(ledgerRepositoryProvider)
          .settle(
            widget.jobId,
            choice,
            amountPaise: amountPaise,
            note: _noteController.text.trim(),
          );
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      showSuccessTick(context);
      _showSnackBar(strings.settlementProposedMessage);
      _noteController.clear();
      _rateController.clear();
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      final reason = error is StateError ? error.message : error.toString();
      setState(() {
        _submitError = AppLocalizations.of(context)
            .settlementSubmitFailed(reason);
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
      showSuccessTick(context);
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
      appBar: AppBar(
        title: Text(strings.reconcileScreenTitle),
        actions: const [ThemeToggleButton()],
      ),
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
        .where(
          (e) =>
              e.kind != EntryKind.settlement && e.status == EntryStatus.pending,
        )
        .length;
    final latestSettlement = data.entries
        .where((e) => e.kind == EntryKind.settlement)
        .lastOrNull;
    // Nothing can be reconciled until a return is agreed by both sides.
    final hasAgreedReturn = balance.returnedFineMg > 0;
    final canProposeSettlement =
        hasAgreedReturn &&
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
              if (hasAgreedReturn)
                FadeSlideIn(child: _ResultHero(balance: balance))
              else
                _NothingReturnedCard(balance: balance),
              if (pendingCount > 0) ...[
                const SizedBox(height: 12),
                _PendingNoticeBanner(count: pendingCount),
              ],
              if (hasAgreedReturn) ...[
                const SizedBox(height: 16),
                FadeSlideIn(
                  index: 1,
                  child: _BalanceBreakdownCard(balance: balance),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  index: 2,
                  child: _ExplanationCard(future: _explanationFuture),
                ),
                const SizedBox(height: 16),
                if (_disputeHelpFuture == null)
                  SecondaryButton(
                    icon: Icons.support_agent_outlined,
                    label: strings.helpUsSettleButton,
                    onPressed: () => _askDisputeHelp(data.language),
                  )
                else
                  _DisputeHelpCard(
                    future: _disputeHelpFuture!,
                    onRetry: () => _askDisputeHelp(data.language),
                  ),
              ],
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
    final previewDeductionPaise =
        isDeductLabour && ratePaise != null && ratePaise > 0
        ? engine.valuePaise(balance.excessMg, ratePaise)
        : null;

    return AppCard(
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
                label: settlementChoiceLabel(strings, choices[i]),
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
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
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
            GoldButton(
              icon: Icons.handshake_outlined,
              label: strings.proposeSettlementButton,
              busy: _submitting,
              onPressed: () => _proposeSettlement(balance),
            ),
          ],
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

/// The result, first and large. Over the allowance: amber, the excess in
/// the job's purity as the big number. Within: green, 0.000 g. Returns
/// bigger than the issue: red "check entries", no number. Every number
/// comes from the balance through the weight engine.
class _ResultHero extends StatelessWidget {
  const _ResultHero({required this.balance});

  final JobBalance balance;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final purityLabel = _shortPurityLabel(strings, balance.purityPpt);
    final wastageText = '${_formatWastageBp(balance.wastageBp)}%';
    final excessInPurity = engine.formatMg(
      engine.fineToGrossMg(balance.excessMg, balance.purityPpt),
    );

    final (Color bg, Color fg, Color accent, IconData icon) = balance.looksWrong
        ? (
            status.flagged.container,
            status.flagged.onContainer,
            status.flagged.foreground,
            Icons.error_outline,
          )
        : balance.withinAllowance
        ? (
            status.agreed.container,
            status.agreed.onContainer,
            status.agreed.foreground,
            Icons.check_circle_outline,
          )
        : (
            status.pending.container,
            status.pending.onContainer,
            status.pending.foreground,
            Icons.warning_amber_rounded,
          );

    final String title;
    final String subtitle;
    if (balance.looksWrong) {
      title = strings.verdictLooksWrongTitle;
      subtitle = strings.verdictLooksWrongSubtitle;
    } else if (balance.withinAllowance) {
      title = strings.verdictWithinAllowanceTitle;
      subtitle = strings.verdictWithinAllowanceSubtitle;
    } else {
      title = strings.verdictOverAllowanceTitle;
      subtitle = strings.verdictExcessSubtitle(
        engine.formatMg(balance.excessMg),
        wastageText,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      // Drawn on top of the content: behind it, the coloured band would
      // cover the border at the rounded top corners.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Coloured band with the verdict.
          Container(
            color: bg,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: fg, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!balance.looksWrong) ...[
                  Semantics(
                    container: true,
                    label: strings.verdictExcessTitle(
                      excessInPurity,
                      purityLabel,
                    ),
                    excludeSemantics: true,
                    child: _BigWeight(text: excessInPurity, color: accent),
                  ),
                  Text(
                    strings.heroExcessCaption(purityLabel),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(subtitle, style: theme.textTheme.bodyMedium),
                if (!balance.looksWrong) ...[
                  const SizedBox(height: 18),
                  _WastageGauge(balance: balance),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A weight such as "0.250 g" with the number large and the unit small.
/// [text] comes from `formatMg`; this only splits off the unit to style it.
class _BigWeight extends StatelessWidget {
  const _BigWeight({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const unit = ' g';
    final number = text.endsWith(unit)
        ? text.substring(0, text.length - unit.length)
        : text;
    final hasUnit = number != text;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            number,
            style: theme.textTheme.displayMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          if (hasUnit)
            Text(
              unit,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}

/// A bar from no loss to twice the allowance, with the allowance marked in
/// the middle. The filled part grows in (under 400 ms; instantly when the
/// device asks for reduced motion). Up to the mark it is gold; past it, red.
/// How full it is comes from `engine.wastageGaugePermille`.
class _WastageGauge extends StatelessWidget {
  const _WastageGauge({required this.balance});

  final JobBalance balance;

  static const animationDuration = Duration(milliseconds: 380);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = StatusColors.of(context);
    final permille = engine.wastageGaugePermille(
      balance.lossMg,
      balance.allowanceMg,
    );
    final lossText = strings.gaugeLossValue(engine.formatMg(balance.lossMg));
    final allowanceText = strings.gaugeAllowanceValue(
      engine.formatMg(balance.allowanceMg),
    );
    final over = !balance.withinAllowance;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      container: true,
      label: '${strings.gaugeTitle}: $lossText, $allowanceText',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                strings.gaugeTitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                lossText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: over
                      ? status.flagged.foreground
                      : status.agreed.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 16,
            child: TweenAnimationBuilder<double>(
              key: const ValueKey('wastage-gauge'),
              tween: Tween(begin: 0, end: permille / 1000),
              duration: reduceMotion ? Duration.zero : animationDuration,
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => CustomPaint(
                painter: _GaugePainter(
                  value: value,
                  track: scheme.surfaceContainerHighest,
                  within: scheme.primary,
                  over: status.flagged.foreground,
                  marker: scheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // The allowance label, centred under the middle mark.
          Align(
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.arrow_drop_up,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
                Flexible(
                  child: Text(
                    allowanceText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 14,
                      color: scheme.onSurfaceVariant,
                    ),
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

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.value,
    required this.track,
    required this.within,
    required this.over,
    required this.marker,
  });

  /// 0 to 1; 0.5 is the allowance.
  final double value;
  final Color track;
  final Color within;
  final Color over;
  final Color marker;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final whole = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(whole, Paint()..color = track);

    canvas.save();
    canvas.clipRRect(whole);
    final middle = size.width / 2;
    final end = size.width * value.clamp(0.0, 1.0);
    canvas.drawRect(
      Rect.fromLTRB(0, 0, end < middle ? end : middle, size.height),
      Paint()..color = within,
    );
    if (end > middle) {
      canvas.drawRect(
        Rect.fromLTRB(middle, 0, end, size.height),
        Paint()..color = over,
      );
    }
    canvas.restore();

    // The allowance mark.
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(middle, size.height / 2),
        width: 3,
        height: size.height + 6,
      ),
      Paint()..color = marker,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value ||
      old.track != track ||
      old.within != within ||
      old.over != over ||
      old.marker != marker;
}

/// Shown until a return is agreed by both: a calm card, no verdict.
/// With an agreed issue it says how much went out; with nothing agreed at
/// all it asks to confirm entries on the timeline.
class _NothingReturnedCard extends StatelessWidget {
  const _NothingReturnedCard({required this.balance});

  final JobBalance balance;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final nothingAgreed = balance.issuedFineMg == 0;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              nothingAgreed
                  ? Icons.hourglass_empty
                  : Icons.inventory_2_outlined,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nothingAgreed
                      ? strings.verdictNoAgreedEntriesTitle
                      : strings.nothingReturnedTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  nothingAgreed
                      ? strings.verdictNoAgreedEntriesSubtitle
                      : strings.nothingReturnedSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (!nothingAgreed) ...[
                  const SizedBox(height: 12),
                  Text(
                    strings.nothingReturnedIssued(
                      engine.formatMg(
                        engine.fineToGrossMg(
                          balance.issuedFineMg,
                          balance.purityPpt,
                        ),
                      ),
                      _shortPurityLabel(strings, balance.purityPpt),
                    ),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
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
          Icon(
            Icons.info_outline,
            size: 20,
            color: scheme.onSecondaryContainer,
          ),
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

    return AppCard(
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
            purityText: _formatSignedGrossMg(balance.lossMg, balance.purityPpt),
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
      color: highlight ? StatusColors.of(context).pending.foreground : null,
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

    // A gold edge marks the AI's words apart from the ledger's numbers.
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            scheme.primary.withValues(alpha: 0.14),
            scheme.surfaceContainerLow,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    size: 18,
                    color: scheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 10),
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
                return Text(snapshot.data!, style: theme.textTheme.bodyMedium);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DisputeHelpCard extends StatelessWidget {
  const _DisputeHelpCard({required this.future, required this.onRetry});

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
                        child: Text(
                          '• $pos',
                          style: theme.textTheme.bodyMedium,
                        ),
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
                              disputeOptionLabel(strings, opt.option),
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

    return AppCard(
      highlighted: entry.waitingForMe,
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
              entryNoteText(strings, entry),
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
                  child: SecondaryButton(
                    icon: Icons.flag_outlined,
                    label: strings.flagButton,
                    destructive: true,
                    dense: true,
                    onPressed: busy ? null : onFlag,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GoldButton(
                    icon: Icons.check,
                    label: strings.confirmButton,
                    busy: busy,
                    dense: true,
                    onPressed: onConfirm,
                  ),
                ),
              ],
            ),
          ],
        ],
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
    final label = switch ((entry.jewellerConfirmed, entry.karigarConfirmed)) {
      (false, false) => strings.statusWaitingForBoth,
      (true, false) => strings.statusWaitingForKarigar,
      (false, true) => strings.statusWaitingForJeweller,
      (true, true) => strings.statusBothAgreed,
    };
    return StatusChip(label: label, kind: StatusKind.pending);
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
  final trimmed = frac
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0$'), '');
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
