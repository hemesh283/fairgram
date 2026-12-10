// Turns sample database rows into models, the way the real repositories do.
// CI has no Supabase, so the rows below are written by hand in the shape
// Supabase returns them (JSON: snake_case names, UTC times, whole numbers).
// They copy supabase/seed.sql's demo job A-214.

import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/supabase_repositories.dart';
import 'package:flutter_test/flutter_test.dart';

const jewellerId = '11111111-1111-1111-1111-111111111111';
const karigarId = '22222222-2222-2222-2222-222222222222';
const relId = '33333333-3333-3333-3333-333333333333';
const jobId = '44444444-4444-4444-4444-444444444444';
const entryId = '55555555-5555-5555-5555-555555555555';

final profiles = {
  jewellerId: profileFromRow({
    'id': jewellerId,
    'role': 'jeweller',
    'name': 'Suresh (Demo Jewellers)',
    'language': 'en',
  }),
  karigarId: profileFromRow({
    'id': karigarId,
    'role': 'karigar',
    'name': 'Manjunath (Demo Karigar)',
    'language': 'kn',
  }),
};

final relationship = DbRelationship.fromRow({
  'id': relId,
  'jeweller_id': jewellerId,
  'karigar_id': karigarId,
  'default_wastage_bp': 300,
});

final jobRow = <String, dynamic>{
  'id': jobId,
  'relationship_id': relId,
  'code': 'A-214',
  'description': 'Bridal necklace',
  'purity_ppt': 916,
  'wastage_bp': 300,
  'due_date': '2026-12-16',
  'occasion_date': '2026-12-23',
  'created_at': '2026-12-09T09:30:00.123456+00:00',
};

final issueRow = <String, dynamic>{
  'id': entryId,
  'job_id': jobId,
  'entry_no': 1,
  'kind': 'issue',
  'gross_mg': 50000,
  'stone_mg': 0,
  'purity_ppt': 916,
  'fine_mg': 45800,
  'amount_paise': null,
  'note': '50.000 g of 22K for the bridal necklace',
  'created_by': jewellerId,
  'created_at': '2026-12-09T09:30:00.654321+00:00',
};

/// An entry_status row.
Map<String, dynamic> status({
  String kind = 'issue',
  String? jeweller,
  String? karigar,
  String entry = entryId,
}) {
  final flagged = jeweller == 'flagged' || karigar == 'flagged';
  final agreed = jeweller == 'confirmed' && karigar == 'confirmed';
  return {
    'entry_id': entry,
    'job_id': jobId,
    'kind': kind,
    'status': flagged ? 'flagged' : (agreed ? 'agreed' : 'pending'),
    'jeweller_decision': jeweller,
    'karigar_decision': karigar,
  };
}

