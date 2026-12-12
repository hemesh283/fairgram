import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// The other demo role.
Role otherRole(Role role) =>
    role == Role.jeweller ? Role.karigar : Role.jeweller;

/// The home screen of [role].
String homeOf(Role role) =>
    role == Role.jeweller ? AppRoutes.jewellerHome : AppRoutes.karigarHome;

/// Signs in as the demo [role] and opens their home screen. On failure
/// (no internet, wrong password in env.json) shows the error and stays.
Future<void> signInAndGoHome(
  BuildContext context,
  WidgetRef ref,
  Role role,
) async {
  try {
    await ref.read(authRepositoryProvider).signInAsDemo(role);
    if (context.mounted) context.go(homeOf(role));
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$error')));
  }
}

/// Signs out, then back in as the other demo role, and opens that role's
/// home. Used by [SwitchRoleButton] on the login screen and by the "Switch
/// role" action in the home screens' app bars (`HomeAccountActions`).
Future<void> switchToOtherRole(BuildContext context, WidgetRef ref) async {
  final me = ref.read(authRepositoryProvider).currentProfile;
  if (me == null) return;
  await ref.read(authRepositoryProvider).signOut();
  if (context.mounted) await signInAndGoHome(context, ref, otherRole(me.role));
}

/// "Switch role" on the login screen: so one phone can play both sides of
/// the demo. Shown only while someone is signed in, labelled "Try as" plus
/// the other role.
class SwitchRoleButton extends ConsumerWidget {
  const SwitchRoleButton({super.key, this.enabled = true, this.onBusy});

  final bool enabled;

  /// Called with true when switching starts and false when it ends, so the
  /// screen can disable its other buttons meanwhile.
  final ValueChanged<bool>? onBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final me = ref.read(authRepositoryProvider).currentProfile;
    if (me == null) return const SizedBox.shrink();
    final other = otherRole(me.role);

    return OutlinedButton.icon(
      // Big enough to tap, like the other demo buttons.
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(minTouchTarget, minTouchTarget),
      ),
      onPressed: !enabled
          ? null
          : () async {
              onBusy?.call(true);
              await switchToOtherRole(context, ref);
              onBusy?.call(false);
            },
      icon: const Icon(Icons.swap_horiz),
      label: Text(
        other == Role.jeweller ? strings.tryAsJeweller : strings.tryAsKarigar,
      ),
    );
  }
}
