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
}
