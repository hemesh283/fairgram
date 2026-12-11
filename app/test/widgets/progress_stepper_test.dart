import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/widgets/progress_stepper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_widget.dart';

void main() {
  group('jobStageOf', () {
    const agreed = EntryStatus.agreed;
    const pending = EntryStatus.pending;
    const flagged = EntryStatus.flagged;

    test('open job: issued', () {
      expect(jobStageOf(JobStatus.open, [pending]), JobStage.issued);
      expect(jobStageOf(JobStatus.open, [agreed]), JobStage.issued);
    });

    test('returned with something waiting or flagged: returned', () {
      expect(
        jobStageOf(JobStatus.returned, [agreed, pending]),
        JobStage.returned,
      );
      expect(
        jobStageOf(JobStatus.returned, [agreed, flagged]),
        JobStage.returned,
      );
    });

    test('returned and every entry agreed: both confirmed', () {
      expect(
        jobStageOf(JobStatus.returned, [agreed, agreed, agreed]),
        JobStage.bothConfirmed,
      );
    });

    test('settled: settled', () {
      expect(jobStageOf(JobStatus.settled, [agreed]), JobStage.settled);
    });

    test('the demo job A-214 moves through the stages', () async {
      final store = FakeStore(clock: () => DateTime(2026, 12, 11));
      final auth = FakeAuthRepository(store);
      final ledger = FakeLedgerRepository(store);
      final jobs = FakeJobsRepository(store);

      Future<JobStage> stage() async {
        final job = (await jobs.myJobs()).single;
        final entries = await ledger.timeline(job.id);
        return jobStageOf(job.status, entries.map((e) => e.status));
      }

      Future<void> confirmAllWaiting() async {
        for (final e in await ledger.waitingForMe()) {
          await ledger.confirm(e.id);
        }
      }

      await auth.signInAsDemo(Role.karigar);
      expect(await stage(), JobStage.issued);
      await confirmAllWaiting();
      final jobId = (await jobs.myJobs()).single.id;
      await ledger.addReturn(
        jobId,
        EntryKind.returnPiece,
        grossMg: 47700,
        purityPpt: 916,
      );
      await ledger.addReturn(
        jobId,
        EntryKind.returnScrap,
        grossMg: 550,
        purityPpt: 916,
      );
      expect(await stage(), JobStage.issued, reason: 'returns not agreed yet');

      await auth.signInAsDemo(Role.jeweller);
      await ledger.confirm((await ledger.waitingForMe()).first.id);
      expect(await stage(), JobStage.returned, reason: 'scrap still waiting');
      await confirmAllWaiting();
      expect(await stage(), JobStage.bothConfirmed);

      await ledger.settle(
        jobId,
        SettlementChoice.karigarReturnsGold,
        amountPaise: 0,
      );
      await auth.signInAsDemo(Role.karigar);
      await confirmAllWaiting();
      expect(await stage(), JobStage.settled);
    });
  });

  group('ProgressStepper', () {
    final en = lookupAppLocalizations(const Locale('en'));

    testWidgets('shows the four stages in order', (tester) async {
      await pumpInApp(
        tester,
        const ProgressStepper(current: JobStage.returned),
      );
      final xs = [
        for (final label in [
          en.stepIssued,
          en.stepReturned,
          en.stepBothConfirmed,
          en.stepSettled,
        ])
          tester.getCenter(find.text(label)).dx,
      ];
      expect(xs, orderedEquals([...xs]..sort()));
    });

    testWidgets('stages before the current one are ticked', (tester) async {
      await pumpInApp(
        tester,
        const ProgressStepper(current: JobStage.bothConfirmed),
      );
      expect(find.byIcon(Icons.check), findsNWidgets(2));
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('settled: all four ticked', (tester) async {
      await pumpInApp(tester, const ProgressStepper(current: JobStage.settled));
      expect(find.byIcon(Icons.check), findsNWidgets(4));
    });

    testWidgets('a flag marks the current stage', (tester) async {
      await pumpInApp(
        tester,
        const ProgressStepper(current: JobStage.returned, needsAttention: true),
      );
      expect(find.byIcon(Icons.flag), findsOneWidget);
    });

    testWidgets('screen readers hear one sentence', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(
        tester,
        const ProgressStepper(current: JobStage.returned),
      );
      expect(
        find.bySemanticsLabel(
          'Issued, done. Returned, now. Both confirmed. Settled.',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('compact: a slim bar, no labels, same spoken sentence', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpInApp(
        tester,
        const ProgressStepper(current: JobStage.returned, compact: true),
      );

      expect(find.text(en.stepIssued), findsNothing);
      expect(find.byIcon(Icons.check), findsNothing);
      expect(tester.getSize(find.byType(ProgressStepper)).height, 6);
      expect(
        find.bySemanticsLabel(
          'Issued, done. Returned, now. Both confirmed. Settled.',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    for (final code in ['kn', 'hi', 'ta']) {
      testWidgets('fits 360 px in "$code" without overflow', (tester) async {
        await pumpInApp(
          tester,
          const ProgressStepper(current: JobStage.bothConfirmed),
          locale: Locale(code),
          width: 344,
        );
        expect(
          find.text(lookupAppLocalizations(Locale(code)).stepBothConfirmed),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
