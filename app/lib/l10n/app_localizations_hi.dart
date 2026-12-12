// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'FairGram';

  @override
  String get loginTagline => 'ज्वैलर और कारीगर के लिए एक साझा सोने का खाता';

  @override
  String get tryAsJeweller => 'ज्वैलर के रूप में देखें';

  @override
  String get tryAsKarigar => 'कारीगर के रूप में देखें';

  @override
  String get jewellerHomeTitle => 'ज्वैलर';

  @override
  String get karigarHomeTitle => 'कारीगर';

  @override
  String get comingSoon => 'काम जल्द ही यहाँ दिखाई देंगे।';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get newJob => 'नया काम';

  @override
  String get noJobsYet => 'अभी कोई काम नहीं है';

  @override
  String get noJobsSubtitle => 'कारीगर को सोना देने के लिए नया काम बनाएँ।';

  @override
  String dueDateLabel(String date) {
    return 'अंतिम तिथि $date';
  }

  @override
  String get jobStatusOpen => 'खुला';

  @override
  String get jobStatusReturned => 'वापस मिला';

  @override
  String get jobStatusSettled => 'निपटान हुआ';

  @override
  String waitingBadge(int count) {
    return 'बाकी ($count)';
  }

  @override
  String get couldNotLoadJobs =>
      'काम लोड नहीं हो सके। कृपया फिर से कोशिश करें।';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get couldNotLoadKarigars =>
      'कारीगर लोड नहीं हो सके। कृपया फिर से कोशिश करें।';

  @override
  String get noKarigarsYet => 'कोई कारीगर उपलब्ध नहीं है।';

  @override
  String get karigarLabel => 'कारीगर';

  @override
  String get jobCodeLabel => 'काम कोड';

  @override
  String get jobCodeHint => 'उदा. A-215';

  @override
  String get jobCodeRequired => 'काम कोड दर्ज करें।';

  @override
  String get jobCodeTooLong => 'काम कोड 20 अक्षरों या उससे कम होना चाहिए।';

  @override
  String get jobDescriptionLabel => 'विवरण';

  @override
  String get jobDescriptionHint => 'उदा. सोने की चूड़ियाँ';

  @override
  String get purityLabel => 'शुद्धता';

  @override
  String get purity22k => '22K (916)';

  @override
  String get purity18k => '18K (750)';

  @override
  String get purity24k => '24K (999)';

  @override
  String get wastagePercentLabel => 'तय की गई छीजत (%)';

  @override
  String get wastagePercentHint => 'उदा. 3';

  @override
  String get wastagePercentInvalid =>
      '0% से 100% के बीच छीजत दर्ज करें (अधिकतम 2 दशमलव)।';

  @override
  String get dueDateFieldLabel => 'नियत तिथि (वैकल्पिक)';

  @override
  String get occasionDateFieldLabel => 'समारोह तिथि (वैकल्पिक)';

  @override
  String get dateNotSet => 'सेट नहीं';

  @override
  String get clearDateTooltip => 'तिथि हटाएँ';

  @override
  String get goldWeightLabel => 'सोने का वज़न (g)';

  @override
  String get goldWeightHint => 'उदा. 20.000';

  @override
  String get goldWeightInvalid =>
      'अधिकतम 3 दशमलव के साथ सही वज़न दर्ज करें (उदा. 20.000)।';

  @override
  String get goldWeightMustBePositive => 'सोने का वज़न 0 से अधिक होना चाहिए।';

  @override
  String get stoneWeightLabel => 'नग का वज़न (g, वैकल्पिक)';

  @override
  String get stoneWeightHint => 'उदा. 0.000';

  @override
  String get stoneWeightInvalid =>
      'अधिकतम 3 दशमलव के साथ सही नग वज़न दर्ज करें।';

  @override
  String get stoneWeightExceedsGold =>
      'नग का वज़न सोने के वज़न से अधिक नहीं हो सकता।';

  @override
  String enteredWeightPreview(String weight) {
    return 'वज़न: $weight';
  }

  @override
  String stoneWeightPreview(String weight) {
    return 'नग: $weight';
  }

  @override
  String fineGoldPreview(String weight) {
    return 'शुद्ध सोना: $weight';
  }

  @override
  String get issueGoldButton => 'काम बनाएँ और सोना दें';

  @override
  String createJobFailed(String reason) {
    return 'काम नहीं बन सका: $reason';
  }

  @override
  String get couldNotLoadWaitingEntries =>
      'पुष्टि के लिए बाकी प्रविष्टियाँ लोड नहीं हो सकीं। फिर कोशिश करें।';

  @override
  String get karigarAllCaughtUp => 'सब पूरा हो गया';

  @override
  String get karigarNoWaitingEntries =>
      'आपकी पुष्टि के लिए कुछ भी बाकी नहीं है।';

  @override
  String jobEntryLabel(String jobCode, int entryNo) {
    return '$jobCode · प्रविष्टि #$entryNo';
  }

  @override
  String get entryKindIssue => 'सोना दिया';

  @override
  String get entryKindReturnPiece => 'गहने वापस मिले';

  @override
  String get entryKindReturnScrap => 'छीलन वापस मिली';

  @override
  String get entryKindAdjustment => 'समायोजन';

  @override
  String get entryKindSettlement => 'निपटान';

  @override
  String get entryKindPayment => 'भुगतान';

  @override
  String purityOtherPpt(int ppt) {
    return '$ppt ppt';
  }

  @override
  String get listenButton => 'सुनें';

  @override
  String get voiceReadyMessage => 'आवाज़ सारांश तैयार है।';

  @override
  String get listenPlayingButton => 'चल रहा है · रोकने के लिए दबाएँ';

  @override
  String get listenFailedMessage =>
      'आवाज़ सारांश लोड नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get confirmButton => 'पुष्टि करें';

  @override
  String get flagButton => 'कुछ गड़बड़ है';

  @override
  String get flagDialogTitle => 'क्या गड़बड़ है?';

  @override
  String get flagCommentLabel => 'बताएँ क्या गलत लग रहा है';

  @override
  String get flagCommentHint => 'उदा. काँटे पर 49.500 g दिखा था';

  @override
  String get flagCommentRequired => 'कृपया लिखें कि क्या गलत है।';

  @override
  String get cancelButton => 'रद्द करें';

  @override
  String get sendFlagButton => 'निशान भेजें';

  @override
  String get entryConfirmedMessage => 'पुष्टि हो गई।';

  @override
  String get entryFlaggedMessage => 'सुधार के लिए चिह्नित किया गया।';

  @override
  String get entryActionFailed =>
      'आपका निर्णय सहेजा नहीं जा सका। कृपया फिर से कोशिश करें।';

  @override
  String get jobTimelineTitle => 'काम का विवरण';

  @override
  String get couldNotLoadTimeline =>
      'काम का विवरण लोड नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get noEntriesYet => 'अभी कोई खाता प्रविष्टि नहीं है';

  @override
  String get noEntriesSubtitle => 'इस काम की प्रविष्टियाँ यहाँ दिखाई देंगी।';

  @override
  String get recordVerified => 'रिकॉर्ड सत्यापित है';

  @override
  String get tamperWarningTitle => 'रिकॉर्ड से छेड़छाड़';

  @override
  String tamperWarningMessage(String entries) {
    return 'सहेजने के बाद बदला गया: $entries';
  }

  @override
  String entryNumberLabel(int entryNo) {
    return 'प्रविष्टि #$entryNo';
  }

  @override
  String wastageSummary(String percent) {
    return '$percent% छीजत';
  }

  @override
  String get statusBothAgreed => '✓✓ दोनों सहमत';

  @override
  String get statusWaitingForKarigar => 'कारीगर की प्रतीक्षा';

  @override
  String get statusWaitingForJeweller => 'ज्वैलर की प्रतीक्षा';

  @override
  String get statusWaitingForBoth => 'दोनों की प्रतीक्षा';

  @override
  String get statusFlagged => '⚑ चिह्नित';

  @override
  String flaggedReasonLabel(String comment) {
    return 'कारण: $comment';
  }

  @override
  String get returnGoldButton => 'वापसी';

  @override
  String get reconcileButton => 'हिसाब मिलान';

  @override
  String get returnScreenTitle => 'वापसी दर्ज करें';

  @override
  String get couldNotLoadJob =>
      'काम का विवरण लोड नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get returnKindLabel => 'क्या वापस किया जा रहा है?';

  @override
  String get returnPiecesOption => 'गहने';

  @override
  String get returnScrapOption => 'छीलन';

  @override
  String get returnNoteLabel => 'टिप्पणी (वैकल्पिक)';

  @override
  String get returnNoteHint => 'उदा. 2 चूड़ियाँ या छीलन';

  @override
  String get saveReturnButton => 'वापसी दर्ज करें';

  @override
  String get returnSavedMessage => 'वापसी दर्ज हो गई। पुष्टि की प्रतीक्षा है।';

  @override
  String saveReturnFailed(String reason) {
    return 'वापसी दर्ज नहीं हो सकी: $reason';
  }

  @override
  String get reconcileScreenTitle => 'हिसाब मिलान';

  @override
  String get couldNotLoadBalance =>
      'हिसाब लोड नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get verdictNoAgreedEntriesTitle => 'अभी कोई सहमत प्रविष्टि नहीं है';

  @override
  String get verdictNoAgreedEntriesSubtitle =>
      'हिसाब निकालने के लिए विवरण में प्रविष्टियों की पुष्टि करें।';

  @override
  String get verdictLooksWrongTitle =>
      'प्रविष्टियाँ जाँचें — दिए गए से अधिक वापस मिला';

  @override
  String get verdictLooksWrongSubtitle =>
      'वापस मिला शुद्ध सोना दिए गए शुद्ध सोने से अधिक है।';

  @override
  String get verdictWithinAllowanceTitle => 'तय छीजत सीमा के भीतर';

  @override
  String get verdictWithinAllowanceSubtitle =>
      'तय सीमा से अधिक सोने का नुकसान नहीं हुआ है।';

  @override
  String verdictExcessTitle(String weight, String purity) {
    return 'अतिरिक्त नुकसान: $weight ($purity)';
  }

  @override
  String verdictExcessSubtitle(String fineWeight, String wastage) {
    return '$wastage सीमा से $fineWeight शुद्ध सोना अधिक';
  }

  @override
  String pendingEntriesNotice(int count) {
    return 'दोनों पक्षों की पुष्टि होने तक $count बाकी प्रविष्टियाँ गिनी नहीं जाएँगी।';
  }

  @override
  String get balanceTableTitle => 'सहमत हिसाब';

  @override
  String get balanceIssuedLabel => 'दिया गया';

  @override
  String get balanceReturnedLabel => 'वापस मिला';

  @override
  String get balanceLossLabel => 'वास्तविक नुकसान';

  @override
  String get balanceAllowanceLabel => 'तय छीजत';

  @override
  String get balanceExcessLabel => 'अतिरिक्त';

  @override
  String get balanceFineColumn => 'शुद्ध सोना';

  @override
  String balanceJobPurityColumn(String purity) {
    return '$purity';
  }

  @override
  String get explanationCardTitle => 'व्याख्या';

  @override
  String get explanationLoadFailed => 'अभी व्याख्या लोड नहीं हो सकी।';

  @override
  String get helpUsSettleButton => 'निपटान में मदद लें';

  @override
  String get helpUsSettleTitle => 'निपटान में मदद';

  @override
  String get disputePositionsLabel => 'दोनों पक्ष';

  @override
  String get disputeOptionsLabel => 'न्यायसंगत विकल्प';

  @override
  String get disputeHelpLoadFailed =>
      'निपटान सहायता लोड नहीं हो सकी। कृपया फिर से कोशिश करें।';

  @override
  String get settlementSectionTitle => 'निपटान';

  @override
  String get settlementChoiceReturnGold => 'कारीगर अतिरिक्त सोना लौटाएगा';

  @override
  String get settlementChoiceDeductLabour => 'मजदूरी से मूल्य काटें';

  @override
  String get settlementChoiceAcceptReason => 'कारण सहित अतिरिक्त स्वीकार करें';

  @override
  String get settlementChoiceNoExcess => 'बिना अतिरिक्त के निपटान करें';

  @override
  String get goldRatePerGramLabel => 'शुद्ध सोने का भाव (₹ / g)';

  @override
  String get goldRatePerGramHint => 'उदा. 8000';

  @override
  String get goldRateInvalid => '0 से अधिक सही सोने का भाव दर्ज करें।';

  @override
  String deductionAmountPreview(String amount) {
    return 'कटौती राशि: $amount';
  }

  @override
  String get settlementNoteLabel => 'कारण या टिप्पणी (वैकल्पिक)';

  @override
  String get settlementReasonRequiredLabel => 'कारण (आवश्यक)';

  @override
  String get settlementNoteHint => 'उदा. बारीक नक्काशी में अधिक घिसाई लगी';

  @override
  String get settlementReasonRequiredError =>
      'कृपया अतिरिक्त स्वीकार करने का कारण लिखें।';

  @override
  String get proposeSettlementButton => 'निपटान प्रस्तावित करें';

  @override
  String get settlementProposedMessage =>
      'निपटान प्रस्तावित किया गया। पुष्टि की प्रतीक्षा है।';

  @override
  String settlementSubmitFailed(String reason) {
    return 'निपटान प्रस्तावित नहीं हो सका: $reason';
  }

  @override
  String get settlementEntryTitle => 'प्रस्तावित निपटान';

  @override
  String get settlementAgreedTitle => 'निपटान सहमत';

  @override
  String settlementDeductionAmount(String amount) {
    return 'राशि: $amount';
  }

  @override
  String get karigarWaitingSectionTitle => 'आपकी पुष्टि के लिए बाकी';

  @override
  String get karigarMyJobsTitle => 'मेरे काम';

  @override
  String get karigarNoJobs => 'अभी कोई काम नहीं है।';

  @override
  String get karigarHomeLoadFailed =>
      'आपकी प्रविष्टियाँ और काम लोड नहीं हो सके। फिर से कोशिश करें।';

  @override
  String get karigarOpenJob => 'काम खोलें';

  @override
  String get resetDemoButton => 'डेमो रीसेट करें';

  @override
  String get resetDemoDialogTitle => 'डेमो रीसेट करें?';

  @override
  String get resetDemoDialogBody =>
      'डेमो काम छिप जाते हैं और कारीगर की पुष्टि के लिए नया A-214 शुरू होता है। बही से कुछ भी मिटाया नहीं जाता।';

  @override
  String get resetDemoConfirm => 'रीसेट करें';

  @override
  String get resetDemoDone => 'डेमो रीसेट हो गया। नया A-214 तैयार है।';

  @override
  String resetDemoFailed(String reason) {
    return 'डेमो रीसेट नहीं हो सका: $reason';
  }

  @override
  String get switchRoleButton => 'भूमिका बदलें';

  @override
  String get themeUseDark => 'डार्क थीम';

  @override
  String get themeUseLight => 'लाइट थीम';

  @override
  String get stepIssued => 'जारी किया';

  @override
  String get stepReturned => 'वापस मिला';

  @override
  String get stepBothConfirmed => 'दोनों ने पुष्टि की';

  @override
  String get stepSettled => 'निपटान हुआ';

  @override
  String get stepDone => 'पूरा';

  @override
  String get stepNow => 'अभी';

  @override
  String get stepNeedsAttention => 'ध्यान दें';

  @override
  String get dashboardOpenJobs => 'खुले काम';

  @override
  String get dashboardGoldOut => 'कारीगरों के पास सोना';

  @override
  String get dashboardGoldOutCaption => 'शुद्ध सोना, सहमत प्रविष्टियाँ';

  @override
  String get dashboardFlagged => 'गलत बताई गई प्रविष्टियाँ';

  @override
  String get dashboardFlaggedChip => 'गलत बताया';

  @override
  String get dashboardJobsTitle => 'काम';

  @override
  String jobStageStep(int step, String stage) {
    return 'चरण $step/4 · $stage';
  }

  @override
  String get timelineOverviewTitle => 'सारांश';

  @override
  String get timelineEntriesTitle => 'समयरेखा';

  @override
  String get partyJeweller => 'ज्वैलर';

  @override
  String partyConfirmed(String party) {
    return '$party ने पुष्टि की';
  }

  @override
  String partyNotYet(String party) {
    return '$party: अभी नहीं';
  }

  @override
  String get verdictOverAllowanceTitle => 'तय छीजत से ज़्यादा';

  @override
  String heroExcessCaption(String purity) {
    return '$purity में अतिरिक्त नुकसान';
  }

  @override
  String get gaugeTitle => 'छीजत की तुलना में नुकसान';

  @override
  String gaugeLossValue(String weight) {
    return 'नुकसान $weight';
  }

  @override
  String gaugeAllowanceValue(String weight) {
    return 'छीजत $weight';
  }

  @override
  String get nothingReturnedTitle => 'अभी कुछ वापस नहीं आया';

  @override
  String get nothingReturnedSubtitle =>
      'वापसी की दोनों के पुष्टि करने के बाद नतीजा दिखेगा।';

  @override
  String nothingReturnedIssued(String weight, String purity) {
    return 'बाहर सोना: $purity का $weight';
  }

  @override
  String get formSectionJob => 'काम का विवरण';

  @override
  String get formSectionTerms => 'सोना और शर्तें';

  @override
  String get formSectionWeight => 'वज़न';

  @override
  String get formSectionReturnKind => 'क्या वापस आ रहा है';

  @override
  String get languageButton => 'भाषा';

  @override
  String get languageSheetTitle => 'भाषा चुनें';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameKn => 'ಕನ್ನಡ';

  @override
  String get languageNameHi => 'हिन्दी';

  @override
  String get languageNameTa => 'தமிழ்';
}
