import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/theme_toggle.dart';
import 'reset_demo_button.dart';
import 'switch_role_button.dart';

/// First screen: pick a demo role. Signs in through [AuthRepository]: the
/// demo logins in Supabase with env.json, the fake data without it.
/// While someone is still signed in, "Switch role" signs in as the other one.
/// "Reset demo" (after a confirmation) starts the demo again from a fresh A-214.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  /// True while signing in, so a second tap can't start a second login.
  bool _busy = false;

  void _setBusy(bool busy) {
    if (mounted) setState(() => _busy = busy);
  }

  Future<void> _signIn(Role role) async {
    _setBusy(true);
    await signInAndGoHome(context, ref, role);
    _setBusy(false);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              // Scrolls on small phones or large text instead of overflowing.
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  // Keeps the buttons a sensible width in a wide web browser.
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.balance,
                        size: 96,
                        color: theme.colorScheme.primary,
                      ),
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
                        onPressed: _busy ? null : () => _signIn(Role.jeweller),
                        icon: const Icon(Icons.storefront),
                        label: Text(strings.tryAsJeweller),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _busy ? null : () => _signIn(Role.karigar),
                        icon: const Icon(Icons.handyman),
                        label: Text(strings.tryAsKarigar),
                      ),
                      const SizedBox(height: 16),
                      // Stays on screen while busy: it finishes the switch.
                      SwitchRoleButton(enabled: !_busy, onBusy: _setBusy),
                      const SizedBox(height: 8),
                      ResetDemoButton(enabled: !_busy, onBusy: _setBusy),
                      if (_busy) ...[
                        const SizedBox(height: 16),
                        const Center(child: CircularProgressIndicator()),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // On top of the scrolling content, so it can be tapped.
            const Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(8),
                child: ThemeToggleButton(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
