/// The one place that decides which repositories the app uses.
///
/// Screens only ever `ref.watch` or `ref.read` the five repository providers
/// below. They never create a repository themselves, so switching from fake
/// to real data changes nothing in any screen.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_config.dart';
import 'fake_repositories.dart';
import 'repositories.dart';
import 'supabase_repositories.dart';

/// The switch: true = fake demo data in memory, false = Supabase.
/// Real when the app was started with a filled-in `env.json`
/// (`flutter run --dart-define-from-file=env.json`); fake otherwise, which
/// is what tests, CI and screen-building in Chrome get.
/// Tests can override it with `useFakeDataProvider.overrideWithValue(...)`.
final useFakeDataProvider = Provider<bool>((ref) => !AppConfig.hasSupabase);

/// Whether the karigar sees the "Listen" (read aloud) button.
/// Comes from [AppConfig.voiceEnabled]; tests override it to try both states.
final voiceEnabledProvider = Provider<bool>((ref) => AppConfig.voiceEnabled);

/// The fake data shared by all five fake repositories, so a confirmation made
/// as the karigar shows up for the jeweller. One per `ProviderScope`, so
/// every test starts from the fresh demo seed.
final fakeStoreProvider = Provider<FakeStore>((ref) => FakeStore());

/// The Supabase connection started in `main.dart`. Only read when the switch
/// is on real data; tests can override it.
final supabaseClientProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeAuthRepository(ref.watch(fakeStoreProvider));
  }
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});

final jobsRepositoryProvider = Provider<JobsRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeJobsRepository(ref.watch(fakeStoreProvider));
  }
  return SupabaseJobsRepository(ref.watch(supabaseClientProvider));
});

final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeLedgerRepository(ref.watch(fakeStoreProvider));
  }
  return SupabaseLedgerRepository(ref.watch(supabaseClientProvider));
});

/// On real data, explainBalance and disputeHelp call the agent-reconcile and
/// agent-dispute Edge Functions, which ask the Lyzr agents. readAloud is
/// still a sample until Sarvam is wired in (H5).
final aiRepositoryProvider = Provider<AiRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeAiRepository(ref.watch(fakeStoreProvider));
  }
  return SupabaseAiRepository(ref.watch(supabaseClientProvider));
});

/// On real data, calls the reset-demo Edge Function, which archives the demo
/// jobs in Supabase and makes a fresh A-214. It uses the auth repository to
/// log in as the demo jeweller when nobody is logged in.
final demoRepositoryProvider = Provider<DemoRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeDemoRepository(ref.watch(fakeStoreProvider));
  }
  return SupabaseDemoRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(authRepositoryProvider),
  );
});
