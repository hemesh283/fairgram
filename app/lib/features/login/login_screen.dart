import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/app_card.dart';
import '../../widgets/fairgram_mark.dart';
import '../../widgets/language_button.dart';
import '../../widgets/theme_toggle.dart';
import 'reset_demo_button.dart';
import 'switch_role_button.dart';

/// First screen: pick a demo role. Signs in through [AuthRepository]: the
/// demo logins in Supabase with env.json, the fake data without it.
/// While someone is still signed in, "Switch role" signs in as the other one.
/// "Reset demo" (after a confirmation) starts the demo again from a fresh A-214.
///
/// The look (P2.3a): layered gold light behind the FairGram mark, the name
/// and tagline, then one card holding the two demo buttons. On opening, the
/// mark and the card fade and rise into place in under 400 ms; with the
/// device's "reduce motion" setting on, everything simply appears.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  /// True while signing in, so a second tap can't start a second login.
  bool _busy = false;

  /// Drives the entrance: 0 = hidden, 1 = in place. Under 400 ms.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: entranceDuration,
  );

  /// How long the entrance takes.
  static const entranceDuration = Duration(milliseconds: 380);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entrance.isDismissed) {
      // Reduced motion: no animation, everything is already in place.
      if (MediaQuery.disableAnimationsOf(context)) {
        _entrance.value = 1;
      } else {
        _entrance.forward();
      }
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _setBusy(bool busy) {
    if (mounted) setState(() => _busy = busy);
  }

  Future<void> _signIn(Role role) async {
    _setBusy(true);
    await signInAndGoHome(context, ref, role);
    _setBusy(false);
  }

  /// Fades [child] in and lifts it 24 px, between [start] and [end] of the
  /// entrance (fractions of it), so the parts arrive one after another.
  Widget _rise(double start, double end, Widget child) {
    final curve = CurvedAnimation(
      parent: _entrance,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final signedIn = ref.read(authRepositoryProvider).currentProfile != null;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _GoldBackdrop()),
          SafeArea(
            child: Stack(
              children: [
                Center(
                  // Scrolls on small phones or large text instead of
                  // overflowing.
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                    child: ConstrainedBox(
                      // Keeps the buttons a sensible width in a wide browser.
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _rise(
                            0,
                            0.7,
                            Column(
                              children: [
                                ScaleTransition(
                                  scale: Tween(begin: 0.85, end: 1.0).animate(
                                    CurvedAnimation(
                                      parent: _entrance,
                                      curve: Curves.easeOutBack,
                                    ),
                                  ),
                                  child: const _GlowingMark(),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  strings.appTitle,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.displaySmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  strings.loginTagline,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 36),
                          _rise(
                            0.25,
                            1,
                            AppCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  GoldButton(
                                    onPressed: _busy
                                        ? null
                                        : () => _signIn(Role.jeweller),
                                    icon: Icons.storefront,
                                    label: strings.tryAsJeweller,
                                  ),
                                  const SizedBox(height: 14),
                                  GoldButton(
                                    onPressed: _busy
                                        ? null
                                        : () => _signIn(Role.karigar),
                                    icon: Icons.handyman,
                                    label: strings.tryAsKarigar,
                                  ),
                                  // Shown only while someone is still signed in. Stays on
                                  // screen while busy: it finishes the switch.
                                  if (signedIn) ...[
                                    const SizedBox(height: 14),
                                    SwitchRoleButton(
                                      enabled: !_busy,
                                      onBusy: _setBusy,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [LanguageButton(), ThemeToggleButton()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The layered gold light behind the login screen: a soft gold glow from
/// the top, a fainter warm one from the bottom corner, over the page
/// colour. Built from the theme, so it suits light and dark.
class _GoldBackdrop extends StatelessWidget {
  const _GoldBackdrop();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final gold = scheme.primary;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [scheme.surfaceContainerLowest, scheme.surface],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -1.1),
            radius: 1.1,
            colors: [
              gold.withValues(alpha: dark ? 0.32 : 0.26),
              gold.withValues(alpha: 0),
            ],
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(1.2, 1.2),
              radius: 1.0,
              colors: [
                gold.withValues(alpha: dark ? 0.16 : 0.14),
                gold.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The mark with a soft gold halo behind it.
class _GlowingMark extends StatelessWidget {
  const _GlowingMark();

  @override
  Widget build(BuildContext context) {
    final gold = Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: gold.withValues(alpha: 0.45),
            blurRadius: 48,
            spreadRadius: 4,
          ),
        ],
      ),
      child: const FairGramMark(size: 104),
    );
  }
}
