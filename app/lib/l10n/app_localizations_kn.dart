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
  String get loginTagline => 'ಜ್ಯುವೆಲರ್ ಮತ್ತು ಕಾರಿಗರ್‌ಗಾಗಿ ಒಂದೇ ಚಿನ್ನದ ಖಾತೆ';

  @override
  String get tryAsJeweller => 'ಜ್ಯುವೆಲರ್ ಆಗಿ ನೋಡಿ';

  @override
  String get tryAsKarigar => 'ಕಾರಿಗರ್ ಆಗಿ ನೋಡಿ';

  @override
  String get jewellerHomeTitle => 'ಜ್ಯುವೆಲರ್';

  @override
  String get karigarHomeTitle => 'ಕಾರಿಗರ್';

  @override
  String get comingSoon => 'ಕೆಲಸಗಳು ಶೀಘ್ರದಲ್ಲಿ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get logOut => 'ಲಾಗ್ ಔಟ್';

  @override
  String get newJob => 'ಹೊಸ ಕೆಲಸ';

  @override
  String get noJobsYet => 'ಇನ್ನೂ ಯಾವುದೇ ಕೆಲಸಗಳಿಲ್ಲ';

  @override
  String get noJobsSubtitle => 'ಕಾರಿಗರ್‌ಗೆ ಚಿನ್ನ ನೀಡಲು ಹೊಸ ಕೆಲಸ ರಚಿಸಿ.';

  @override
  String dueDateLabel(String date) {
    return 'ಗಡುವು $date';
  }

  @override
  String get jobStatusOpen => 'ತೆರೆದಿದೆ';

  @override
  String get jobStatusReturned => 'ಹಿಂತಿರುಗಿದೆ';

  @override
  String get jobStatusSettled => 'ಇತ್ಯರ್ಥವಾಗಿದೆ';

  @override
  String waitingBadge(int count) {
    return 'ಬಾಕಿ ($count)';
  }

  @override
  String get couldNotLoadJobs =>
      'ಕೆಲಸಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get retry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get couldNotLoadKarigars =>
      'ಕಾರಿಗರ್‌ಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get noKarigarsYet => 'ಯಾವುದೇ ಕಾರಿಗರ್‌ಗಳು ಲಭ್ಯವಿಲ್ಲ.';

  @override
  String get karigarLabel => 'ಕಾರಿಗರ್';

  @override
  String get jobCodeLabel => 'ಕೆಲಸದ ಕೋಡ್';

  @override
  String get jobCodeHint => 'ಉದಾ. A-215';

  @override
  String get jobCodeRequired => 'ಕೆಲಸದ ಕೋಡ್ ನಮೂದಿಸಿ.';

  @override
  String get jobCodeTooLong => 'ಕೆಲಸದ ಕೋಡ್ 20 ಅಕ್ಷರಗಳು ಅಥವಾ ಕಡಿಮೆ ಇರಬೇಕು.';

  @override
  String get jobDescriptionLabel => 'ವಿವರಣೆ';

  @override
  String get jobDescriptionHint => 'ಉದಾ. ಚಿನ್ನದ ಬಳೆಗಳು';

  @override
  String get purityLabel => 'ಶುದ್ಧತೆ';

  @override
  String get purity22k => '22K (916)';

  @override
  String get purity18k => '18K (750)';

  @override
  String get purity24k => '24K (999)';

  @override
  String get wastagePercentLabel => 'ಒಪ್ಪಿದ ಸವಕಳಿ (%)';

  @override
  String get wastagePercentHint => 'ಉದಾ. 3';

  @override
  String get wastagePercentInvalid =>
      '0% ರಿಂದ 100% ಒಳಗೆ ಸವಕಳಿ ನಮೂದಿಸಿ (ಗರಿಷ್ಠ 2 ದಶಮಾಂಶ).';

  @override
  String get dueDateFieldLabel => 'ಗಡುವು ದಿನಾಂಕ (ಐಚ್ಛಿಕ)';

  @override
  String get occasionDateFieldLabel => 'ಶುಭ ಸಮಾರಂಭದ ದಿನಾಂಕ (ಐಚ್ಛಿಕ)';

  @override
  String get dateNotSet => 'ಹೊಂದಿಸಿಲ್ಲ';

  @override
  String get clearDateTooltip => 'ದಿನಾಂಕ ತೆರವುಗೊಳಿಸಿ';

  @override
  String get goldWeightLabel => 'ಚಿನ್ನದ ತೂಕ (g)';

  @override
  String get goldWeightHint => 'ಉದಾ. 20.000';

  @override
  String get goldWeightInvalid =>
      'ಗರಿಷ್ಠ 3 ದಶಮಾಂಶಗಳೊಂದಿಗೆ ಸರಿಯಾದ ತೂಕ ನಮೂದಿಸಿ (ಉದಾ. 20.000).';

  @override
  String get goldWeightMustBePositive => 'ಚಿನ್ನದ ತೂಕ 0 ಗಿಂತ ಹೆಚ್ಚಿರಬೇಕು.';

  @override
  String get stoneWeightLabel => 'ಕಲ್ಲಿನ ತೂಕ (g, ಐಚ್ಛಿಕ)';

  @override
  String get stoneWeightHint => 'ಉದಾ. 0.000';

  @override
  String get stoneWeightInvalid =>
      'ಗರಿಷ್ಠ 3 ದಶಮಾಂಶಗಳೊಂದಿಗೆ ಸರಿಯಾದ ಕಲ್ಲಿನ ತೂಕ ನಮೂದಿಸಿ.';

  @override
  String get stoneWeightExceedsGold =>
      'ಕಲ್ಲಿನ ತೂಕ ಚಿನ್ನದ ತೂಕಕ್ಕಿಂತ ಹೆಚ್ಚಿರಬಾರದು.';

  @override
  String enteredWeightPreview(String weight) {
    return 'ತೂಕ: $weight';
  }

  @override
  String stoneWeightPreview(String weight) {
    return 'ಕಲ್ಲುಗಳು: $weight';
  }

  @override
  String fineGoldPreview(String weight) {
    return 'ಅಪ್ಪಟ ಚಿನ್ನ: $weight';
  }

  @override
  String get issueGoldButton => 'ಕೆಲಸ ರಚಿಸಿ ಮತ್ತು ಚಿನ್ನ ನೀಡಿ';

  @override
  String createJobFailed(String reason) {
    return 'ಕೆಲಸ ರಚಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ: $reason';
  }

  @override
  String get couldNotLoadWaitingEntries =>
      'ಬಾಕಿ ನಮೂದುಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get karigarAllCaughtUp => 'ಎಲ್ಲವೂ ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get karigarNoWaitingEntries => 'ನಿಮ್ಮ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಏನೂ ಬಾಕಿ ಇಲ್ಲ.';

  @override
  String jobEntryLabel(String jobCode, int entryNo) {
    return '$jobCode · ನಮೂದು #$entryNo';
  }

  @override
  String get entryKindIssue => 'ನೀಡಿದ ಚಿನ್ನ';

  @override
  String get entryKindReturnPiece => 'ಹಿಂತಿರುಗಿಸಿದ ಆಭರಣ';

  @override
  String get entryKindReturnScrap => 'ಹಿಂತಿರುಗಿಸಿದ ತುಣುಕು';

  @override
  String get entryKindAdjustment => 'ಹೊಂದಾಣಿಕೆ';

  @override
  String get entryKindSettlement => 'ಇತ್ಯರ್ಥ';

  @override
  String get entryKindPayment => 'ಪಾವತಿ';

  @override
  String purityOtherPpt(int ppt) {
    return '$ppt ppt';
  }

  @override
  String get listenButton => 'ಕೇಳಿ';

  @override
  String get voiceReadyMessage => 'ಧ್ವನಿ ಸಾರಾಂಶ ಸಿದ್ಧವಾಗಿದೆ.';

  @override
  String get listenPlayingButton => 'ಕೇಳಿಸುತ್ತಿದೆ · ನಿಲ್ಲಿಸಲು ಒತ್ತಿ';

  @override
  String get listenFailedMessage =>
      'ಧ್ವನಿ ಸಾರಾಂಶವನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get confirmButton => 'ದೃಢೀಕರಿಸಿ';

  @override
  String get flagButton => 'ಏನೋ ತಪ್ಪಾಗಿದೆ';

  @override
  String get flagDialogTitle => 'ಏನು ತಪ್ಪಾಗಿದೆ?';

  @override
  String get flagCommentLabel => 'ತಪ್ಪಾಗಿರುವುದನ್ನು ವಿವರಿಸಿ';

  @override
  String get flagCommentHint => 'ಉದಾ. ತೂಕದಲ್ಲಿ 49.500 g ತೋರಿಸಿದೆ';

  @override
  String get flagCommentRequired => 'ದಯವಿಟ್ಟು ಏನು ತಪ್ಪಾಗಿದೆ ಎಂದು ಬರೆಯಿರಿ.';

  @override
  String get cancelButton => 'ರದ್ದುಮಾಡಿ';

  @override
  String get sendFlagButton => 'ಸೂಚನೆ ಕಳುಹಿಸಿ';

  @override
  String get entryConfirmedMessage => 'ದೃಢೀಕರಿಸಲಾಗಿದೆ.';

  @override
  String get entryFlaggedMessage => 'ತಿದ್ದುಪಡಿಗಾಗಿ ಗುರುತಿಸಲಾಗಿದೆ.';

  @override
  String get entryActionFailed =>
      'ನಿಮ್ಮ ನಿರ್ಧಾರವನ್ನು ಉಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get jobTimelineTitle => 'ಕೆಲಸದ ವಿವರಪಟ್ಟಿ';

  @override
  String get couldNotLoadTimeline =>
      'ಕೆಲಸದ ವಿವರಪಟ್ಟಿ ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get noEntriesYet => 'ಇನ್ನೂ ಯಾವುದೇ ಖಾತೆ ನಮೂದುಗಳಿಲ್ಲ';

  @override
  String get noEntriesSubtitle => 'ಈ ಕೆಲಸದ ನಮೂದುಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get recordVerified => 'ದಾಖಲೆ ಪರಿಶೀಲಿಸಲಾಗಿದೆ';

  @override
  String get tamperWarningTitle => 'ದಾಖಲೆ ತಿರುಚಲಾಗಿದೆ';

  @override
  String tamperWarningMessage(String entries) {
    return 'ಉಳಿಸಿದ ನಂತರ ಬದಲಾಯಿಸಲಾಗಿದೆ: $entries';
  }

  @override
  String entryNumberLabel(int entryNo) {
    return 'ನಮೂದು #$entryNo';
  }

  @override
  String wastageSummary(String percent) {
    return '$percent% ಸವಕಳಿ';
  }

  @override
  String get statusBothAgreed => '✓✓ ಇಬ್ಬರೂ ಒಪ್ಪಿದ್ದಾರೆ';

  @override
  String get statusWaitingForKarigar => 'ಕಾರಿಗರ್‌ಗಾಗಿ ಕಾಯುತ್ತಿದೆ';

  @override
  String get statusWaitingForJeweller => 'ಜ್ಯುವೆಲರ್‌ಗಾಗಿ ಕಾಯುತ್ತಿದೆ';

  @override
  String get statusWaitingForBoth => 'ಇಬ್ಬರಿಗಾಗಿ ಕಾಯುತ್ತಿದೆ';

  @override
  String get statusFlagged => '⚑ ಗುರುತಿಸಲಾಗಿದೆ';

  @override
  String flaggedReasonLabel(String comment) {
    return 'ಕಾರಣ: $comment';
  }

  @override
  String get returnGoldButton => 'ಹಿಂತಿರುಗಿಸಿ';

  @override
  String get reconcileButton => 'ಲೆಕ್ಕ ಸರಿಪಡಿಸಿ';

  @override
  String get returnScreenTitle => 'ಹಿಂತಿರುಗಿಸಿದ ದಾಖಲೆ';

  @override
  String get couldNotLoadJob =>
      'ಕೆಲಸದ ವಿವರಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get returnKindLabel => 'ಏನನ್ನು ಹಿಂತಿರುಗಿಸಲಾಗುತ್ತಿದೆ?';

  @override
  String get returnPiecesOption => 'ಆಭರಣಗಳು';

  @override
  String get returnScrapOption => 'ತುಣುಕು';

  @override
  String get returnNoteLabel => 'ಟಿಪ್ಪಣಿ (ಐಚ್ಛಿಕ)';

  @override
  String get returnNoteHint => 'ಉದಾ. 2 ಬಳೆಗಳು ಅಥವಾ ಪುಡಿ';

  @override
  String get saveReturnButton => 'ಹಿಂತಿರುಗಿಸಿದನ್ನು ದಾಖಲಿಸಿ';

  @override
  String get returnSavedMessage =>
      'ಹಿಂತಿರುಗಿಸುವಿಕೆ ದಾಖಲಾಗಿದೆ. ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.';

  @override
  String saveReturnFailed(String reason) {
    return 'ಹಿಂತಿರುಗಿಸುವಿಕೆಯನ್ನು ದಾಖಲಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ: $reason';
  }

  @override
  String get reconcileScreenTitle => 'ಲೆಕ್ಕ ಸರಿಪಡಿಸಿ';

  @override
  String get couldNotLoadBalance =>
      'ಬಾಕಿ ಲೆಕ್ಕ ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get verdictNoAgreedEntriesTitle => 'ಇನ್ನೂ ಒಪ್ಪಿದ ನಮೂದುಗಳಿಲ್ಲ';

  @override
  String get verdictNoAgreedEntriesSubtitle =>
      'ಲೆಕ್ಕ ಹಾಕಲು ವಿವರಪಟ್ಟಿಯಲ್ಲಿ ನಮೂದುಗಳನ್ನು ದೃಢೀಕರಿಸಿ.';

  @override
  String get verdictLooksWrongTitle =>
      'ನಮೂದುಗಳನ್ನು ಪರಿಶೀಲಿಸಿ — ನೀಡಿದ್ದಕ್ಕಿಂತ ಹೆಚ್ಚು ಹಿಂತಿರುಗಿದೆ';

  @override
  String get verdictLooksWrongSubtitle =>
      'ಹಿಂತಿರುಗಿದ ಅಪ್ಪಟ ಚಿನ್ನ ನೀಡಿದ ಅಪ್ಪಟ ಚಿನ್ನಕ್ಕಿಂತ ಹೆಚ್ಚಾಗಿದೆ.';

  @override
  String get verdictWithinAllowanceTitle => 'ಒಪ್ಪಿದ ಸವಕಳಿ ಮಿತಿಯಲ್ಲಿದೆ';

  @override
  String get verdictWithinAllowanceSubtitle =>
      'ಒಪ್ಪಿದ ಮಿತಿಗಿಂತ ಹೆಚ್ಚುವರಿ ಚಿನ್ನದ ನಷ್ಟವಿಲ್ಲ.';

  @override
  String verdictExcessTitle(String weight, String purity) {
    return 'ಹೆಚ್ಚುವರಿ ನಷ್ಟ: $weight ($purity)';
  }

  @override
  String verdictExcessSubtitle(String fineWeight, String wastage) {
    return '$wastage ಮಿತಿಗಿಂತ $fineWeight ಅಪ್ಪಟ ಚಿನ್ನ ಹೆಚ್ಚು';
  }

  @override
  String pendingEntriesNotice(int count) {
    return 'ಇಬ್ಬರೂ ದೃಢೀಕರಿಸುವವರೆಗೆ $count ಬಾಕಿ ನಮೂದುಗಳನ್ನು ಲೆಕ್ಕಕ್ಕೆ ಸೇರಿಸಲಾಗುವುದಿಲ್ಲ.';
  }

  @override
  String get balanceTableTitle => 'ಒಪ್ಪಿದ ಲೆಕ್ಕ';

  @override
  String get balanceIssuedLabel => 'ನೀಡಿದ್ದು';

  @override
  String get balanceReturnedLabel => 'ಹಿಂತಿರುಗಿದ್ದು';

  @override
  String get balanceLossLabel => 'ನೈಜ ನಷ್ಟ';

  @override
  String get balanceAllowanceLabel => 'ಒಪ್ಪಿದ ಮಿತಿ';

  @override
  String get balanceExcessLabel => 'ಹೆಚ್ಚುವರಿ';

  @override
  String get balanceFineColumn => 'ಅಪ್ಪಟ ಚಿನ್ನ';

  @override
  String balanceJobPurityColumn(String purity) {
    return '$purity';
  }

  @override
  String get explanationCardTitle => 'ವಿವರಣೆ';

  @override
  String get explanationLoadFailed =>
      'ಈಗ ವಿವರಣೆಯನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get helpUsSettleButton => 'ಇತ್ಯರ್ಥಕ್ಕೆ ಸಹಾಯ ಪಡೆಯಿರಿ';

  @override
  String get helpUsSettleTitle => 'ಇತ್ಯರ್ಥಕ್ಕೆ ಸಹಾಯ';

  @override
  String get disputePositionsLabel => 'ಎರಡೂ ಕಡೆಯ ನಿಲುವು';

  @override
  String get disputeOptionsLabel => 'ನ್ಯಾಯಯುತ ಆಯ್ಕೆಗಳು';

  @override
  String get disputeHelpLoadFailed =>
      'ಇತ್ಯರ್ಥ ಸಹಾಯವನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get settlementSectionTitle => 'ಇತ್ಯರ್ಥ';

  @override
  String get settlementChoiceReturnGold =>
      'ಕಾರಿಗರ್ ಹೆಚ್ಚುವರಿ ಚಿನ್ನ ಹಿಂತಿರುಗಿಸುತ್ತಾರೆ';

  @override
  String get settlementChoiceDeductLabour => 'ಕೂಲಿಯಿಂದ ಮೌಲ್ಯ ಕಡಿತಗೊಳಿಸಿ';

  @override
  String get settlementChoiceAcceptReason =>
      'ಕಾರಣದೊಂದಿಗೆ ಹೆಚ್ಚುವರಿಯನ್ನು ಒಪ್ಪಿಕೊಳ್ಳಿ';

  @override
  String get settlementChoiceNoExcess => 'ಹೆಚ್ಚುವರಿ ಇಲ್ಲದೆ ಇತ್ಯರ್ಥಗೊಳಿಸಿ';

  @override
  String get goldRatePerGramLabel => 'ಅಪ್ಪಟ ಚಿನ್ನದ ದರ (₹ / g)';

  @override
  String get goldRatePerGramHint => 'ಉದಾ. 8000';

  @override
  String get goldRateInvalid => '0 ಗಿಂತ ಹೆಚ್ಚಿನ ಸರಿಯಾದ ಚಿನ್ನದ ದರ ನಮೂದಿಸಿ.';

  @override
  String deductionAmountPreview(String amount) {
    return 'ಕಡಿತದ ಮೊತ್ತ: $amount';
  }

  @override
  String get settlementNoteLabel => 'ಕಾರಣ ಅಥವಾ ಟಿಪ್ಪಣಿ (ಐಚ್ಛಿಕ)';

  @override
  String get settlementReasonRequiredLabel => 'ಕಾರಣ (ಅಗತ್ಯ)';

  @override
  String get settlementNoteHint =>
      'ಉದಾ. ಸೂಕ್ಷ್ಮ ಕೆತ್ತನೆಗೆ ಹೆಚ್ಚುವರಿ ಸವಕಳಿಯಾಯಿತು';

  @override
  String get settlementReasonRequiredError =>
      'ಹೆಚ್ಚುವರಿಯನ್ನು ಒಪ್ಪಿಕೊಳ್ಳಲು ದಯವಿಟ್ಟು ಕಾರಣ ಬರೆಯಿರಿ.';

  @override
  String get proposeSettlementButton => 'ಇತ್ಯರ್ಥ ಪ್ರಸ್ತಾಪಿಸಿ';

  @override
  String get settlementProposedMessage =>
      'ಇತ್ಯರ್ಥ ಪ್ರಸ್ತಾಪಿಸಲಾಗಿದೆ. ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯುತ್ತಿದೆ.';

  @override
  String settlementSubmitFailed(String reason) {
    return 'ಇತ್ಯರ್ಥ ಪ್ರಸ್ತಾಪಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ: $reason';
  }

  @override
  String get settlementEntryTitle => 'ಪ್ರಸ್ತಾಪಿತ ಇತ್ಯರ್ಥ';

  @override
  String get settlementAgreedTitle => 'ಇತ್ಯರ್ಥ ಒಪ್ಪಲಾಗಿದೆ';

  @override
  String settlementDeductionAmount(String amount) {
    return 'ಮೊತ್ತ: $amount';
  }

  @override
  String get karigarWaitingSectionTitle => 'ನಿಮ್ಮ ದೃಢೀಕರಣಕ್ಕೆ ಬಾಕಿ';

  @override
  String get karigarMyJobsTitle => 'ನನ್ನ ಕೆಲಸಗಳು';

  @override
  String get karigarNoJobs => 'ಇನ್ನೂ ಯಾವುದೇ ಕೆಲಸಗಳಿಲ್ಲ.';

  @override
  String get karigarHomeLoadFailed =>
      'ನಿಮ್ಮ ನಮೂದುಗಳು ಮತ್ತು ಕೆಲಸಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get karigarOpenJob => 'ಕೆಲಸ ತೆರೆಯಿರಿ';

  @override
  String get resetDemoButton => 'ಡೆಮೊ ಮರುಹೊಂದಿಸಿ';

  @override
  String get resetDemoDialogTitle => 'ಡೆಮೊ ಮರುಹೊಂದಿಸಬೇಕೆ?';

  @override
  String get resetDemoDialogBody =>
      'ಡೆಮೊ ಕೆಲಸಗಳನ್ನು ಮರೆಮಾಡಲಾಗುತ್ತದೆ ಮತ್ತು ಕಾರಿಗರ್‌ಗಾಗಿ ಕಾಯುವ ಹೊಸ A-214 ಆರಂಭವಾಗುತ್ತದೆ. ಲೆಡ್ಜರ್‌ನಿಂದ ಏನನ್ನೂ ಅಳಿಸುವುದಿಲ್ಲ.';

  @override
  String get resetDemoConfirm => 'ಮರುಹೊಂದಿಸಿ';

  @override
  String get resetDemoDone => 'ಡೆಮೊ ಮರುಹೊಂದಿಸಲಾಗಿದೆ. ಹೊಸ A-214 ಸಿದ್ಧವಾಗಿದೆ.';

  @override
  String resetDemoFailed(String reason) {
    return 'ಡೆಮೊ ಮರುಹೊಂದಿಸಲು ಆಗಲಿಲ್ಲ: $reason';
  }

  @override
  String get switchRoleButton => 'ಪಾತ್ರ ಬದಲಿಸಿ';

  @override
  String get themeUseDark => 'ಗಾಢ ಥೀಮ್';

  @override
  String get themeUseLight => 'ತಿಳಿ ಥೀಮ್';

  @override
  String get stepIssued => 'ನೀಡಲಾಗಿದೆ';

  @override
  String get stepReturned => 'ಹಿಂತಿರುಗಿದೆ';

  @override
  String get stepBothConfirmed => 'ಇಬ್ಬರೂ ದೃಢೀಕರಿಸಿದ್ದಾರೆ';

  @override
  String get stepSettled => 'ಇತ್ಯರ್ಥವಾಗಿದೆ';

  @override
  String get stepDone => 'ಮುಗಿದಿದೆ';

  @override
  String get stepNow => 'ಈಗ';

  @override
  String get stepNeedsAttention => 'ಗಮನ ಬೇಕು';

  @override
  String get dashboardOpenJobs => 'ತೆರೆದ ಕೆಲಸಗಳು';

  @override
  String get dashboardGoldOut => 'ಕಾರಿಗರ ಬಳಿ ಇರುವ ಚಿನ್ನ';

  @override
  String get dashboardGoldOutCaption => 'ಶುದ್ಧ ಚಿನ್ನ, ಒಪ್ಪಿದ ನಮೂದುಗಳು';

  @override
  String get dashboardFlagged => 'ತಪ್ಪು ಎಂದು ಗುರುತಿಸಿದ ನಮೂದುಗಳು';

  @override
  String get dashboardFlaggedChip => 'ತಪ್ಪು ಗುರುತಿಸಲಾಗಿದೆ';

  @override
  String get dashboardJobsTitle => 'ಕೆಲಸಗಳು';

  @override
  String jobStageStep(int step, String stage) {
    return 'ಹಂತ $step/4 · $stage';
  }

  @override
  String get timelineOverviewTitle => 'ಅವಲೋಕನ';

  @override
  String get timelineEntriesTitle => 'ನಮೂದುಗಳ ಕ್ರಮ';

  @override
  String get partyJeweller => 'ಜ್ಯುವೆಲರ್';

  @override
  String partyConfirmed(String party) {
    return '$party ದೃಢೀಕರಿಸಿದ್ದಾರೆ';
  }

  @override
  String partyNotYet(String party) {
    return '$party: ಇನ್ನೂ ಇಲ್ಲ';
  }

  @override
  String get verdictOverAllowanceTitle => 'ಒಪ್ಪಿದ ತ್ಯಾಜ್ಯ ಮಿತಿ ಮೀರಿದೆ';

  @override
  String heroExcessCaption(String purity) {
    return '$purity ನಲ್ಲಿ ಹೆಚ್ಚುವರಿ ನಷ್ಟ';
  }

  @override
  String get gaugeTitle => 'ಮಿತಿಗೆ ಹೋಲಿಸಿದರೆ ನಷ್ಟ';

  @override
  String gaugeLossValue(String weight) {
    return 'ನಷ್ಟ $weight';
  }

  @override
  String gaugeAllowanceValue(String weight) {
    return 'ಮಿತಿ $weight';
  }

  @override
  String get nothingReturnedTitle => 'ಇನ್ನೂ ಏನೂ ಹಿಂತಿರುಗಿಲ್ಲ';

  @override
  String get nothingReturnedSubtitle =>
      'ಹಿಂತಿರುಗಿಸಿದ ಚಿನ್ನವನ್ನು ನೀವಿಬ್ಬರೂ ದೃಢೀಕರಿಸಿದ ನಂತರ ಫಲಿತಾಂಶ ಕಾಣಿಸುತ್ತದೆ.';

  @override
  String nothingReturnedIssued(String weight, String purity) {
    return 'ಹೊರಗಿರುವ ಚಿನ್ನ: $purity ನ $weight';
  }

  @override
  String get formSectionJob => 'ಕೆಲಸದ ವಿವರ';

  @override
  String get formSectionTerms => 'ಚಿನ್ನ ಮತ್ತು ಷರತ್ತುಗಳು';

  @override
  String get formSectionWeight => 'ತೂಕ';

  @override
  String get formSectionReturnKind => 'ಏನು ಹಿಂತಿರುಗುತ್ತಿದೆ';

  @override
  String get languageButton => 'ಭಾಷೆ';

  @override
  String get languageSheetTitle => 'ಭಾಷೆ ಆರಿಸಿ';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameKn => 'ಕನ್ನಡ';

  @override
  String get languageNameHi => 'हिन्दी';

  @override
  String get languageNameTa => 'தமிழ்';
}
