import 'package:fairgram/core/weight_engine.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/data/repositories.dart';
import 'package:fairgram/data/supabase_repositories.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The repositories exactly as screens get them: through the providers.
class Repos {
  Repos(this.container);
  final ProviderContainer container;

  AuthRepository get auth => container.read(authRepositoryProvider);
  JobsRepository get jobs => container.read(jobsRepositoryProvider);
  LedgerRepository get ledger => container.read(ledgerRepositoryProvider);
  AiRepository get ai => container.read(aiRepositoryProvider);
  DemoRepository get demo => container.read(demoRepositoryProvider);
  FakeStore get store => container.read(fakeStoreProvider);

  Future<void> as(Role role) => auth.signInAsDemo(role);

  Future<String> a214Id() async =>
      (await jobs.myJobs()).singleWhere((j) => j.code == 'A-214').id;
}

Repos makeRepos() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return Repos(container);
}

/// Plays the demo flow up to both returns being agreed: the karigar confirms
/// the issue, the jeweller records pieces (47.700 g) and scrap (0.550 g) of
/// 22K, the karigar confirms both.
Future<String> playDemoReturns(Repos r) async {
  await r.as(Role.karigar);
  final jobId = await r.a214Id();
  await r.ledger.confirm((await r.ledger.waitingForMe()).single.id);

  await r.as(Role.jeweller);
  await r.ledger.addReturn(jobId, EntryKind.returnPiece,
      grossMg: 47700, purityPpt: 916);
  await r.ledger.addReturn(jobId, EntryKind.returnScrap,
      grossMg: 550, purityPpt: 916);

  await r.as(Role.karigar);
  for (final entry in await r.ledger.waitingForMe()) {
    await r.ledger.confirm(entry.id);
  }
  return jobId;
}

