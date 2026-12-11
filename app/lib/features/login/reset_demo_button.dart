import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// "Reset demo": after a yes in a confirmation dialog, archives the demo
/// jobs and starts a fresh A-214 through [DemoRepository]. Nothing is
/// deleted: on Supabase the old entries stay in the ledger, just hidden.
///
/// The dialog says what a reset does, with Cancel / Reset. Success shows a
/// tick and "Demo reset…"; a failure shows the reason from the repository.
/// All labels come from the .arb files (`resetDemo…`).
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
      label: Text(strings.resetDemoButton),
    );
  }

  Future<void> _confirmAndReset(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final strings = AppLocalizations.of(dialogContext);
        return AlertDialog(
          icon: const Icon(Icons.restart_alt, size: 48),
          title: Text(strings.resetDemoDialogTitle),
          content: Text(strings.resetDemoDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.resetDemoConfirm),
            ),
          ],
        );
      },
    );
    if (yes != true || !context.mounted) return;

    final strings = AppLocalizations.of(context);
    onBusy?.call(true);
    Widget message;
    try {
      await ref.read(demoRepositoryProvider).resetDemo();
      message = Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(strings.resetDemoDone)),
        ],
      );
    } catch (error) {
      message = Text(strings.resetDemoFailed('$error'));
    } finally {
      onBusy?.call(false);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: message));
  }
}
