import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// One job's timeline: every entry and both parties' decisions (task K4).
/// Placeholder from task H1; Karthik builds the real screen.
class JobTimelineScreen extends StatelessWidget {
  const JobTimelineScreen({super.key, required this.jobId});

  /// The job this screen is about, from the `/job/:id` address.
  final String jobId;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(strings.appTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(strings.comingSoon, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
