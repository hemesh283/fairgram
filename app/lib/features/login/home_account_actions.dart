import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/language_button.dart';
import '../../widgets/theme_toggle.dart';
import 'switch_role_button.dart';

/// Signs out and goes back to the login screen.
Future<void> logOutToLogin(BuildContext context, WidgetRef ref) async {
  await ref.read(authRepositoryProvider).signOut();
  if (context.mounted) context.go(AppRoutes.login);
}

enum _AccountAction { theme, switchRole, logOut }

/// The buttons in both home screens' app bars: the globe language button,
/// the sun/moon theme switch,
/// "Switch role" and "Log out", each an icon with a label (the theme switch's
/// label is its tooltip on a wide screen).
///
/// On a wide screen (600 px or more) both are shown in the bar. On a phone
/// they don't fit next to the title in Kannada or Hindi, so they sit in a
/// ⋮ menu, still with icon and label, each row 56 px tall. The language
/// button stays in the bar on every width, so the language can always be
/// changed with one tap.
class HomeAccountActions extends ConsumerWidget {
  const HomeAccountActions({super.key});

  /// Below this width the actions move into the ⋮ menu.
  static const wideBreakpoint = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final me = ref.read(authRepositoryProvider).currentProfile;
    final canSwitch = me != null;
    final tryAsOther = me == null
        ? ''
        : otherRole(me.role) == Role.jeweller
        ? strings.tryAsJeweller
        : strings.tryAsKarigar;

    if (MediaQuery.sizeOf(context).width >= wideBreakpoint) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const LanguageButton(),
          const ThemeToggleButton(),
          if (canSwitch)
            Tooltip(
              message: tryAsOther,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(minTouchTarget, minTouchTarget),
                ),
                onPressed: () => switchToOtherRole(context, ref),
                icon: const Icon(Icons.swap_horiz),
                label: Text(strings.switchRoleButton),
              ),
            ),
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(minTouchTarget, minTouchTarget),
            ),
            onPressed: () => logOutToLogin(context, ref),
            icon: const Icon(Icons.logout),
            label: Text(strings.logOut),
          ),
        ],
      );
    }

    final menu = PopupMenuButton<_AccountAction>(
      icon: const Icon(Icons.more_vert),
      // 24 px icon + 2 × 16 px padding = a 56 px touch target.
      padding: const EdgeInsets.all(16),
      onSelected: (action) => switch (action) {
        _AccountAction.theme =>
          ref.read(themeModeProvider.notifier).toggleFrom(brightness),
        _AccountAction.switchRole => switchToOtherRole(context, ref),
        _AccountAction.logOut => logOutToLogin(context, ref),
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _AccountAction.theme,
          height: minTouchTarget,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(themeToggleIcon(brightness)),
            title: Text(themeToggleLabel(strings, brightness)),
          ),
        ),
        if (canSwitch)
          PopupMenuItem(
            value: _AccountAction.switchRole,
            height: minTouchTarget,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.swap_horiz),
              title: Text(strings.switchRoleButton),
              subtitle: Text(tryAsOther),
            ),
          ),
        PopupMenuItem(
          value: _AccountAction.logOut,
          height: minTouchTarget,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout),
            title: Text(strings.logOut),
          ),
        ),
      ],
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [const LanguageButton(), menu],
    );
  }
}