void main() {
  group('entry kinds', () {
    test('every kind has a database name and back', () {
      for (final kind in EntryKind.values) {
        expect(entryKindFromDb(entryKindToDb(kind)), kind);
      }
      expect(entryKindToDb(EntryKind.returnPiece), 'return_piece');
      expect(entryKindToDb(EntryKind.returnScrap), 'return_scrap');
    });

    test('an unknown name is refused', () {
      expect(() => entryKindFromDb('gift'), throwsArgumentError);
    });
  });

  test('profiles row becomes a Profile', () {
    final karigar = profiles[karigarId]!;
    expect(karigar.role, Role.karigar);
    expect(karigar.name, 'Manjunath (Demo Karigar)');
    expect(karigar.language, 'kn');
  });

  test('relationship knows each side\'s counterpart', () {
    expect(relationship.counterpartOf(jewellerId), karigarId);
    expect(relationship.counterpartOf(karigarId), jewellerId);
    expect(relationship.defaultWastageBp, 300);
  });

  test('dates are written as YYYY-MM-DD', () {
    expect(dbDate(DateTime(2026, 12, 5)), '2026-12-05');
    expect(dbDate(DateTime(2027, 1, 23, 18, 30)), '2027-01-23');
  });

  group('job summary', () {
    final seedStatus = [status(jeweller: 'confirmed')];

    test('the jeweller sees A-214 with the karigar\'s name, nothing to do', () {
      final job = jobSummaryFromRows(
        job: jobRow,
        relationship: relationship,
        profiles: profiles,
        statuses: seedStatus,
        me: jewellerId,
      );
      expect(job.id, jobId);
      expect(job.code, 'A-214');
      expect(job.purityPpt, 916);
      expect(job.wastageBp, 300);
      expect(job.dueDate, DateTime(2026, 12, 16));
      expect(job.occasionDate, DateTime(2026, 12, 23));
      expect(job.status, JobStatus.open);
      expect(job.counterpartName, 'Manjunath (Demo Karigar)');
      expect(job.waitingForMe, 0);
    });

    test('the karigar sees one entry waiting for him', () {
      final job = jobSummaryFromRows(
        job: jobRow,
        relationship: relationship,
        profiles: profiles,
        statuses: seedStatus,
        me: karigarId,
      );
      expect(job.counterpartName, 'Suresh (Demo Jewellers)');
      expect(job.waitingForMe, 1);
    });

    test('missing dates stay null', () {
      final job = jobSummaryFromRows(
        job: {...jobRow, 'due_date': null, 'occasion_date': null},
        relationship: relationship,
        profiles: profiles,
        statuses: const [],
        me: jewellerId,
      );
      expect(job.dueDate, isNull);
      expect(job.occasionDate, isNull);
    });
  });

  group('job status from agreed entries', () {
    test('only an issue: open', () {
      expect(
        jobStatusFromStatuses([
          status(jeweller: 'confirmed', karigar: 'confirmed'),
        ]),
        JobStatus.open,
      );
    });

    test('an agreed return: returned', () {
      expect(
        jobStatusFromStatuses([
          status(jeweller: 'confirmed', karigar: 'confirmed'),
          status(
            kind: 'return_scrap',
            jeweller: 'confirmed',
            karigar: 'confirmed',
          ),
        ]),
        JobStatus.returned,
      );
    });

    test('a return still pending does not count', () {
      expect(
        jobStatusFromStatuses([
          status(kind: 'return_piece', karigar: 'confirmed'),
        ]),
        JobStatus.open,
      );
    });

    test('an agreed settlement: settled', () {
      expect(
        jobStatusFromStatuses([
          status(
            kind: 'return_piece',
            jeweller: 'confirmed',
            karigar: 'confirmed',
          ),
          status(
            kind: 'settlement',
            jeweller: 'confirmed',
            karigar: 'confirmed',
          ),
        ]),
        JobStatus.settled,
      );
    });
  });

  group('waiting for me', () {
    test('waits for whoever has not decided', () {
      final s = status(jeweller: 'confirmed');
      expect(isWaitingFor(s, meIsJeweller: true), isFalse);
      expect(isWaitingFor(s, meIsJeweller: false), isTrue);
    });

    test('a flagged entry waits for nobody', () {
      final s = status(jeweller: 'flagged');
      expect(isWaitingFor(s, meIsJeweller: false), isFalse);
    });
  });

  group('ledger entry view', () {
    test('the seed issue, seen by the karigar', () {
      final view = ledgerEntryViewFromRows(
        entry: issueRow,
        status: status(jeweller: 'confirmed'),
        jobCode: 'A-214',
        relationship: relationship,
        profiles: profiles,
        me: karigarId,
      );
      expect(view.id, entryId);
      expect(view.jobId, jobId);
      expect(view.jobCode, 'A-214');
      expect(view.entryNo, 1);
      expect(view.kind, EntryKind.issue);
      expect(view.grossMg, 50000);
      expect(view.stoneMg, 0);
      expect(view.purityPpt, 916);
      expect(view.fineMg, 45800); // from the database, not worked out here
      expect(view.amountPaise, isNull);
      expect(view.note, '50.000 g of 22K for the bridal necklace');
      expect(view.createdByName, 'Suresh (Demo Jewellers)');
      // The same moment; == would also compare UTC against local time.
      expect(
        view.createdAt.isAtSameMomentAs(
          DateTime.utc(2026, 12, 9, 9, 30, 0, 654, 321),
        ),
        isTrue,
      );
      expect(view.createdAt.isUtc, isFalse); // shown in the phone's time
      expect(view.status, EntryStatus.pending);
      expect(view.jewellerConfirmed, isTrue);
      expect(view.karigarConfirmed, isFalse);
      expect(view.flagComment, isNull);
      expect(view.waitingForMe, isTrue);
    });

    test('agreed by both: waits for nobody', () {
      final view = ledgerEntryViewFromRows(
        entry: issueRow,
        status: status(jeweller: 'confirmed', karigar: 'confirmed'),
        jobCode: 'A-214',
        relationship: relationship,
        profiles: profiles,
        me: jewellerId,
      );
      expect(view.status, EntryStatus.agreed);
      expect(view.karigarConfirmed, isTrue);
      expect(view.waitingForMe, isFalse);
    });

    test('a flagged entry carries the comment', () {
      final view = ledgerEntryViewFromRows(
        entry: issueRow,
        status: status(jeweller: 'confirmed', karigar: 'flagged'),
        jobCode: 'A-214',
        relationship: relationship,
        profiles: profiles,
        me: jewellerId,
        flagComment: 'I got 49.5 g',
      );
      expect(view.status, EntryStatus.flagged);
      expect(view.karigarConfirmed, isFalse);
      expect(view.flagComment, 'I got 49.5 g');
    });

    test('a settlement has money and no weight', () {
      final view = ledgerEntryViewFromRows(
        entry: {
          ...issueRow,
          'entry_no': 4,
          'kind': 'settlement',
          'gross_mg': null,
          'purity_ppt': null,
          'fine_mg': null,
          'amount_paise': 125000,
          'note': 'deductFromLabour: agreed at the counter',
        },
        status: status(kind: 'settlement', jeweller: 'confirmed'),
        jobCode: 'A-214',
        relationship: relationship,
        profiles: profiles,
        me: karigarId,
      );
      expect(view.kind, EntryKind.settlement);
      expect(view.grossMg, isNull);
      expect(view.purityPpt, isNull);
      expect(view.fineMg, isNull);
      expect(view.amountPaise, 125000);
    });
  });

  test('flag comments: the first one of each entry', () {
    final comments = flagCommentsFromRows([
      {'entry_id': 'e1', 'comment': 'first'},
      {'entry_id': 'e1', 'comment': 'second'},
      {'entry_id': 'e2', 'comment': null},
    ]);
    expect(comments['e1'], 'first');
    expect(comments.containsKey('e2'), isTrue);
    expect(comments['e2'], isNull);
  });

  test('job_balances row: the A-214 demo numbers', () {
    final balance = jobBalanceFromRow({
      'job_id': jobId,
      'wastage_bp': 300,
      'issued_fine_mg': 45800,
      'returned_fine_mg': 44197,
      'loss_mg': 1603,
      'allowance_mg': 1374,
      'excess_mg': 229,
      'within_allowance': false,
      'looks_wrong': false,
    }, purityPpt: 916);
    expect(balance.issuedFineMg, 45800);
    expect(balance.returnedFineMg, 44197);
    expect(balance.lossMg, 1603);
    expect(balance.allowanceMg, 1374);
    expect(balance.excessMg, 229);
    expect(balance.withinAllowance, isFalse);
    expect(balance.looksWrong, isFalse);
    expect(balance.purityPpt, 916);
    expect(balance.wastageBp, 300);
  });

  group('verify_job_chain result', () {
    test('empty: record intact', () {
      expect(tamperedEntryNumbersFromRows([]), isEmpty);
    });

    test('each entry once, smallest first', () {
      expect(
        tamperedEntryNumbersFromRows([
          {
            'entry_id': 'e3',
            'entry_no': 3,
            'problem': 'changed after it was saved',
          },
          {
            'entry_id': 'e2',
            'entry_no': 2,
            'problem': 'changed after it was saved',
          },
          {
            'entry_id': 'e3',
            'entry_no': 3,
            'problem': 'link to the previous entry is broken',
          },
        ]),
        [2, 3],
      );
    });
  });

  group('settlement note', () {
    test('choice first, then the reason', () {
      expect(
        settlementNote(SettlementChoice.deductFromLabour, 'agreed'),
        'deductFromLabour: agreed',
      );
      expect(settlementNote(SettlementChoice.noExcess, ''), 'noExcess');
    });

    test('same text as the fakes save', () async {
      final store = FakeStore();
      await FakeAuthRepository(store).signInAsDemo(Role.jeweller);
      final ledger = FakeLedgerRepository(store);
      final id = store.jobs.first.id;
      await ledger.settle(
        id,
        SettlementChoice.acceptWithReason,
        amountPaise: 0,
        note: 'heavy filigree',
      );
      final saved = (await ledger.timeline(id)).last.note;
      expect(
        saved,
        settlementNote(SettlementChoice.acceptWithReason, 'heavy filigree'),
      );
    });
  });
}
