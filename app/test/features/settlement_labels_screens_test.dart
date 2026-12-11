// The timeline and the karigar's waiting cards show a settlement's choice as
// a translated label, never as the raw name saved in the note.

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/profile_language.dart';
import 'package:material_ui/material_ui.dart';

/// A-214 with a settlement proposed by the jeweller, waiting for the karigar.
Future<(FakeStore, String)> _storeWithSettlement() async {
  final store = FakeStore(clock: () => DateTime(2026, 12, 11));
  final auth = FakeAuthRepository(store);
  await auth.signInAsDemo(Role.jeweller);
  final jobId = (await FakeJobsRepository(store).myJobs()).first.id;
  await FakeLedgerRepository(store).settle(
    jobId,
    SettlementChoice.karigarReturnsGold,
    amountPaise: 0,
    note: 'by Friday',
  );
  return (store, jobId);
}

Future<void> _open(
  WidgetTester tester,
  FakeStore store,
  Role role,
  String route,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [fakeStoreProvider.overrideWithValue(speakDeviceLanguage(store))],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );
  await container.read(authRepositoryProvider).signInAsDemo(role);
  container.read(routerProvider).go(route);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('timeline shows the settlement choice as a label', (
    tester,
  ) async {
    final (store, jobId) = await _storeWithSettlement();
    await _open(tester, store, Role.jeweller, AppRoutes.jobTimelinePath(jobId));

    final label = find.text('Karigar returns extra gold: by Friday');
    await tester.scrollUntilVisible(
      label,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(label, findsOneWidget);
    expect(find.textContaining('karigarReturnsGold'), findsNothing);
  });

  testWidgets("karigar's waiting card shows the settlement choice as a label", (
    tester,
  ) async {
    final (store, _) = await _storeWithSettlement();
    await _open(tester, store, Role.karigar, AppRoutes.karigarHome);

    final label = find.text('Karigar returns extra gold: by Friday');
    await tester.scrollUntilVisible(
      label,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(label, findsOneWidget);
    expect(find.textContaining('karigarReturnsGold'), findsNothing);
  });
}