void main() {
  group('providers', () {
    test('fake data is the default', () {
      final r = makeRepos();
      expect(r.auth, isA<FakeAuthRepository>());
      expect(r.jobs, isA<FakeJobsRepository>());
      expect(r.ledger, isA<FakeLedgerRepository>());
      expect(r.ai, isA<FakeAiRepository>());
      expect(r.demo, isA<FakeDemoRepository>());
    });

    test('real data: Supabase for auth, jobs, ledger and demo; AI fake',
        () async {
      // A client that is never used to connect: only the wiring is checked.
      final client = SupabaseClient('http://localhost:54321', 'test-key');
      addTearDown(client.dispose);
      final container = ProviderContainer(overrides: [
        useFakeDataProvider.overrideWithValue(false),
        supabaseClientProvider.overrideWithValue(client),
      ]);
      addTearDown(container.dispose);
      final r = Repos(container);
      expect(r.auth, isA<SupabaseAuthRepository>());
      expect(r.jobs, isA<SupabaseJobsRepository>());
      expect(r.ledger, isA<SupabaseLedgerRepository>());
      expect(r.ai, isA<FakeAiRepository>());
      expect(r.demo, isA<SupabaseDemoRepository>());
      // The fake AI answers for a Supabase job id it has never seen.
      const realJobId = '44444444-4444-4444-4444-444444444444';
      expect(await r.ai.explainBalance(realJobId, 'kn'), isNotEmpty);
      expect(await r.ai.disputeHelp(realJobId, 'en'), isA<DisputeHelp>());
      expect((await r.ai.readAloud('any-entry', 'kn')).path, endsWith('.mp3'));
    });
  });

  group('login', () {
    test('nobody is logged in at the start', () async {
      final r = makeRepos();
      expect(r.auth.currentProfile, isNull);
      expect(r.jobs.myJobs(), throwsStateError);
    });

    test('demo logins match seed.sql', () async {
      final r = makeRepos();
      final jeweller = await r.auth.signInAsDemo(Role.jeweller);
      expect(jeweller.name, 'Suresh (Demo Jewellers)');
      expect(jeweller.language, 'en');
      final karigar = await r.auth.signInAsDemo(Role.karigar);
      expect(karigar.name, 'Manjunath (Demo Karigar)');
      expect(karigar.language, 'kn');
      expect(r.auth.currentProfile!.role, Role.karigar);
      await r.auth.signOut();
      expect(r.auth.currentProfile, isNull);
    });
  });

  group('demo seed', () {
    test('A-214 as the jeweller sees it', () async {
      final fixedNow = DateTime(2026, 12, 9, 10, 30);
      final container = ProviderContainer(overrides: [
        fakeStoreProvider.overrideWithValue(FakeStore(clock: () => fixedNow)),
      ]);
      addTearDown(container.dispose);
      final r = Repos(container);
      await r.as(Role.jeweller);

      final job = (await r.jobs.myJobs()).single;
      expect(job.code, 'A-214');
      expect(job.description, 'Bridal necklace');
      expect(job.purityPpt, 916);
      expect(job.wastageBp, 300);
      expect(job.dueDate, DateTime(2026, 12, 16));
      expect(job.occasionDate, DateTime(2026, 12, 23));
      expect(job.status, JobStatus.open);
      expect(job.counterpartName, 'Manjunath (Demo Karigar)');
      expect(job.waitingForMe, 0);

      final issue = (await r.ledger.timeline(job.id)).single;
      expect(issue.entryNo, 1);
      expect(issue.kind, EntryKind.issue);
      expect(issue.grossMg, 50000);
      expect(issue.fineMg, 45800);
      expect(issue.status, EntryStatus.pending);
      expect(issue.jewellerConfirmed, isTrue);
      expect(issue.karigarConfirmed, isFalse);
      expect(issue.waitingForMe, isFalse);
      expect(issue.createdByName, 'Suresh (Demo Jewellers)');
    });

    test('the karigar sees the issue waiting for him', () async {
      final r = makeRepos();
      await r.as(Role.karigar);
      final job = (await r.jobs.myJobs()).single;
      expect(job.counterpartName, 'Suresh (Demo Jewellers)');
      expect(job.waitingForMe, 1);
      final waiting = await r.ledger.waitingForMe();
      expect(waiting.single.jobCode, 'A-214');
      expect(waiting.single.waitingForMe, isTrue);
      expect(await r.jobs.myKarigars(), isEmpty);
    });

    test('the jeweller has the demo karigar with 3% wastage', () async {
      final r = makeRepos();
      await r.as(Role.jeweller);
      final karigar = (await r.jobs.myKarigars()).single;
      expect(karigar.name, 'Manjunath (Demo Karigar)');
      expect(karigar.defaultWastageBp, 300);
    });
  });

  group('two-party agreement', () {
    test('the issue counts only after the karigar confirms', () async {
      final r = makeRepos();
      await r.as(Role.jeweller);
      final jobId = await r.a214Id();
      expect((await r.ledger.balance(jobId)).issuedFineMg, 0);

      await r.as(Role.karigar);
      final entry = (await r.ledger.waitingForMe()).single;
      await r.ledger.confirm(entry.id);
      expect(await r.ledger.waitingForMe(), isEmpty);
      expect((await r.ledger.timeline(jobId)).single.status,
          EntryStatus.agreed);
      expect((await r.ledger.balance(jobId)).issuedFineMg, 45800);
    });

    test('a flagged entry does not count and keeps the comment', () async {
      final r = makeRepos();
      await r.as(Role.karigar);
      final jobId = await r.a214Id();
      final entry = (await r.ledger.waitingForMe()).single;
      await r.ledger.flag(entry.id, 'I got 49.5 g');

      final flagged = (await r.ledger.timeline(jobId)).single;
      expect(flagged.status, EntryStatus.flagged);
      expect(flagged.flagComment, 'I got 49.5 g');
      expect(flagged.karigarConfirmed, isFalse);
      expect(await r.ledger.waitingForMe(), isEmpty);
      expect((await r.ledger.balance(jobId)).issuedFineMg, 0);
    });

    test('each party decides once: no second confirm, no flag after',
        () async {
      final r = makeRepos();
      await r.as(Role.karigar);
      final entry = (await r.ledger.waitingForMe()).single;
      await r.ledger.confirm(entry.id);
      expect(r.ledger.confirm(entry.id), throwsStateError);
      expect(r.ledger.flag(entry.id, 'changed my mind'), throwsStateError);

      await r.as(Role.jeweller);
      expect(r.ledger.confirm(entry.id), throwsStateError);
    });
  });

  group('append-only', () {
    test('a decision adds a record and changes no entry', () async {
      final r = makeRepos();
      final entriesBefore = List.of(r.store.entries);
      await r.as(Role.karigar);
      await r.ledger.confirm((await r.ledger.waitingForMe()).single.id);
      expect(r.store.entries, entriesBefore);
      expect(r.store.decisions, hasLength(2));
    });

    test('reset demo archives A-214, keeps its entries, starts a new one',
        () async {
      final r = makeRepos();
      await r.as(Role.karigar);
      final oldId = await r.a214Id();
      await r.ledger.confirm((await r.ledger.waitingForMe()).single.id);

      await r.demo.resetDemo();
      final newId = await r.a214Id();
      expect(newId, isNot(oldId));
      expect((await r.jobs.myJobs()), hasLength(1));
      expect((await r.ledger.waitingForMe()).single.jobId, newId);
      expect(r.store.entries.where((e) => e.job.id == oldId), hasLength(1));
      expect(
          r.ledger.addReturn(oldId, EntryKind.returnPiece,
              grossMg: 1000, purityPpt: 916),
          throwsStateError);
    });
  });

  group('demo job A-214 balance (AGENTS.md numbers)', () {
    test('45800 issued, 44197 returned, 1603 loss, 1374 allowed, 229 excess',
        () async {
      final r = makeRepos();
      final jobId = await playDemoReturns(r);
      final b = await r.ledger.balance(jobId);
      expect(b.issuedFineMg, 45800);
      expect(b.returnedFineMg, 44197);
      expect(b.lossMg, 1603);
      expect(b.allowanceMg, 1374);
      expect(b.excessMg, 229);
      expect(b.withinAllowance, isFalse);
      expect(b.looksWrong, isFalse);
      expect(b.purityPpt, 916);
      expect(b.wastageBp, 300);
      // 0.250 g of 22K, as the reconcile screen will show it.
      expect(fineToGrossMg(b.excessMg, b.purityPpt), 250);
      expect((await r.jobs.myJobs()).single.status, JobStatus.returned);
    });

    test('a return waiting for the karigar does not count yet', () async {
      final r = makeRepos();
      await r.as(Role.karigar);
      final jobId = await r.a214Id();
      await r.ledger.confirm((await r.ledger.waitingForMe()).single.id);
      await r.as(Role.jeweller);
      await r.ledger.addReturn(jobId, EntryKind.returnPiece,
          grossMg: 47700, purityPpt: 916, note: 'necklace');

      final timeline = await r.ledger.timeline(jobId);
      expect(timeline.map((e) => e.entryNo), [1, 2]);
      expect(timeline.last.status, EntryStatus.pending);
      expect(timeline.last.fineMg, 43693);
      expect(timeline.last.note, 'necklace');
      expect((await r.ledger.balance(jobId)).returnedFineMg, 0);
    });

    test('rule A: excess is 0 when the loss is within the allowance',
        () async {
      final r = makeRepos();
      await r.as(Role.karigar);
      final jobId = await r.a214Id();
      await r.ledger.confirm((await r.ledger.waitingForMe()).single.id);
      // 48.600 g of 22K back = 44518 fine: loss 1282, under 1374.
      await r.ledger.addReturn(jobId, EntryKind.returnPiece,
          grossMg: 48600, purityPpt: 916);
      await r.as(Role.jeweller);
      await r.ledger.confirm((await r.ledger.waitingForMe()).single.id);

      final b = await r.ledger.balance(jobId);
      expect(b.lossMg, 1282);
      expect(b.excessMg, 0);
      expect(b.withinAllowance, isTrue);
    });

    test('bad returns are refused', () async {
      final r = makeRepos();
      await r.as(Role.jeweller);
      final jobId = await r.a214Id();
      expect(
          r.ledger.addReturn(jobId, EntryKind.issue,
              grossMg: 1000, purityPpt: 916),
          throwsArgumentError);
      expect(
          r.ledger.addReturn(jobId, EntryKind.returnPiece,
              grossMg: 1000, stoneMg: 2000, purityPpt: 916),
          throwsArgumentError);
      expect((await r.ledger.timeline(jobId)), hasLength(1));
    });
  });

  group('settlement', () {
    test('counts once both agree, then the job is settled', () async {
      final r = makeRepos();
      final jobId = await playDemoReturns(r);
      await r.as(Role.jeweller);
      await r.ledger.settle(jobId, SettlementChoice.deductFromLabour,
          amountPaise: 12500, note: 'agreed at the shop');
      expect((await r.jobs.myJobs()).single.status, JobStatus.returned);

      await r.as(Role.karigar);
      final settlement = (await r.ledger.waitingForMe()).single;
      expect(settlement.kind, EntryKind.settlement);
      expect(settlement.amountPaise, 12500);
      expect(settlement.grossMg, isNull);
      expect(settlement.note, 'deductFromLabour: agreed at the shop');
      await r.ledger.confirm(settlement.id);
      expect((await r.jobs.myJobs()).single.status, JobStatus.settled);
    });
  });

  group('new job', () {
    test('creating A-215 puts it first, waiting for the karigar', () async {
      final r = makeRepos();
      await r.as(Role.jeweller);
      final karigar = (await r.jobs.myKarigars()).single;
      final id = await r.jobs.createJobWithIssue(
        NewJob(
          relationshipId: karigar.relationshipId,
          code: 'A-215',
          description: 'Bangles',
          purityPpt: 750,
          wastageBp: karigar.defaultWastageBp,
        ),
        grossMg: 20000,
      );
      final jobs = await r.jobs.myJobs();
      expect(jobs.map((j) => j.code), ['A-215', 'A-214']);
      expect(jobs.first.id, id);

      final issue = (await r.ledger.timeline(id)).single;
      expect(issue.fineMg, 15000);
      expect(issue.purityPpt, 750);
      expect(issue.jewellerConfirmed, isTrue);

      await r.as(Role.karigar);
      expect((await r.ledger.waitingForMe()).map((e) => e.jobCode),
          containsAll(['A-214', 'A-215']));
    });

    test('a duplicate code, a bad purity or a karigar is refused', () async {
      final r = makeRepos();
      NewJob job(String code, int purity) => NewJob(
          relationshipId: demoRelationshipId,
          code: code,
          description: '',
          purityPpt: purity,
          wastageBp: 300);

      await r.as(Role.jeweller);
      expect(r.jobs.createJobWithIssue(job('A-214', 916), grossMg: 1000),
          throwsStateError);
      expect(r.jobs.createJobWithIssue(job('A-216', 0), grossMg: 1000),
          throwsArgumentError);
      await r.as(Role.karigar);
      expect(r.jobs.createJobWithIssue(job('A-217', 916), grossMg: 1000),
          throwsStateError);
      expect((await r.jobs.myJobs()), hasLength(1));
    });
  });

  group('tamper check', () {
    test('intact by default; a simulated change is reported', () async {
      final r = makeRepos();
      await r.as(Role.jeweller);
      final jobId = await r.a214Id();
      expect(await r.ledger.tamperedEntryNumbers(jobId), isEmpty);
      r.store.simulateTamper(jobId, 1);
      expect(await r.ledger.tamperedEntryNumbers(jobId), [1]);
    });
  });

  group('AI samples', () {
    test('return fixed text and a placeholder audio link', () async {
      final r = makeRepos();
      await r.as(Role.karigar);
      final jobId = await r.a214Id();
      expect(await r.ai.explainBalance(jobId, 'kn'), isNotEmpty);
      final help = await r.ai.disputeHelp(jobId, 'en');
      expect(help.positions, hasLength(2));
      expect(help.options, isNotEmpty);
      final entry = (await r.ledger.waitingForMe()).single;
      expect((await r.ai.readAloud(entry.id, 'kn')).path, endsWith('.mp3'));
    });
  });
}
