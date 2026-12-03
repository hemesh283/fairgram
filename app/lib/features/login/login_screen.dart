import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../l10n/app_localizations.dart';

/// First screen: pick a demo role. No Supabase sign-in yet.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // Keeps the buttons a sensible width in a wide web browser.
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.balance, size: 96, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    strings.appTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.loginTagline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 48),
                  FilledButton.icon(
                    onPressed: () => context.go(AppRoutes.jewellerHome),
                    icon: const Icon(Icons.storefront),
                    label: Text(strings.tryAsJeweller),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.go(AppRoutes.karigarHome),
                    icon: const Icon(Icons.handyman),
                    label: Text(strings.tryAsKarigar),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
