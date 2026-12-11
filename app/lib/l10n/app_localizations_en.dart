// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FairGram';

  @override
  String get loginTagline => 'One gold ledger for jeweller and karigar';

  @override
  String get tryAsJeweller => 'Try as Jeweller';

  @override
  String get tryAsKarigar => 'Try as Karigar';

  @override
  String get jewellerHomeTitle => 'Jeweller';

  @override
  String get karigarHomeTitle => 'Karigar';

  @override
  String get comingSoon => 'Jobs will appear here soon.';

  @override
  String get logOut => 'Log out';

  @override
  String get newJob => 'New job';

  @override
  String get noJobsYet => 'No jobs yet';

  @override
  String get noJobsSubtitle => 'Create a job to issue gold to a karigar.';

  @override
  String dueDateLabel(String date) {
    return 'Due $date';
  }

  @override
  String get jobStatusOpen => 'Open';

  @override
  String get jobStatusReturned => 'Returned';

  @override
  String get jobStatusSettled => 'Settled';

  @override
  String waitingBadge(int count) {
    return 'Waiting ($count)';
  }

  @override
  String get couldNotLoadJobs => 'Could not load jobs. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get couldNotLoadKarigars =>
      'Could not load karigars. Please try again.';

  @override
  String get noKarigarsYet => 'No karigars available.';

  @override
  String get karigarLabel => 'Karigar';

  @override
  String get jobCodeLabel => 'Job code';

  @override
  String get jobCodeHint => 'e.g. A-215';

  @override
  String get jobCodeRequired => 'Enter a job code.';

  @override
  String get jobCodeTooLong => 'Job code must be 20 characters or less.';

  @override
  String get jobDescriptionLabel => 'Description';

  @override
  String get jobDescriptionHint => 'e.g. Gold bangles';

  @override
  String get purityLabel => 'Purity';

  @override
  String get purity22k => '22K (916)';

  @override
  String get purity18k => '18K (750)';

  @override
  String get purity24k => '24K (999)';

  @override
  String get wastagePercentLabel => 'Agreed wastage (%)';

  @override
  String get wastagePercentHint => 'e.g. 3';

  @override
  String get wastagePercentInvalid =>
      'Enter wastage between 0% and 100% (up to 2 decimals).';

  @override
  String get dueDateFieldLabel => 'Due date (optional)';

  @override
  String get occasionDateFieldLabel => 'Occasion date (optional)';

  @override
  String get dateNotSet => 'Not set';

  @override
  String get clearDateTooltip => 'Clear date';

  @override
  String get goldWeightLabel => 'Gold weight (g)';

  @override
  String get goldWeightHint => 'e.g. 20.000';

  @override
  String get goldWeightInvalid =>
      'Enter a valid weight with up to 3 decimals (e.g. 20.000).';

  @override
  String get goldWeightMustBePositive => 'Gold weight must be greater than 0.';

  @override
  String get stoneWeightLabel => 'Stone weight (g, optional)';

  @override
  String get stoneWeightHint => 'e.g. 0.000';

  @override
  String get stoneWeightInvalid =>
      'Enter a valid stone weight with up to 3 decimals.';

  @override
  String get stoneWeightExceedsGold =>
      'Stone weight cannot exceed gold weight.';

  @override
  String enteredWeightPreview(String weight) {
    return 'Weight: $weight';
  }

  @override
  String stoneWeightPreview(String weight) {
    return 'Stones: $weight';
  }

  @override
  String fineGoldPreview(String weight) {
    return 'Fine gold: $weight';
  }

  @override
  String get issueGoldButton => 'Create job & issue gold';

  @override
  String createJobFailed(String reason) {
    return 'Could not create job: $reason';
  }

  @override
  String get couldNotLoadWaitingEntries =>
      'Could not load waiting entries. Please try again.';

  @override
  String get karigarAllCaughtUp => 'All caught up';

  @override
  String get karigarNoWaitingEntries =>
      'Nothing is waiting for your confirmation.';

  @override
  String jobEntryLabel(String jobCode, int entryNo) {
    return '$jobCode · Entry #$entryNo';
  }

  @override
  String get entryKindIssue => 'Gold issued';

  @override
  String get entryKindReturnPiece => 'Pieces returned';

  @override
  String get entryKindReturnScrap => 'Scrap returned';

  @override
  String get entryKindAdjustment => 'Adjustment';

  @override
  String get entryKindSettlement => 'Settlement';

  @override
  String get entryKindPayment => 'Payment';

  @override
  String purityOtherPpt(int ppt) {
    return '$ppt ppt';
  }

  @override
  String get listenButton => 'Listen';

  @override
  String get voiceReadyMessage => 'Voice summary ready.';

  @override
  String get listenPlayingButton => 'Playing · tap to stop';

  @override
  String get listenFailedMessage =>
      'Could not load voice summary. Please try again.';

  @override
  String get confirmButton => 'Confirm';

  @override
  String get flagButton => 'Something\'s wrong';

  @override
  String get flagDialogTitle => 'What\'s wrong?';

  @override
  String get flagCommentLabel => 'Explain what looks wrong';

  @override
  String get flagCommentHint => 'e.g. Scale showed 49.500 g';

  @override
  String get flagCommentRequired => 'Please write what is wrong.';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get sendFlagButton => 'Send flag';

  @override
  String get entryConfirmedMessage => 'Confirmed.';

  @override
  String get entryFlaggedMessage => 'Flagged for correction.';

  @override
  String get entryActionFailed =>
      'Could not save your decision. Please try again.';

  @override
  String get jobTimelineTitle => 'Job timeline';

  @override
  String get couldNotLoadTimeline =>
      'Could not load job timeline. Please try again.';

  @override
  String get noEntriesYet => 'No ledger entries yet';

  @override
  String get noEntriesSubtitle => 'Entries for this job will appear here.';

  @override
  String get recordVerified => 'Record verified';

  @override
  String get tamperWarningTitle => 'Record tampered';

  @override
  String tamperWarningMessage(String entries) {
    return 'Changed after saving: $entries';
  }

  @override
  String entryNumberLabel(int entryNo) {
    return 'Entry #$entryNo';
  }

  @override
  String wastageSummary(String percent) {
    return '$percent% wastage';
  }

  @override
  String get statusBothAgreed => '✓✓ Both agreed';

  @override
  String get statusWaitingForKarigar => 'Waiting for karigar';

  @override
  String get statusWaitingForJeweller => 'Waiting for jeweller';

  @override
  String get statusWaitingForBoth => 'Waiting for both';

  @override
  String get statusFlagged => '⚑ Flagged';

  @override
  String flaggedReasonLabel(String comment) {
    return 'Reason: $comment';
  }

  @override
  String get returnGoldButton => 'Return';

  @override
  String get reconcileButton => 'Reconcile';

  @override
  String get returnScreenTitle => 'Record return';

  @override
  String get couldNotLoadJob => 'Could not load job details. Please try again.';

  @override
  String get returnKindLabel => 'What is being returned?';

  @override
  String get returnPiecesOption => 'Pieces';

  @override
  String get returnScrapOption => 'Scrap';

  @override
  String get returnNoteLabel => 'Note (optional)';

  @override
  String get returnNoteHint => 'e.g. 2 bangles or filings';

  @override
  String get saveReturnButton => 'Record return';

  @override
  String get returnSavedMessage => 'Return recorded. Waiting for confirmation.';

  @override
  String saveReturnFailed(String reason) {
    return 'Could not record return: $reason';
  }

  @override
  String get reconcileScreenTitle => 'Reconcile';

  @override
  String get couldNotLoadBalance => 'Could not load balance. Please try again.';

  @override
  String get verdictNoAgreedEntriesTitle => 'No agreed entries yet';

  @override
  String get verdictNoAgreedEntriesSubtitle =>
      'Confirm entries on the timeline to calculate the balance.';

  @override
  String get verdictLooksWrongTitle =>
      'Check entries — more returned than issued';

  @override
  String get verdictLooksWrongSubtitle =>
      'Returned fine gold is more than issued fine gold.';

  @override
  String get verdictWithinAllowanceTitle => 'Within agreed wastage';

  @override
  String get verdictWithinAllowanceSubtitle =>
      'No excess gold loss beyond the agreed allowance.';

  @override
  String verdictExcessTitle(String weight, String purity) {
    return 'Excess loss: $weight ($purity)';
  }

  @override
  String verdictExcessSubtitle(String fineWeight, String wastage) {
    return '$fineWeight fine gold above the $wastage allowance';
  }

  @override
  String pendingEntriesNotice(int count) {
    return '$count pending entries are not counted until both sides confirm.';
  }

  @override
  String get balanceTableTitle => 'Agreed balance';

  @override
  String get balanceIssuedLabel => 'Issued';

  @override
  String get balanceReturnedLabel => 'Returned';

  @override
  String get balanceLossLabel => 'Actual loss';

  @override
  String get balanceAllowanceLabel => 'Agreed allowance';

  @override
  String get balanceExcessLabel => 'Excess';

  @override
  String get balanceFineColumn => 'Fine gold';

  @override
  String balanceJobPurityColumn(String purity) {
    return '$purity';
  }

  @override
  String get explanationCardTitle => 'Explanation';

  @override
  String get explanationLoadFailed => 'Could not load explanation right now.';

  @override
  String get helpUsSettleButton => 'Help us settle';

  @override
  String get helpUsSettleTitle => 'Help us settle';

  @override
  String get disputePositionsLabel => 'Both sides';

  @override
  String get disputeOptionsLabel => 'Fair options';

  @override
  String get disputeHelpLoadFailed =>
      'Could not load settlement help. Please try again.';

  @override
  String get settlementSectionTitle => 'Settlement';

  @override
  String get settlementChoiceReturnGold => 'Karigar returns extra gold';

  @override
  String get settlementChoiceDeductLabour => 'Deduct value from labour';

  @override
  String get settlementChoiceAcceptReason => 'Accept excess with reason';

  @override
  String get settlementChoiceNoExcess => 'Settle with no excess';

  @override
  String get goldRatePerGramLabel => 'Fine gold rate (₹ / g)';

  @override
  String get goldRatePerGramHint => 'e.g. 8000';

  @override
  String get goldRateInvalid => 'Enter a valid gold rate greater than 0.';

  @override
  String deductionAmountPreview(String amount) {
    return 'Deduction amount: $amount';
  }

  @override
  String get settlementNoteLabel => 'Reason or note (optional)';

  @override
  String get settlementReasonRequiredLabel => 'Reason (required)';

  @override
  String get settlementNoteHint => 'e.g. Heavy filigree needed extra filing';

  @override
  String get settlementReasonRequiredError =>
      'Please write a reason for accepting the excess.';

  @override
  String get proposeSettlementButton => 'Propose settlement';

  @override
  String get settlementProposedMessage =>
      'Settlement proposed. Waiting for confirmation.';

  @override
  String settlementSubmitFailed(String reason) {
    return 'Could not propose settlement: $reason';
  }

  @override
  String get settlementEntryTitle => 'Proposed settlement';

  @override
  String get settlementAgreedTitle => 'Settlement agreed';

  @override
  String settlementDeductionAmount(String amount) {
    return 'Amount: $amount';
  }

  @override
  String get karigarWaitingSectionTitle => 'Waiting for you';

  @override
  String get karigarMyJobsTitle => 'My jobs';

  @override
  String get karigarNoJobs => 'No jobs yet.';

  @override
  String get karigarHomeLoadFailed =>
      'Could not load your entries and jobs. Please try again.';

  @override
  String get karigarOpenJob => 'Open job';

  @override
  String get resetDemoButton => 'Reset demo';

  @override
  String get resetDemoDialogTitle => 'Reset the demo?';

  @override
  String get resetDemoDialogBody =>
      'The demo jobs are hidden and a fresh A-214 starts, waiting for the karigar. Nothing is deleted from the ledger.';

  @override
  String get resetDemoConfirm => 'Reset';

  @override
  String get resetDemoDone => 'Demo reset. A fresh A-214 is ready.';

  @override
  String resetDemoFailed(String reason) {
    return 'Could not reset the demo: $reason';
  }

  @override
  String get switchRoleButton => 'Switch role';

  @override
  String get themeUseDark => 'Dark theme';

  @override
  String get themeUseLight => 'Light theme';

  @override
  String get stepIssued => 'Issued';

  @override
  String get stepReturned => 'Returned';

  @override
  String get stepBothConfirmed => 'Both confirmed';

  @override
  String get stepSettled => 'Settled';

  @override
  String get stepDone => 'done';

  @override
  String get stepNow => 'now';

  @override
  String get stepNeedsAttention => 'needs attention';

  @override
  String get dashboardOpenJobs => 'Open jobs';

  @override
  String get dashboardGoldOut => 'Gold out with karigars';

  @override
  String get dashboardGoldOutCaption => 'fine gold, agreed entries';

  @override
  String get dashboardFlagged => 'Entries flagged';

  @override
  String get dashboardFlaggedChip => 'Flagged';

  @override
  String get dashboardJobsTitle => 'Jobs';

  @override
  String jobStageStep(int step, String stage) {
    return 'Step $step of 4 · $stage';
  }

  @override
  String get timelineOverviewTitle => 'Overview';

  @override
  String get timelineEntriesTitle => 'Timeline';

  @override
  String get partyJeweller => 'Jeweller';

  @override
  String partyConfirmed(String party) {
    return '$party confirmed';
  }

  @override
  String partyNotYet(String party) {
    return '$party: not yet';
  }

  @override
  String get verdictOverAllowanceTitle => 'Over the agreed wastage';

  @override
  String heroExcessCaption(String purity) {
    return 'Excess loss in $purity';
  }

  @override
  String get gaugeTitle => 'Loss against allowance';

  @override
  String gaugeLossValue(String weight) {
    return 'Loss $weight';
  }

  @override
  String gaugeAllowanceValue(String weight) {
    return 'Allowance $weight';
  }

  @override
  String get nothingReturnedTitle => 'Nothing returned yet';

  @override
  String get nothingReturnedSubtitle =>
      'The result appears once a return is confirmed by both of you.';

  @override
  String nothingReturnedIssued(String weight, String purity) {
    return 'Gold out: $weight of $purity';
  }

  @override
  String get formSectionJob => 'Job details';

  @override
  String get formSectionTerms => 'Gold and terms';

  @override
  String get formSectionWeight => 'Weight';

  @override
  String get formSectionReturnKind => 'What is coming back';

  @override
  String get languageButton => 'Language';

  @override
  String get languageSheetTitle => 'Choose language';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameKn => 'ಕನ್ನಡ';

  @override
  String get languageNameHi => 'हिन्दी';

  @override
  String get languageNameTa => 'தமிழ்';
}
