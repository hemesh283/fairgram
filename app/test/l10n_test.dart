import 'package:fairgram/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('English, Kannada and Hindi are supported', () {
    final codes =
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet();
    expect(codes, {'en', 'kn', 'hi'});
  });

  test('every language has the login button text', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final strings = lookupAppLocalizations(locale);
      expect(strings.tryAsJeweller, isNotEmpty, reason: '$locale');
      expect(strings.tryAsKarigar, isNotEmpty, reason: '$locale');
    }
  });

  test('English text', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.tryAsJeweller, 'Try as Jeweller');
    expect(en.tryAsKarigar, 'Try as Karigar');
  });
}
