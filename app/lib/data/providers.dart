/// The one place that decides which repositories the app uses.
///
/// Screens only ever `ref.watch` or `ref.read` the five repository providers
/// below. They never create a repository themselves, so switching from fake
/// to real data changes nothing in any screen.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fake_repositories.dart';
import 'repositories.dart';

/// The switch: true = fake demo data in memory, false = Supabase.
/// Stays true until the real repositories are wired in (tasks H2 and H7).
/// Tests can override it with `useFakeDataProvider.overrideWithValue(...)`.
final useFakeDataProvider = Provider<bool>((ref) => true);

/// The fake data shared by all five fake repositories, so a confirmation made
/// as the karigar shows up for the jeweller. One per `ProviderScope`, so
/// every test starts from the fresh demo seed.
final fakeStoreProvider = Provider<FakeStore>((ref) => FakeStore());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeAuthRepository(ref.watch(fakeStoreProvider));
  }
  throw UnimplementedError('Real repositories come in task H2');
});

final jobsRepositoryProvider = Provider<JobsRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeJobsRepository(ref.watch(fakeStoreProvider));
  }
  throw UnimplementedError('Real repositories come in task H2');
});

final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeLedgerRepository(ref.watch(fakeStoreProvider));
  }
  throw UnimplementedError('Real repositories come in task H2');
});

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeAiRepository(ref.watch(fakeStoreProvider));
  }
  throw UnimplementedError('Real repositories come in task H4');
});

final demoRepositoryProvider = Provider<DemoRepository>((ref) {
  if (ref.watch(useFakeDataProvider)) {
    return FakeDemoRepository(ref.watch(fakeStoreProvider));
  }
  throw UnimplementedError('Real repositories come in task H3');
});
