import 'package:fairgram/data/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Tests and CI run without env.json, so nothing is configured and the app
  // must fall back to the fake repositories instead of starting Supabase.
  test('without env.json nothing is configured', () {
    expect(AppConfig.hasSupabase, isFalse);
    expect(AppConfig.supabaseUrl, isEmpty);
    expect(AppConfig.supabaseAnonKey, isEmpty);
    expect(AppConfig.demoJewellerEmail, isEmpty);
    expect(AppConfig.demoKarigarPassword, isEmpty);
  });
}
