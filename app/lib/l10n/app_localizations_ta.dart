// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'FairGram';

  @override
  String get loginTagline =>
      'நகைக்கடைக்காரருக்கும் பொற்கொல்லருக்கும் ஒரே தங்கக் கணக்கு';

  @override
  String get tryAsJeweller => 'நகைக்கடைக்காரராகப் பார்க்க';

  @override
  String get tryAsKarigar => 'பொற்கொல்லராகப் பார்க்க';

  @override
  String get jewellerHomeTitle => 'நகைக்கடைக்காரர்';

  @override
  String get karigarHomeTitle => 'பொற்கொல்லர்';

  @override
  String get comingSoon => 'வேலைகள் விரைவில் இங்கே தெரியும்.';

  @override
  String get logOut => 'வெளியேறு';

  @override
  String get newJob => 'புதிய வேலை';

  @override
  String get noJobsYet => 'இன்னும் வேலைகள் இல்லை';

  @override
  String get noJobsSubtitle =>
      'பொற்கொல்லருக்குத் தங்கம் கொடுக்க ஒரு வேலையை உருவாக்குங்கள்.';

  @override
  String dueDateLabel(String date) {
    return 'கெடு $date';
  }

  @override
  String get jobStatusOpen => 'நடப்பில்';

  @override
  String get jobStatusReturned => 'திரும்ப வந்தது';

  @override
  String get jobStatusSettled => 'முடிந்தது';

  @override
  String waitingBadge(int count) {
    return 'நிலுவை ($count)';
  }

  @override
  String get couldNotLoadJobs =>
      'வேலைகளைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get retry => 'மீண்டும் முயல்க';

  @override
  String get couldNotLoadKarigars =>
      'பொற்கொல்லர்களைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get noKarigarsYet => 'பொற்கொல்லர்கள் யாரும் இல்லை.';

  @override
  String get karigarLabel => 'பொற்கொல்லர்';

  @override
  String get jobCodeLabel => 'வேலை எண்';

  @override
  String get jobCodeHint => 'எ.கா. A-215';

  @override
  String get jobCodeRequired => 'வேலை எண்ணை உள்ளிடுங்கள்.';

  @override
  String get jobCodeTooLong => 'வேலை எண் 20 எழுத்துகளுக்குள் இருக்க வேண்டும்.';

  @override
  String get jobDescriptionLabel => 'விவரம்';

  @override
  String get jobDescriptionHint => 'எ.கா. தங்க வளையல்கள்';

  @override
  String get purityLabel => 'தரம்';

  @override
  String get purity22k => '22K (916)';

  @override
  String get purity18k => '18K (750)';

  @override
  String get purity24k => '24K (999)';

  @override
  String get wastagePercentLabel => 'ஒப்புக்கொண்ட சேதாரம் (%)';

  @override
  String get wastagePercentHint => 'எ.கா. 3';

  @override
  String get wastagePercentInvalid =>
      'சேதாரத்தை 0% முதல் 100% வரை உள்ளிடுங்கள் (2 தசம இடங்கள் வரை).';

  @override
  String get dueDateFieldLabel => 'கெடு தேதி (விருப்பம்)';

  @override
  String get occasionDateFieldLabel => 'விசேஷ தேதி (விருப்பம்)';

  @override
  String get dateNotSet => 'அமைக்கவில்லை';

  @override
  String get clearDateTooltip => 'தேதியை நீக்கு';

  @override
  String get goldWeightLabel => 'தங்க எடை (கிராம்)';

  @override
  String get goldWeightHint => 'எ.கா. 20.000';

  @override
  String get goldWeightInvalid =>
      'சரியான எடையை 3 தசம இடங்கள் வரை உள்ளிடுங்கள் (எ.கா. 20.000).';

  @override
  String get goldWeightMustBePositive =>
      'தங்க எடை 0-ஐ விட அதிகமாக இருக்க வேண்டும்.';

  @override
  String get stoneWeightLabel => 'கல் எடை (கிராம், விருப்பம்)';

  @override
  String get stoneWeightHint => 'எ.கா. 0.000';

  @override
  String get stoneWeightInvalid =>
      'சரியான கல் எடையை 3 தசம இடங்கள் வரை உள்ளிடுங்கள்.';

  @override
  String get stoneWeightExceedsGold =>
      'கல் எடை தங்க எடையை விட அதிகமாக இருக்கக் கூடாது.';

  @override
  String enteredWeightPreview(String weight) {
    return 'எடை: $weight';
  }

  @override
  String stoneWeightPreview(String weight) {
    return 'கற்கள்: $weight';
  }

  @override
  String fineGoldPreview(String weight) {
    return 'சுத்தத் தங்கம்: $weight';
  }

  @override
  String get issueGoldButton => 'வேலையை உருவாக்கித் தங்கம் கொடு';

  @override
  String createJobFailed(String reason) {
    return 'வேலையை உருவாக்க முடியவில்லை: $reason';
  }

  @override
  String get couldNotLoadWaitingEntries =>
      'நிலுவைப் பதிவுகளைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get karigarAllCaughtUp => 'எல்லாம் முடிந்தது';

  @override
  String get karigarNoWaitingEntries => 'நீங்கள் உறுதி செய்ய எதுவும் இல்லை.';

  @override
  String jobEntryLabel(String jobCode, int entryNo) {
    return '$jobCode · பதிவு #$entryNo';
  }

  @override
  String get entryKindIssue => 'தங்கம் கொடுக்கப்பட்டது';

  @override
  String get entryKindReturnPiece => 'நகைகள் திரும்ப வந்தன';

  @override
  String get entryKindReturnScrap => 'கழிவு திரும்ப வந்தது';

  @override
  String get entryKindAdjustment => 'திருத்தம்';

  @override
  String get entryKindSettlement => 'தீர்வு';

  @override
  String get entryKindPayment => 'கூலி செலுத்தல்';

  @override
  String purityOtherPpt(int ppt) {
    return '$ppt ppt';
  }

  @override
  String get listenButton => 'கேளுங்கள்';

  @override
  String get voiceReadyMessage => 'குரல் சுருக்கம் தயார்.';

  @override
  String get listenPlayingButton => 'ஒலிக்கிறது · நிறுத்த அழுத்தவும்';

  @override
  String get listenFailedMessage =>
      'குரல் சுருக்கத்தைக் கொண்டுவர முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get confirmButton => 'உறுதி செய்';

  @override
  String get flagButton => 'ஏதோ தவறு';

  @override
  String get flagDialogTitle => 'என்ன தவறு?';

  @override
  String get flagCommentLabel => 'எது தவறாகத் தெரிகிறது என்று எழுதுங்கள்';

  @override
  String get flagCommentHint => 'எ.கா. தராசில் 49.500 g காட்டியது';

  @override
  String get flagCommentRequired => 'என்ன தவறு என்று எழுதுங்கள்.';

  @override
  String get cancelButton => 'ரத்து';

  @override
  String get sendFlagButton => 'புகார் அனுப்பு';

  @override
  String get entryConfirmedMessage => 'உறுதி செய்யப்பட்டது.';

  @override
  String get entryFlaggedMessage => 'திருத்தத்துக்காகக் குறிக்கப்பட்டது.';

  @override
  String get entryActionFailed =>
      'உங்கள் முடிவைச் சேமிக்க முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get jobTimelineTitle => 'வேலையின் வரலாறு';

  @override
  String get couldNotLoadTimeline =>
      'வேலையின் வரலாற்றைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get noEntriesYet => 'இன்னும் பதிவுகள் இல்லை';

  @override
  String get noEntriesSubtitle => 'இந்த வேலையின் பதிவுகள் இங்கே தெரியும்.';

  @override
  String get recordVerified => 'பதிவு சரிபார்க்கப்பட்டது';

  @override
  String get tamperWarningTitle => 'பதிவு மாற்றப்பட்டுள்ளது';

  @override
  String tamperWarningMessage(String entries) {
    return 'சேமித்த பின் மாற்றப்பட்டவை: $entries';
  }

  @override
  String entryNumberLabel(int entryNo) {
    return 'பதிவு #$entryNo';
  }

  @override
  String wastageSummary(String percent) {
    return '$percent% சேதாரம்';
  }

  @override
  String get statusBothAgreed => '✓✓ இருவரும் ஒப்புக்கொண்டனர்';

  @override
  String get statusWaitingForKarigar => 'பொற்கொல்லருக்காகக் காத்திருக்கிறது';

  @override
  String get statusWaitingForJeweller =>
      'நகைக்கடைக்காரருக்காகக் காத்திருக்கிறது';

  @override
  String get statusWaitingForBoth => 'இருவருக்காகவும் காத்திருக்கிறது';

  @override
  String get statusFlagged => '⚑ புகார் உள்ளது';

  @override
  String flaggedReasonLabel(String comment) {
    return 'காரணம்: $comment';
  }

  @override
  String get returnGoldButton => 'திருப்பிக் கொடு';

  @override
  String get reconcileButton => 'கணக்கு சரிபார்';

  @override
  String get returnScreenTitle => 'திருப்பிக் கொடுத்ததைப் பதிவு செய்';

  @override
  String get couldNotLoadJob =>
      'வேலை விவரங்களைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get returnKindLabel => 'எதைத் திருப்பித் தருகிறீர்கள்?';

  @override
  String get returnPiecesOption => 'நகைகள்';

  @override
  String get returnScrapOption => 'கழிவு';

  @override
  String get returnNoteLabel => 'குறிப்பு (விருப்பம்)';

  @override
  String get returnNoteHint => 'எ.கா. 2 வளையல்கள் அல்லது அரத்தூள்';

  @override
  String get saveReturnButton => 'திருப்பிக் கொடுத்ததைப் பதிவு செய்';

  @override
  String get returnSavedMessage =>
      'பதிவு செய்யப்பட்டது. உறுதிக்காகக் காத்திருக்கிறது.';

  @override
  String saveReturnFailed(String reason) {
    return 'பதிவு செய்ய முடியவில்லை: $reason';
  }

  @override
  String get reconcileScreenTitle => 'கணக்கு சரிபார்ப்பு';

  @override
  String get couldNotLoadBalance =>
      'கணக்கைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get verdictNoAgreedEntriesTitle =>
      'இன்னும் ஒப்புக்கொண்ட பதிவுகள் இல்லை';

  @override
  String get verdictNoAgreedEntriesSubtitle =>
      'கணக்கிட, வரலாற்றில் உள்ள பதிவுகளை உறுதி செய்யுங்கள்.';

  @override
  String get verdictLooksWrongTitle =>
      'பதிவுகளைச் சரிபாருங்கள் — கொடுத்ததை விட அதிகம் திரும்ப வந்துள்ளது';

  @override
  String get verdictLooksWrongSubtitle =>
      'திரும்ப வந்த சுத்தத் தங்கம் கொடுத்ததை விட அதிகம்.';

  @override
  String get verdictWithinAllowanceTitle => 'ஒப்புக்கொண்ட சேதாரத்துக்குள்';

  @override
  String get verdictWithinAllowanceSubtitle =>
      'ஒப்புக்கொண்ட அளவுக்கு மேல் தங்க இழப்பு இல்லை.';

  @override
  String verdictExcessTitle(String weight, String purity) {
    return 'கூடுதல் இழப்பு: $weight ($purity)';
  }

  @override
  String verdictExcessSubtitle(String fineWeight, String wastage) {
    return '$wastage சேதார அளவை விட $fineWeight சுத்தத் தங்கம் அதிகம்';
  }

  @override
  String pendingEntriesNotice(int count) {
    return 'இருவரும் உறுதி செய்யும் வரை $count நிலுவைப் பதிவுகள் கணக்கில் சேராது.';
  }

  @override
  String get balanceTableTitle => 'ஒப்புக்கொண்ட கணக்கு';

  @override
  String get balanceIssuedLabel => 'கொடுத்தது';

  @override
  String get balanceReturnedLabel => 'திரும்ப வந்தது';

  @override
  String get balanceLossLabel => 'உண்மை இழப்பு';

  @override
  String get balanceAllowanceLabel => 'ஒப்புக்கொண்ட சேதாரம்';

  @override
  String get balanceExcessLabel => 'கூடுதல்';

  @override
  String get balanceFineColumn => 'சுத்தத் தங்கம்';

  @override
  String balanceJobPurityColumn(String purity) {
    return '$purity';
  }

  @override
  String get explanationCardTitle => 'விளக்கம்';

  @override
  String get explanationLoadFailed => 'இப்போது விளக்கத்தைக் காட்ட முடியவில்லை.';

  @override
  String get helpUsSettleButton => 'தீர்வுக்கு உதவுங்கள்';

  @override
  String get helpUsSettleTitle => 'தீர்வுக்கு உதவி';

  @override
  String get disputePositionsLabel => 'இரு தரப்பும்';

  @override
  String get disputeOptionsLabel => 'நியாயமான வழிகள்';

  @override
  String get disputeHelpLoadFailed =>
      'தீர்வு உதவியைக் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get settlementSectionTitle => 'தீர்வு';

  @override
  String get settlementChoiceReturnGold =>
      'பொற்கொல்லர் கூடுதல் தங்கத்தைத் திருப்பித் தருவார்';

  @override
  String get settlementChoiceDeductLabour => 'மதிப்பைக் கூலியில் கழி';

  @override
  String get settlementChoiceAcceptReason => 'காரணத்துடன் கூடுதலை ஏற்றுக்கொள்';

  @override
  String get settlementChoiceNoExcess => 'கூடுதல் இல்லாமல் தீர்வு';

  @override
  String get goldRatePerGramLabel => 'சுத்தத் தங்க விலை (₹ / கிராம்)';

  @override
  String get goldRatePerGramHint => 'எ.கா. 8000';

  @override
  String get goldRateInvalid =>
      '0-ஐ விட அதிகமான சரியான தங்க விலையை உள்ளிடுங்கள்.';

  @override
  String deductionAmountPreview(String amount) {
    return 'கழிக்கும் தொகை: $amount';
  }

  @override
  String get settlementNoteLabel => 'காரணம் அல்லது குறிப்பு (விருப்பம்)';

  @override
  String get settlementReasonRequiredLabel => 'காரணம் (கட்டாயம்)';

  @override
  String get settlementNoteHint =>
      'எ.கா. நுணுக்கமான வேலைக்குக் கூடுதல் அராவுதல் தேவைப்பட்டது';

  @override
  String get settlementReasonRequiredError =>
      'கூடுதலை ஏற்கக் காரணத்தை எழுதுங்கள்.';

  @override
  String get proposeSettlementButton => 'தீர்வை முன்மொழி';

  @override
  String get settlementProposedMessage =>
      'தீர்வு முன்மொழியப்பட்டது. உறுதிக்காகக் காத்திருக்கிறது.';

  @override
  String settlementSubmitFailed(String reason) {
    return 'தீர்வை முன்மொழிய முடியவில்லை: $reason';
  }

  @override
  String get settlementEntryTitle => 'முன்மொழிந்த தீர்வு';

  @override
  String get settlementAgreedTitle => 'தீர்வு ஒப்புக்கொள்ளப்பட்டது';

  @override
  String settlementDeductionAmount(String amount) {
    return 'தொகை: $amount';
  }

  @override
  String get karigarWaitingSectionTitle => 'உங்களுக்காகக் காத்திருப்பவை';

  @override
  String get karigarMyJobsTitle => 'என் வேலைகள்';

  @override
  String get karigarNoJobs => 'இன்னும் வேலைகள் இல்லை.';

  @override
  String get karigarHomeLoadFailed =>
      'உங்கள் பதிவுகளையும் வேலைகளையும் காட்ட முடியவில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get karigarOpenJob => 'வேலையைத் திற';

  @override
  String get resetDemoButton => 'டெமோவை மீண்டும் தொடங்கு';

  @override
  String get resetDemoDialogTitle => 'டெமோவை மீண்டும் தொடங்கவா?';

  @override
  String get resetDemoDialogBody =>
      'டெமோ வேலைகள் மறைக்கப்பட்டு, புதிய A-214 பொற்கொல்லருக்காகக் காத்திருக்கும். கணக்கிலிருந்து எதுவும் நீக்கப்படாது.';

  @override
  String get resetDemoConfirm => 'மீண்டும் தொடங்கு';

  @override
  String get resetDemoDone => 'டெமோ மீண்டும் தொடங்கியது. புதிய A-214 தயார்.';

  @override
  String resetDemoFailed(String reason) {
    return 'டெமோவை மீண்டும் தொடங்க முடியவில்லை: $reason';
  }

  @override
  String get switchRoleButton => 'பங்கை மாற்று';

  @override
  String get themeUseDark => 'இருண்ட தோற்றம்';

  @override
  String get themeUseLight => 'வெளிர் தோற்றம்';

  @override
  String get stepIssued => 'கொடுத்தது';

  @override
  String get stepReturned => 'திரும்ப வந்தது';

  @override
  String get stepBothConfirmed => 'இருவரும் உறுதி செய்தனர்';

  @override
  String get stepSettled => 'முடிந்தது';

  @override
  String get stepDone => 'முடிந்தது';

  @override
  String get stepNow => 'இப்போது';

  @override
  String get stepNeedsAttention => 'கவனம் தேவை';

  @override
  String get dashboardOpenJobs => 'நடப்பு வேலைகள்';

  @override
  String get dashboardGoldOut => 'பொற்கொல்லர்களிடம் உள்ள தங்கம்';

  @override
  String get dashboardGoldOutCaption => 'சுத்தத் தங்கம், ஒப்புக்கொண்ட பதிவுகள்';

  @override
  String get dashboardFlagged => 'புகார் உள்ள பதிவுகள்';

  @override
  String get dashboardFlaggedChip => 'புகார்';

  @override
  String get dashboardJobsTitle => 'வேலைகள்';

  @override
  String jobStageStep(int step, String stage) {
    return 'படி $step / 4 · $stage';
  }

  @override
  String get timelineOverviewTitle => 'சுருக்கம்';

  @override
  String get timelineEntriesTitle => 'வரலாறு';

  @override
  String get partyJeweller => 'நகைக்கடைக்காரர்';

  @override
  String partyConfirmed(String party) {
    return '$party உறுதி செய்தார்';
  }

  @override
  String partyNotYet(String party) {
    return '$party: இன்னும் இல்லை';
  }

  @override
  String get verdictOverAllowanceTitle => 'ஒப்புக்கொண்ட சேதாரத்தை விட அதிகம்';

  @override
  String heroExcessCaption(String purity) {
    return '$purity-இல் கூடுதல் இழப்பு';
  }

  @override
  String get gaugeTitle => 'சேதார அளவுக்கு எதிரான இழப்பு';

  @override
  String gaugeLossValue(String weight) {
    return 'இழப்பு $weight';
  }

  @override
  String gaugeAllowanceValue(String weight) {
    return 'அனுமதி $weight';
  }

  @override
  String get nothingReturnedTitle => 'இன்னும் எதுவும் திரும்ப வரவில்லை';

  @override
  String get nothingReturnedSubtitle =>
      'நீங்கள் இருவரும் ஒரு திருப்பித் தருதலை உறுதி செய்ததும் முடிவு தெரியும்.';

  @override
  String nothingReturnedIssued(String weight, String purity) {
    return 'வெளியே உள்ள தங்கம்: $purity-இல் $weight';
  }

  @override
  String get formSectionJob => 'வேலை விவரம்';

  @override
  String get formSectionTerms => 'தங்கமும் நிபந்தனைகளும்';

  @override
  String get formSectionWeight => 'எடை';

  @override
  String get formSectionReturnKind => 'என்ன திரும்ப வருகிறது';

  @override
  String get languageButton => 'மொழி';

  @override
  String get languageSheetTitle => 'மொழியைத் தேர்ந்தெடுங்கள்';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameKn => 'ಕನ್ನಡ';

  @override
  String get languageNameHi => 'हिन्दी';

  @override
  String get languageNameTa => 'தமிழ்';
}
