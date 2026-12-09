import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('kn'),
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
      <String>['en', 'hi', 'kn'].contains(locale.languageCode);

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
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
