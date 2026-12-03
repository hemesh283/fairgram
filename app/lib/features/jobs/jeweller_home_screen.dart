import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../l10n/app_localizations.dart';

/// Jeweller's home. Placeholder until the job list is built (5 Dec).
class JewellerHomeScreen extends StatelessWidget {
  const JewellerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.jewellerHomeTitle),
        actions: [
          TextButton.icon(
            onPressed: () => context.go(AppRoutes.login),
            icon: const Icon(Icons.logout),
            label: Text(strings.logOut),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(strings.comingSoon, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
