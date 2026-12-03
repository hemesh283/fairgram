import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../l10n/app_localizations.dart';

/// Karigar's home. Placeholder until the confirm cards are built (6 Dec).
/// Karigar screens use big buttons with an icon and a label.
class KarigarHomeScreen extends StatelessWidget {
  const KarigarHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.karigarHomeTitle),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.handyman, size: 72),
              const SizedBox(height: 16),
              Text(strings.comingSoon, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
