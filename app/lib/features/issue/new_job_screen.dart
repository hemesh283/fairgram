import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// New job: pick a karigar and issue gold (task K2).
/// Placeholder from task H1; Karthik builds the real screen.
class NewJobScreen extends StatelessWidget {
  const NewJobScreen({super.key});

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
