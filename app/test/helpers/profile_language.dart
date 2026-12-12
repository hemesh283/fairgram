// Since P1.3 the screen language follows the logged-in profile, and the
// device's language is only used before login. The demo karigar's profile
// is Kannada, so a test that signs in as him would see Kannada screens.
//
// Screen tests check text in one language: English by default, or the
// language they set with `tester.platformDispatcher.localesTestValue`.
// [speakDeviceLanguage] gives both demo profiles that language, so the
// language a test checks is the one the app really shows. The switching
// itself is tested in `test/app_locale_test.dart`.

import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gives both demo profiles in [store] the test device's language and
/// returns [store].
FakeStore speakDeviceLanguage(FakeStore store) {
  final code = TestWidgetsFlutterBinding
      .instance
      .platformDispatcher
      .locales
      .first
      .languageCode;
  final language = const {'en', 'kn', 'hi', 'ta'}.contains(code) ? code : 'en';
  for (final id in [demoJewellerId, demoKarigarId]) {
    final p = store.profiles[id]!;
    store.profiles[id] = Profile(
      id: p.id,
      role: p.role,
      name: p.name,
      language: language,
    );
  }
  return store;
}
