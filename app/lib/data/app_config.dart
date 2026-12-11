/// Settings read at build time from `app/env.json`:
///
///     flutter run --dart-define-from-file=env.json
///
/// `env.json` is git-ignored; `env.example.json` shows its shape. Without it
/// (CI, tests, Karthik building screens) every value is empty, Supabase is
/// not started, and the app runs on the fake repositories.
///
/// Only the Supabase URL, the publishable (anon) key and the two demo logins
/// belong here. They all end up inside the app, so no secret key ever does.
library;

class AppConfig {
  const AppConfig._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Supabase now calls this the "publishable key". Safe in the app: it
  /// gives no rights by itself; row level security decides what each
  /// logged-in person can see.
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static const demoJewellerEmail =
      String.fromEnvironment('DEMO_JEWELLER_EMAIL');
  static const demoJewellerPassword =
      String.fromEnvironment('DEMO_JEWELLER_PASSWORD');
  static const demoKarigarEmail = String.fromEnvironment('DEMO_KARIGAR_EMAIL');
  static const demoKarigarPassword =
      String.fromEnvironment('DEMO_KARIGAR_PASSWORD');

  /// The voice switch: shows or hides the karigar's "Listen" button.
  /// Off until Sarvam text-to-speech (H5) is wired in; the button's code
  /// and tests stay. Tests flip it with
  /// `voiceEnabledProvider.overrideWithValue(true)`.
  static const voiceEnabled = false;

  /// True when the app was started with a filled-in `env.json`.
  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
