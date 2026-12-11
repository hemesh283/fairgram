/// The language switch (task L1.1): a globe button with the current
/// language's code ("EN", "KN", ...) on the login screen and in both home
/// app bars. Tapping it opens a sheet that lists every language in its own
/// script, with the current one ticked.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../data/language_choice.dart';
import '../l10n/app_localizations.dart';

/// [code]'s name in its own script, from the `.arb` files (it is the same in
/// every language file).
String languageName(AppLocalizations strings, String code) => switch (code) {
  'kn' => strings.languageNameKn,
  'hi' => strings.languageNameHi,
  'ta' => strings.languageNameTa,
  _ => strings.languageNameEn,
};

/// Globe icon + the language on screen now, at least 56 px.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final current = Localizations.localeOf(context).languageCode;

    return Tooltip(
      message: strings.languageButton,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        onPressed: () => showLanguageSheet(context, ref),
        icon: const Icon(Icons.language),
        label: Text(current.toUpperCase()),
      ),
    );
  }
}

/// Opens the list of languages. Picking one switches every screen at once
/// and remembers it on this device.
Future<void> showLanguageSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final strings = AppLocalizations.of(sheetContext);
      final current = Localizations.localeOf(sheetContext).languageCode;
      final scheme = Theme.of(sheetContext).colorScheme;

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  strings.languageSheetTitle,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
              ),
              for (final code in availableLanguages())
                ListTile(
                  key: ValueKey('language-$code'),
                  minTileHeight: 64,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  selected: code == current,
                  leading: Icon(
                    code == current
                        ? Icons.check_circle
                        : Icons.circle_outlined,
                    color: code == current ? scheme.primary : null,
                  ),
                  title: Text(
                    languageName(strings, code),
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  onTap: () {
                    ref.read(languageChoiceProvider.notifier).choose(code);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}
