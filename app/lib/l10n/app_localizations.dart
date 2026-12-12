import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('kn'),
    Locale('ta'),
  ];

  /// App name, shown in the title bar and on the login screen.
  ///
  /// In en, this message translates to:
  /// **'FairGram'**
  String get appTitle;

  /// Short line under the app name on the login screen.
  ///
  /// In en, this message translates to:
  /// **'One gold ledger for jeweller and karigar'**
  String get loginTagline;

  /// Login button that opens the demo as the jeweller (shop owner).
  ///
  /// In en, this message translates to:
  /// **'Try as Jeweller'**
  String get tryAsJeweller;

  /// Login button that opens the demo as the karigar (artisan goldsmith).
  ///
  /// In en, this message translates to:
  /// **'Try as Karigar'**
  String get tryAsKarigar;

  /// Title of the jeweller's home screen.
  ///
  /// In en, this message translates to:
  /// **'Jeweller'**
  String get jewellerHomeTitle;

  /// Title of the karigar's home screen.
  ///
  /// In en, this message translates to:
  /// **'Karigar'**
  String get karigarHomeTitle;

  /// Placeholder text on a home screen that is not built yet.
  ///
  /// In en, this message translates to:
  /// **'Jobs will appear here soon.'**
  String get comingSoon;

  /// Button that goes back to the login screen.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// Button to create a new job and issue gold.
  ///
  /// In en, this message translates to:
  /// **'New job'**
  String get newJob;

  /// Title shown on the jeweller home screen when there are no jobs.
  ///
  /// In en, this message translates to:
  /// **'No jobs yet'**
  String get noJobsYet;

  /// Helper text shown below the empty-state title on the jeweller home screen.
  ///
  /// In en, this message translates to:
  /// **'Create a job to issue gold to a karigar.'**
  String get noJobsSubtitle;

  /// Label showing when a job is due.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueDateLabel(String date);

  /// Job status label when gold has been issued and work is in progress.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get jobStatusOpen;

  /// Job status label when a return entry has been agreed.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get jobStatusReturned;

  /// Job status label when the job has been settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get jobStatusSettled;

  /// Badge showing how many entries in a job are waiting for the user to confirm.
  ///
  /// In en, this message translates to:
  /// **'Waiting ({count})'**
  String waitingBadge(int count);

  /// Error message shown when loading the job list fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load jobs. Please try again.'**
  String get couldNotLoadJobs;

  /// Button to retry loading data after an error.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// Error message shown when loading the karigar list fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load karigars. Please try again.'**
  String get couldNotLoadKarigars;

  /// Message shown when the jeweller has no karigars configured.
  ///
  /// In en, this message translates to:
  /// **'No karigars available.'**
  String get noKarigarsYet;

  /// Label for the karigar picker on the new job screen.
  ///
  /// In en, this message translates to:
  /// **'Karigar'**
  String get karigarLabel;

  /// Label for the short job code field (e.g. A-215).
  ///
  /// In en, this message translates to:
  /// **'Job code'**
  String get jobCodeLabel;

  /// Example placeholder for the job code field.
  ///
  /// In en, this message translates to:
  /// **'e.g. A-215'**
  String get jobCodeHint;

  /// Validation error when the job code is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a job code.'**
  String get jobCodeRequired;

  /// Validation error when the job code exceeds 20 characters.
  ///
  /// In en, this message translates to:
  /// **'Job code must be 20 characters or less.'**
  String get jobCodeTooLong;

  /// Label for the job description field.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get jobDescriptionLabel;

  /// Example placeholder for the job description field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gold bangles'**
  String get jobDescriptionHint;

  /// Label for the gold purity chip selector.
  ///
  /// In en, this message translates to:
  /// **'Purity'**
  String get purityLabel;

  /// Chip label for 22K gold (916 parts per thousand).
  ///
  /// In en, this message translates to:
  /// **'22K (916)'**
  String get purity22k;

  /// Chip label for 18K gold (750 parts per thousand).
  ///
  /// In en, this message translates to:
  /// **'18K (750)'**
  String get purity18k;

  /// Chip label for 24K gold (999 parts per thousand).
  ///
  /// In en, this message translates to:
  /// **'24K (999)'**
  String get purity24k;

  /// Label for the agreed wastage percentage field.
  ///
  /// In en, this message translates to:
  /// **'Agreed wastage (%)'**
  String get wastagePercentLabel;

  /// Example placeholder for the wastage percentage field.
  ///
  /// In en, this message translates to:
  /// **'e.g. 3'**
  String get wastagePercentHint;

  /// Validation error when the wastage percentage is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter wastage between 0% and 100% (up to 2 decimals).'**
  String get wastagePercentInvalid;

  /// Label for the optional job due date picker.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get dueDateFieldLabel;

  /// Label for the optional occasion date picker.
  ///
  /// In en, this message translates to:
  /// **'Occasion date (optional)'**
  String get occasionDateFieldLabel;

  /// Placeholder text when an optional date has not been chosen.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get dateNotSet;

  /// Tooltip for the button that clears a chosen date.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDateTooltip;

  /// Label for the issued gold weight input in grams.
  ///
  /// In en, this message translates to:
  /// **'Gold weight (g)'**
  String get goldWeightLabel;

  /// Example placeholder for the gold weight input.
  ///
  /// In en, this message translates to:
  /// **'e.g. 20.000'**
  String get goldWeightHint;

  /// Validation error when typed weight cannot be parsed by the weight engine.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight with up to 3 decimals (e.g. 20.000).'**
  String get goldWeightInvalid;

  /// Validation error when typed gold weight is zero.
  ///
  /// In en, this message translates to:
  /// **'Gold weight must be greater than 0.'**
  String get goldWeightMustBePositive;

  /// Label for the optional stone weight input in grams.
  ///
  /// In en, this message translates to:
  /// **'Stone weight (g, optional)'**
  String get stoneWeightLabel;

  /// Example placeholder for the optional stone weight input.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0.000'**
  String get stoneWeightHint;

  /// Validation error when typed stone weight cannot be parsed.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid stone weight with up to 3 decimals.'**
  String get stoneWeightInvalid;

  /// Validation error when stone weight is greater than gross gold weight.
  ///
  /// In en, this message translates to:
  /// **'Stone weight cannot exceed gold weight.'**
  String get stoneWeightExceedsGold;

  /// Live formatted echo of the typed gross weight using formatMg.
  ///
  /// In en, this message translates to:
  /// **'Weight: {weight}'**
  String enteredWeightPreview(String weight);

  /// Live formatted echo of the typed stone weight using formatMg.
  ///
  /// In en, this message translates to:
  /// **'Stones: {weight}'**
  String stoneWeightPreview(String weight);

  /// Live formatted fine gold calculation using the weight engine.
  ///
  /// In en, this message translates to:
  /// **'Fine gold: {weight}'**
  String fineGoldPreview(String weight);

  /// Primary submit button on the new job screen.
  ///
  /// In en, this message translates to:
  /// **'Create job & issue gold'**
  String get issueGoldButton;

  /// Error banner shown when creating the job fails.
  ///
  /// In en, this message translates to:
  /// **'Could not create job: {reason}'**
  String createJobFailed(String reason);

  /// Error message shown when loading entries waiting for confirmation fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load waiting entries. Please try again.'**
  String get couldNotLoadWaitingEntries;

  /// Empty state title on the karigar home screen when nothing is waiting.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get karigarAllCaughtUp;

  /// Empty state subtitle on the karigar home screen.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting for your confirmation.'**
  String get karigarNoWaitingEntries;

  /// Header label showing the job code and entry number on a confirmation card.
  ///
  /// In en, this message translates to:
  /// **'{jobCode} · Entry #{entryNo}'**
  String jobEntryLabel(String jobCode, int entryNo);

  /// Human-readable label for an issue ledger entry.
  ///
  /// In en, this message translates to:
  /// **'Gold issued'**
  String get entryKindIssue;

  /// Human-readable label for a finished pieces return ledger entry.
  ///
  /// In en, this message translates to:
  /// **'Pieces returned'**
  String get entryKindReturnPiece;

  /// Human-readable label for a scrap return ledger entry.
  ///
  /// In en, this message translates to:
  /// **'Scrap returned'**
  String get entryKindReturnScrap;

  /// Human-readable label for an adjustment ledger entry.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get entryKindAdjustment;

  /// Human-readable label for a settlement ledger entry.
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get entryKindSettlement;

  /// Human-readable label for a labour payment ledger entry.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get entryKindPayment;

  /// Purity label in parts per thousand when not 22K, 18K, or 24K.
  ///
  /// In en, this message translates to:
  /// **'{ppt} ppt'**
  String purityOtherPpt(int ppt);

  /// Button label with play icon to read an entry aloud.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenButton;

  /// Snackbar message shown when the audio summary URL is fetched.
  ///
  /// In en, this message translates to:
  /// **'Voice summary ready.'**
  String get voiceReadyMessage;

  /// Label of the Listen button while the voice summary plays; tapping it stops the audio.
  ///
  /// In en, this message translates to:
  /// **'Playing · tap to stop'**
  String get listenPlayingButton;

  /// Snackbar message shown when fetching the audio summary fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load voice summary. Please try again.'**
  String get listenFailedMessage;

  /// Button label for confirming a ledger entry.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// Button label for flagging a ledger entry as wrong.
  ///
  /// In en, this message translates to:
  /// **'Something\'s wrong'**
  String get flagButton;

  /// Title of the dialog asking why an entry is being flagged.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get flagDialogTitle;

  /// Text field label inside the flag comment dialog.
  ///
  /// In en, this message translates to:
  /// **'Explain what looks wrong'**
  String get flagCommentLabel;

  /// Example hint inside the flag comment dialog.
  ///
  /// In en, this message translates to:
  /// **'e.g. Scale showed 49.500 g'**
  String get flagCommentHint;

  /// Validation error when submitting a flag without a comment.
  ///
  /// In en, this message translates to:
  /// **'Please write what is wrong.'**
  String get flagCommentRequired;

  /// Cancel button in dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// Submit button in the flag comment dialog.
  ///
  /// In en, this message translates to:
  /// **'Send flag'**
  String get sendFlagButton;

  /// Snackbar shown after confirming an entry.
  ///
  /// In en, this message translates to:
  /// **'Confirmed.'**
  String get entryConfirmedMessage;

  /// Snackbar shown after flagging an entry.
  ///
  /// In en, this message translates to:
  /// **'Flagged for correction.'**
  String get entryFlaggedMessage;

  /// Snackbar shown when confirming or flagging an entry fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save your decision. Please try again.'**
  String get entryActionFailed;

  /// Fallback title in the app bar of the job timeline screen.
  ///
  /// In en, this message translates to:
  /// **'Job timeline'**
  String get jobTimelineTitle;

  /// Error message shown when loading a job's timeline fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load job timeline. Please try again.'**
  String get couldNotLoadTimeline;

  /// Empty state title on the job timeline when there are no entries.
  ///
  /// In en, this message translates to:
  /// **'No ledger entries yet'**
  String get noEntriesYet;

  /// Empty state subtitle on the job timeline.
  ///
  /// In en, this message translates to:
  /// **'Entries for this job will appear here.'**
  String get noEntriesSubtitle;

  /// Small green badge shown when no tampering is detected in the job's hash chain.
  ///
  /// In en, this message translates to:
  /// **'Record verified'**
  String get recordVerified;

  /// Title of the red warning banner when tampered entry numbers are returned.
  ///
  /// In en, this message translates to:
  /// **'Record tampered'**
  String get tamperWarningTitle;

  /// Details inside the tamper warning banner listing affected entry numbers.
  ///
  /// In en, this message translates to:
  /// **'Changed after saving: {entries}'**
  String tamperWarningMessage(String entries);

  /// Entry number label on a timeline card.
  ///
  /// In en, this message translates to:
  /// **'Entry #{entryNo}'**
  String entryNumberLabel(int entryNo);

  /// Short summary of agreed wastage percentage in the job header.
  ///
  /// In en, this message translates to:
  /// **'{percent}% wastage'**
  String wastageSummary(String percent);

  /// Status badge when both jeweller and karigar confirmed an entry.
  ///
  /// In en, this message translates to:
  /// **'✓✓ Both agreed'**
  String get statusBothAgreed;

  /// Status badge when the jeweller confirmed and the karigar still needs to decide.
  ///
  /// In en, this message translates to:
  /// **'Waiting for karigar'**
  String get statusWaitingForKarigar;

  /// Status badge when the karigar confirmed and the jeweller still needs to decide.
  ///
  /// In en, this message translates to:
  /// **'Waiting for jeweller'**
  String get statusWaitingForJeweller;

  /// Status badge when neither party has confirmed an entry yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for both'**
  String get statusWaitingForBoth;

  /// Status badge when one party flagged an entry as wrong.
  ///
  /// In en, this message translates to:
  /// **'⚑ Flagged'**
  String get statusFlagged;

  /// Displays the comment explaining why an entry was flagged.
  ///
  /// In en, this message translates to:
  /// **'Reason: {comment}'**
  String flaggedReasonLabel(String comment);

  /// Button on the job timeline that opens the return gold screen.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnGoldButton;

  /// Button on the job timeline that opens the reconcile and settlement screen.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get reconcileButton;

  /// App bar title on the return gold screen.
  ///
  /// In en, this message translates to:
  /// **'Record return'**
  String get returnScreenTitle;

  /// Error message shown when loading the job summary fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load job details. Please try again.'**
  String get couldNotLoadJob;

  /// Label above the pieces vs scrap selector on the return screen.
  ///
  /// In en, this message translates to:
  /// **'What is being returned?'**
  String get returnKindLabel;

  /// Option label for returning finished jewellery pieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get returnPiecesOption;

  /// Option label for returning scrap gold and filings.
  ///
  /// In en, this message translates to:
  /// **'Scrap'**
  String get returnScrapOption;

  /// Label for the optional note on the return screen.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get returnNoteLabel;

  /// Example hint for the note field on the return screen.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2 bangles or filings'**
  String get returnNoteHint;

  /// Primary submit button on the return screen.
  ///
  /// In en, this message translates to:
  /// **'Record return'**
  String get saveReturnButton;

  /// Snackbar message shown after recording a return entry.
  ///
  /// In en, this message translates to:
  /// **'Return recorded. Waiting for confirmation.'**
  String get returnSavedMessage;

  /// Error banner shown when recording a return entry fails.
  ///
  /// In en, this message translates to:
  /// **'Could not record return: {reason}'**
  String saveReturnFailed(String reason);

  /// App bar title on the reconcile and settlement screen.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get reconcileScreenTitle;

  /// Error message shown when loading a job balance fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load balance. Please try again.'**
  String get couldNotLoadBalance;

  /// Verdict title when no ledger entries have been confirmed by both parties.
  ///
  /// In en, this message translates to:
  /// **'No agreed entries yet'**
  String get verdictNoAgreedEntriesTitle;

  /// Verdict subtitle when no ledger entries have been confirmed by both parties.
  ///
  /// In en, this message translates to:
  /// **'Confirm entries on the timeline to calculate the balance.'**
  String get verdictNoAgreedEntriesSubtitle;

  /// Red verdict title when returned fine gold exceeds issued fine gold.
  ///
  /// In en, this message translates to:
  /// **'Check entries — more returned than issued'**
  String get verdictLooksWrongTitle;

  /// Red verdict subtitle explaining why the numbers look wrong.
  ///
  /// In en, this message translates to:
  /// **'Returned fine gold is more than issued fine gold.'**
  String get verdictLooksWrongSubtitle;

  /// Green verdict title when gold loss is within the agreed allowance.
  ///
  /// In en, this message translates to:
  /// **'Within agreed wastage'**
  String get verdictWithinAllowanceTitle;

  /// Green verdict subtitle when there is no excess loss.
  ///
  /// In en, this message translates to:
  /// **'No excess gold loss beyond the agreed allowance.'**
  String get verdictWithinAllowanceSubtitle;

  /// Warning verdict title showing excess loss in the job purity.
  ///
  /// In en, this message translates to:
  /// **'Excess loss: {weight} ({purity})'**
  String verdictExcessTitle(String weight, String purity);

  /// Warning verdict subtitle showing excess fine gold above the agreed wastage.
  ///
  /// In en, this message translates to:
  /// **'{fineWeight} fine gold above the {wastage} allowance'**
  String verdictExcessSubtitle(String fineWeight, String wastage);

  /// Notice on the reconcile screen when there are unconfirmed entries.
  ///
  /// In en, this message translates to:
  /// **'{count} pending entries are not counted until both sides confirm.'**
  String pendingEntriesNotice(int count);

  /// Heading for the fine gold and job purity balance breakdown card.
  ///
  /// In en, this message translates to:
  /// **'Agreed balance'**
  String get balanceTableTitle;

  /// Row label for issued gold in the balance table.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get balanceIssuedLabel;

  /// Row label for returned gold in the balance table.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get balanceReturnedLabel;

  /// Row label for actual gold loss in the balance table.
  ///
  /// In en, this message translates to:
  /// **'Actual loss'**
  String get balanceLossLabel;

  /// Row label for agreed wastage allowance in the balance table.
  ///
  /// In en, this message translates to:
  /// **'Agreed allowance'**
  String get balanceAllowanceLabel;

  /// Row label for excess loss beyond allowance in the balance table.
  ///
  /// In en, this message translates to:
  /// **'Excess'**
  String get balanceExcessLabel;

  /// Column header for fine gold weights in the balance table.
  ///
  /// In en, this message translates to:
  /// **'Fine gold'**
  String get balanceFineColumn;

  /// Column header for weights converted to the job's purity.
  ///
  /// In en, this message translates to:
  /// **'{purity}'**
  String balanceJobPurityColumn(String purity);

  /// Title of the AI plain-language explanation card on the reconcile screen.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanationCardTitle;

  /// Fallback text when explainBalance fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load explanation right now.'**
  String get explanationLoadFailed;

  /// Button that asks the AI assistant for dispute options.
  ///
  /// In en, this message translates to:
  /// **'Help us settle'**
  String get helpUsSettleButton;

  /// Heading of the AI dispute help card.
  ///
  /// In en, this message translates to:
  /// **'Help us settle'**
  String get helpUsSettleTitle;

  /// Subheading for each side's position in the dispute help card.
  ///
  /// In en, this message translates to:
  /// **'Both sides'**
  String get disputePositionsLabel;

  /// Subheading for fair settlement options in the dispute help card.
  ///
  /// In en, this message translates to:
  /// **'Fair options'**
  String get disputeOptionsLabel;

  /// Error message when disputeHelp fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load settlement help. Please try again.'**
  String get disputeHelpLoadFailed;

  /// Heading for the settlement proposal section.
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get settlementSectionTitle;

  /// Settlement choice where the karigar returns the excess gold.
  ///
  /// In en, this message translates to:
  /// **'Karigar returns extra gold'**
  String get settlementChoiceReturnGold;

  /// Settlement choice where the excess gold value is deducted from labour.
  ///
  /// In en, this message translates to:
  /// **'Deduct value from labour'**
  String get settlementChoiceDeductLabour;

  /// Settlement choice where the jeweller accepts the excess with a written reason.
  ///
  /// In en, this message translates to:
  /// **'Accept excess with reason'**
  String get settlementChoiceAcceptReason;

  /// Settlement choice when the job is within the wastage allowance.
  ///
  /// In en, this message translates to:
  /// **'Settle with no excess'**
  String get settlementChoiceNoExcess;

  /// Label for the 24K fine gold rate input used to value excess gold.
  ///
  /// In en, this message translates to:
  /// **'Fine gold rate (₹ / g)'**
  String get goldRatePerGramLabel;

  /// Example placeholder for the fine gold rate input.
  ///
  /// In en, this message translates to:
  /// **'e.g. 8000'**
  String get goldRatePerGramHint;

  /// Validation error when the fine gold rate is missing or invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid gold rate greater than 0.'**
  String get goldRateInvalid;

  /// Preview of the deduction amount computed by weight_engine.valuePaise.
  ///
  /// In en, this message translates to:
  /// **'Deduction amount: {amount}'**
  String deductionAmountPreview(String amount);

  /// Label for an optional settlement note.
  ///
  /// In en, this message translates to:
  /// **'Reason or note (optional)'**
  String get settlementNoteLabel;

  /// Label for the settlement note when accepting excess requires a reason.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get settlementReasonRequiredLabel;

  /// Example hint for the settlement note field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Heavy filigree needed extra filing'**
  String get settlementNoteHint;

  /// Validation error when accepting excess without writing a reason.
  ///
  /// In en, this message translates to:
  /// **'Please write a reason for accepting the excess.'**
  String get settlementReasonRequiredError;

  /// Primary submit button to propose a settlement entry.
  ///
  /// In en, this message translates to:
  /// **'Propose settlement'**
  String get proposeSettlementButton;

  /// Snackbar message shown after proposing a settlement.
  ///
  /// In en, this message translates to:
  /// **'Settlement proposed. Waiting for confirmation.'**
  String get settlementProposedMessage;

  /// Error banner shown when proposing a settlement fails.
  ///
  /// In en, this message translates to:
  /// **'Could not propose settlement: {reason}'**
  String settlementSubmitFailed(String reason);

  /// Title of the card showing an existing pending or flagged settlement entry.
  ///
  /// In en, this message translates to:
  /// **'Proposed settlement'**
  String get settlementEntryTitle;

  /// Title of the card showing a settlement confirmed by both parties.
  ///
  /// In en, this message translates to:
  /// **'Settlement agreed'**
  String get settlementAgreedTitle;

  /// Formatted rupee amount on a settlement entry card.
  ///
  /// In en, this message translates to:
  /// **'Amount: {amount}'**
  String settlementDeductionAmount(String amount);

  /// Karigar home: heading above the entries he still has to confirm or flag.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get karigarWaitingSectionTitle;

  /// Karigar home: heading above the list of all his jobs.
  ///
  /// In en, this message translates to:
  /// **'My jobs'**
  String get karigarMyJobsTitle;

  /// Karigar home: shown under My jobs when he has no jobs.
  ///
  /// In en, this message translates to:
  /// **'No jobs yet.'**
  String get karigarNoJobs;

  /// Karigar home: error when his waiting entries or his jobs could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load your entries and jobs. Please try again.'**
  String get karigarHomeLoadFailed;

  /// Karigar home: label on a job card; tapping the card opens the job's timeline.
  ///
  /// In en, this message translates to:
  /// **'Open job'**
  String get karigarOpenJob;

  /// Login screen button that starts the demo again with a fresh job A-214.
  ///
  /// In en, this message translates to:
  /// **'Reset demo'**
  String get resetDemoButton;

  /// Title of the dialog asking for a yes before resetting the demo.
  ///
  /// In en, this message translates to:
  /// **'Reset the demo?'**
  String get resetDemoDialogTitle;

  /// Body of the reset-demo dialog: what the reset does.
  ///
  /// In en, this message translates to:
  /// **'The demo jobs are hidden and a fresh A-214 starts, waiting for the karigar. Nothing is deleted from the ledger.'**
  String get resetDemoDialogBody;

  /// Button in the reset-demo dialog that starts the reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetDemoConfirm;

  /// Message after the demo was reset.
  ///
  /// In en, this message translates to:
  /// **'Demo reset. A fresh A-214 is ready.'**
  String get resetDemoDone;

  /// Message when the reset failed; reason is the error text.
  ///
  /// In en, this message translates to:
  /// **'Could not reset the demo: {reason}'**
  String resetDemoFailed(String reason);

  /// App-bar button on both home screens: signs in as the other demo role.
  ///
  /// In en, this message translates to:
  /// **'Switch role'**
  String get switchRoleButton;

  /// Theme switch in the app bar: turns on the dark look.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get themeUseDark;

  /// Theme switch in the app bar: turns on the light look.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get themeUseLight;

  /// Job progress step 1: gold issued to the karigar.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get stepIssued;

  /// Job progress step 2: pieces or scrap returned and agreed.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get stepReturned;

  /// Job progress step 3: every entry confirmed by jeweller and karigar.
  ///
  /// In en, this message translates to:
  /// **'Both confirmed'**
  String get stepBothConfirmed;

  /// Job progress step 4: the settlement is agreed.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get stepSettled;

  /// Read by screen readers after a finished progress step.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get stepDone;

  /// Read by screen readers after the current progress step.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get stepNow;

  /// Read by screen readers after the current progress step when an entry is flagged.
  ///
  /// In en, this message translates to:
  /// **'needs attention'**
  String get stepNeedsAttention;

  /// Dashboard tile: number of jobs not settled yet.
  ///
  /// In en, this message translates to:
  /// **'Open jobs'**
  String get dashboardOpenJobs;

  /// Dashboard tile: fine gold issued and not yet returned, across unsettled jobs.
  ///
  /// In en, this message translates to:
  /// **'Gold out with karigars'**
  String get dashboardGoldOut;

  /// Caption under the gold-out number: it is pure gold and counts only entries both confirmed.
  ///
  /// In en, this message translates to:
  /// **'fine gold, agreed entries'**
  String get dashboardGoldOutCaption;

  /// Dashboard tile: number of entries someone marked as wrong.
  ///
  /// In en, this message translates to:
  /// **'Entries flagged'**
  String get dashboardFlagged;

  /// Chip on a job card when one of its entries is marked as wrong.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get dashboardFlaggedChip;

  /// Heading above the list of job cards on the jeweller dashboard.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get dashboardJobsTitle;

  /// Line under the progress bar on a job card, e.g. Step 2 of 4 · Returned.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 4 · {stage}'**
  String jobStageStep(int step, String stage);

  /// Section heading on the job timeline: the job at a glance.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get timelineOverviewTitle;

  /// Section heading on the job timeline: the list of entries in order.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineEntriesTitle;

  /// The jeweller, in the who-confirmed line of an entry.
  ///
  /// In en, this message translates to:
  /// **'Jeweller'**
  String get partyJeweller;

  /// On an entry: this person has confirmed it.
  ///
  /// In en, this message translates to:
  /// **'{party} confirmed'**
  String partyConfirmed(String party);

  /// On an entry: this person has not confirmed it yet.
  ///
  /// In en, this message translates to:
  /// **'{party}: not yet'**
  String partyNotYet(String party);

  /// Reconcile result when the loss is more than the agreed wastage allows.
  ///
  /// In en, this message translates to:
  /// **'Over the agreed wastage'**
  String get verdictOverAllowanceTitle;

  /// Caption under the big excess number on Reconcile, e.g. Excess loss in 22K.
  ///
  /// In en, this message translates to:
  /// **'Excess loss in {purity}'**
  String heroExcessCaption(String purity);

  /// Title of the gauge comparing the actual loss with the agreed allowance.
  ///
  /// In en, this message translates to:
  /// **'Loss against allowance'**
  String get gaugeTitle;

  /// The actual loss in fine gold on the gauge.
  ///
  /// In en, this message translates to:
  /// **'Loss {weight}'**
  String gaugeLossValue(String weight);

  /// The agreed allowance in fine gold, under the gauge's middle mark.
  ///
  /// In en, this message translates to:
  /// **'Allowance {weight}'**
  String gaugeAllowanceValue(String weight);

  /// Reconcile before any return is agreed by both sides.
  ///
  /// In en, this message translates to:
  /// **'Nothing returned yet'**
  String get nothingReturnedTitle;

  /// Explains why no result is shown yet on Reconcile.
  ///
  /// In en, this message translates to:
  /// **'The result appears once a return is confirmed by both of you.'**
  String get nothingReturnedSubtitle;

  /// Agreed gold issued on this job, shown while nothing is returned yet.
  ///
  /// In en, this message translates to:
  /// **'Gold out: {weight} of {purity}'**
  String nothingReturnedIssued(String weight, String purity);

  /// Form section: karigar, job code and description.
  ///
  /// In en, this message translates to:
  /// **'Job details'**
  String get formSectionJob;

  /// Form section: purity, wastage and dates.
  ///
  /// In en, this message translates to:
  /// **'Gold and terms'**
  String get formSectionTerms;

  /// Form section: gold and stone weight with the live fine gold preview.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get formSectionWeight;

  /// Return form section: pieces or scrap, and purity.
  ///
  /// In en, this message translates to:
  /// **'What is coming back'**
  String get formSectionReturnKind;

  /// Globe button on the login screen and home app bars that opens the language list. Tooltip and screen-reader label.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageButton;

  /// Heading of the language list.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get languageSheetTitle;

  /// A language's name written in its own script; the same in every language file.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEn;

  /// A language's name written in its own script; the same in every language file.
  ///
  /// In en, this message translates to:
  /// **'ಕನ್ನಡ'**
  String get languageNameKn;

  /// A language's name written in its own script; the same in every language file.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageNameHi;

  /// A language's name written in its own script; the same in every language file.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get languageNameTa;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'kn', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
