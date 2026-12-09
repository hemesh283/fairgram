// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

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
}
