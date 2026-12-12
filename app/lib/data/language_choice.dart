/// The language the person picked with the globe button (task L1.1).
///
/// The screen language is decided in this order:
/// 1. the language picked with the globe button, if any;
/// 2. the logged-in person's profile language;
/// 3. the device's language (English if the app has no text for it).
///
/// The pick is remembered on the device (shared_preferences, which works on
/// Android and web), so it survives a restart. Nothing goes to the database.
/// The same language is sent to the AI calls (explainBalance, disputeHelp,
/// readAloud), so the explanation matches the screen.
library;

import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart' show basicLocaleListResolution;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import 'providers.dart';

/// The key the pick is saved under on the device.
const languagePrefsKey = 'fairgram.language';

/// Every language the picker can offer, in the order it lists them. Only
/// the ones the app has text for (an `.arb` file) are shown.
const pickerLanguages = ['en', 'kn', 'hi', 'ta'];

/// True when the app has screen text for [code] (`en`, `kn`, ...).
bool isSupportedLanguage(String? code) =>
    code != null &&
    AppLocalizations.supportedLocales.any((l) => l.languageCode == code);

/// The languages the picker shows: [pickerLanguages] the app has text for.
List<String> availableLanguages() =>
    pickerLanguages.where(isSupportedLanguage).toList();

/// Reads the saved pick. Called once in `main()` before the app starts, so
/// the first screen is already in the right language. Null when nothing was
/// saved, the saved language is no longer offered, or storage can't be read.
Future<String?> loadSavedLanguage() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(languagePrefsKey);
    return isSupportedLanguage(saved) ? saved : null;
  } catch (_) {
    return null;
  }
}

/// The pick read at startup. `main()` overrides it with
/// [loadSavedLanguage]'s answer; null otherwise (and in tests).
final savedLanguageProvider = Provider<String?>((ref) => null);

/// The language picked with the globe button; null = nothing picked.
class LanguageChoiceNotifier extends Notifier<String?> {
  @override
  String? build() {
    final saved = ref.watch(savedLanguageProvider);
    return isSupportedLanguage(saved) ? saved : null;
  }

  /// Switches every screen to [code] at once and saves it on the device.
  /// If saving fails the screen still switches; it just isn't remembered.
  Future<void> choose(String code) async {
    if (!isSupportedLanguage(code)) return;
    state = code;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(languagePrefsKey, code);
    } catch (_) {
      // No storage (for example a test without fake preferences): ignore.
    }
  }
}

final languageChoiceProvider =
    NotifierProvider<LanguageChoiceNotifier, String?>(
      LanguageChoiceNotifier.new,
    );

/// The device's language as the app would show it: the first device
/// language the app has text for, else English. This is the same rule
/// Flutter uses when the app sets no language of its own.
String deviceLanguage() => basicLocaleListResolution(
  PlatformDispatcher.instance.locales,
  AppLocalizations.supportedLocales,
).languageCode;

/// The language to send to the AI calls: the pick, then the logged-in
/// person's profile language, then the device's language. The same order
/// as the screen text, so the AI answers in the language on screen.
String aiLanguage(WidgetRef ref) => resolveLanguage(
  choice: ref.read(languageChoiceProvider),
  profileLanguage: ref.read(authRepositoryProvider).currentProfile?.language,
);

/// The order behind [aiLanguage], kept separate so it can be tested alone.
String resolveLanguage({String? choice, String? profileLanguage}) {
  if (isSupportedLanguage(choice)) return choice!;
  if (isSupportedLanguage(profileLanguage)) return profileLanguage!;
  return deviceLanguage();
}
