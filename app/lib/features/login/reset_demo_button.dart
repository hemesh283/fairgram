import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// "Reset demo": after a yes in a confirmation dialog, archives the demo
/// jobs and starts a fresh A-214 through [DemoRepository]. Nothing is
/// deleted: on Supabase the old entries stay in the ledger, just hidden.
///
/// Temporary labels until Karthik adds the Reset demo strings to the .arb
/// files: the button says "Try again" (retry), and the dialog shows a reset
/// icon with Cancel / Confirm. Success shows a tick; a failure shows the
/// reason from the repository.
class ResetDemoButton extends ConsumerWidget {
  const ResetDemoButton({super.key, this.enabled = true, this.onBusy});

  final bool enabled;

  /// Called with true when the reset starts and false when it ends, so the
  /// screen can disable its other buttons and show a spinner meanwhile.
  final ValueChanged<bool>? onBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    return TextButton.icon(
      // Big enough to tap, like the other demo buttons.
      style: TextButton.styleFrom(
        minimumSize: const Size(minTouchTarget, minTouchTarget),
      ),
      onPressed: enabled ? () => _confirmAndReset(context, ref) : null,
      icon: const Icon(Icons.restart_alt),
      label: Text(strings.retry),
    );
  }

  Future<void> _confirmAndReset(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final strings = AppLocalizations.of(dialogContext);
        return AlertDialog(
          icon: const Icon(Icons.restart_alt, size: 48),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.confirmButton),
            ),
          ],
        );
      },
    );
    if (yes != true || !context.mounted) return;

    onBusy?.call(true);
    Widget message;
    try {
      await ref.read(demoRepositoryProvider).resetDemo();
      message = const Icon(Icons.check_circle, color: Colors.white);
    } catch (error) {
      message = Text('$error');
    } finally {
      onBusy?.call(false);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: message));
  }
}
