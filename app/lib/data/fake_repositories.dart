/// In-memory versions of the repositories, with the same demo data as
/// `supabase/seed.sql`. Screens are built and tested against these before
/// the real Supabase versions exist (task H2).
///
/// They follow the database's rules:
/// - an entry counts only when both the jeweller and the karigar confirmed it;
/// - entries and decisions are only ever added, never changed or removed;
/// - each party decides once per entry (confirm or flag);
/// - balances come only from `weight_engine.dart` (rule A for excess).
///
/// All five repositories share one [FakeStore], so what the karigar confirms
/// is seen by the jeweller after "switching role".
library;

import '../core/weight_engine.dart' as engine;
import 'models.dart';
import 'repositories.dart';

/// Ids of the two demo people, the same in every fresh store.
const demoJewellerId = 'demo-jeweller';
const demoKarigarId = 'demo-karigar';
const demoRelationshipId = 'demo-relationship';

/// All the fake data, held in memory. A new store starts with the demo seed.
class FakeStore {
  FakeStore({DateTime Function()? clock}) : now = clock ?? DateTime.now {
    _seed();
  }

  /// Where the fakes get "now" from; tests pass a fixed clock.
  final DateTime Function() now;

  final Map<String, Profile> profiles = {};
  final Map<String, FakeRelationship> relationships = {};

  /// In creation order (oldest first).
  final List<FakeJob> jobs = [];

  /// In creation order (oldest first). Never changed or removed.
  final List<FakeEntry> entries = [];

  /// Never changed or removed.
  final List<FakeDecision> decisions = [];

  /// Entries marked as "changed after saving" by [simulateTamper].
  final Set<String> tamperedEntryIds = {};

  String? currentUserId;
  int _nextId = 1;

  String newId(String prefix) => '$prefix-${_nextId++}';

  void _seed() {
    profiles[demoJewellerId] = const Profile(
      id: demoJewellerId,
      role: Role.jeweller,
      name: 'Suresh (Demo Jewellers)',
      language: 'en',
    );
    profiles[demoKarigarId] = const Profile(
      id: demoKarigarId,
      role: Role.karigar,
      name: 'Manjunath (Demo Karigar)',
      language: 'kn',
    );
    relationships[demoRelationshipId] = const FakeRelationship(
      id: demoRelationshipId,
      jewellerId: demoJewellerId,
      karigarId: demoKarigarId,
      defaultWastageBp: 300,
    );
    seedDemoJob();
  }

  /// Job A-214: 50.000 g of 22K issued, confirmed by the jeweller only.
  void seedDemoJob() {
    final today = _dateOnly(now());
    final job = addJob(
      const NewJob(
        relationshipId: demoRelationshipId,
        code: 'A-214',
        description: 'Bridal necklace',
        purityPpt: 916,
        wastageBp: 300,
      ),
      dueDate: today.add(const Duration(days: 7)),
      occasionDate: today.add(const Duration(days: 14)),
    );
    final entry = addEntry(
      job: job,
      kind: EntryKind.issue,
      createdBy: demoJewellerId,
      grossMg: 50000,
      purityPpt: 916,
      note: '50.000 g of 22K for the bridal necklace',
    );
    addDecision(entry, demoJewellerId, confirmed: true);
  }

  FakeJob addJob(NewJob job, {DateTime? dueDate, DateTime? occasionDate}) {
    final created = FakeJob(
      id: newId('job'),
      relationship: relationships[job.relationshipId]!,
      code: job.code,
      description: job.description,
      purityPpt: job.purityPpt,
      wastageBp: job.wastageBp,
      dueDate: dueDate ?? job.dueDate,
      occasionDate: occasionDate ?? job.occasionDate,
      createdAt: now(),
    );
    jobs.add(created);
    return created;
  }

  FakeEntry addEntry({
    required FakeJob job,
    required EntryKind kind,
    required String createdBy,
    int? grossMg,
    int stoneMg = 0,
    int? purityPpt,
    int? amountPaise,
    String? note,
  }) {
    if (job.archived) {
      throw StateError('Job ${job.code} is archived');
    }
    final entryNo = entries.where((e) => e.job == job).length + 1;
    final entry = FakeEntry(
      id: newId('entry'),
      job: job,
      entryNo: entryNo,
      kind: kind,
      grossMg: grossMg,
      stoneMg: stoneMg,
      purityPpt: purityPpt,
      // Checks the weights (no negatives, stones not above gross) too.
      fineMg: grossMg == null
          ? null
          : engine.fineMg(grossMg, stoneMg, purityPpt!),
      amountPaise: amountPaise,
      note: note,
      createdBy: createdBy,
      createdAt: now(),
    );
    entries.add(entry);
    return entry;
  }

  void addDecision(
    FakeEntry entry,
    String partyId, {
    required bool confirmed,
    String? comment,
  }) {
    if (entry.job.archived) {
      throw StateError('Job ${entry.job.code} is archived');
    }
    if (!entry.job.hasParty(partyId)) {
      throw StateError('Only the job\'s jeweller or karigar can decide');
    }
    if (decisionOf(entry, partyId) != null) {
      throw StateError('You already decided on entry #${entry.entryNo}');
    }
    decisions.add(FakeDecision(
      entry: entry,
      partyId: partyId,
      confirmed: confirmed,
      comment: comment,
    ));
  }

  FakeDecision? decisionOf(FakeEntry entry, String partyId) {
    for (final d in decisions) {
      if (d.entry == entry && d.partyId == partyId) return d;
    }
    return null;
  }

  EntryStatus statusOf(FakeEntry entry) {
    final j = decisionOf(entry, entry.job.relationship.jewellerId);
    final k = decisionOf(entry, entry.job.relationship.karigarId);
    if ((j != null && !j.confirmed) || (k != null && !k.confirmed)) {
      return EntryStatus.flagged;
    }
    if (j != null && k != null) return EntryStatus.agreed;
    return EntryStatus.pending;
  }

  /// True when [partyId] still has to confirm or flag [entry]. A flagged
  /// entry waits for a correction, not for a decision.
  bool isWaitingFor(FakeEntry entry, String partyId) =>
      decisionOf(entry, partyId) == null &&
      statusOf(entry) != EntryStatus.flagged;

  /// Demo helper for the tamper banner: marks entry [entryNo] of [jobId] as
  /// changed after it was saved, as `verify_job_chain` would report.
  void simulateTamper(String jobId, int entryNo) {
    final entry = entries.firstWhere(
        (e) => e.job.id == jobId && e.entryNo == entryNo,
        orElse: () => throw StateError('No entry #$entryNo in job $jobId'));
    tamperedEntryIds.add(entry.id);
  }

  // Helpers used by the repositories below.

  String get requireUserId =>
      currentUserId ?? (throw StateError('Nobody is logged in'));

  FakeJob jobById(String jobId) {
    for (final job in jobs) {
      if (job.id == jobId && job.hasParty(requireUserId)) return job;
    }
    throw StateError('No job $jobId');
  }

  FakeEntry entryById(String entryId) {
    for (final entry in entries) {
      if (entry.id == entryId && entry.job.hasParty(requireUserId)) {
        return entry;
      }
    }
    throw StateError('No entry $entryId');
  }

  LedgerEntryView viewOf(FakeEntry e) {
    final rel = e.job.relationship;
    final flag = decisions
        .where((d) => d.entry == e && !d.confirmed)
        .map((d) => d.comment)
        .firstOrNull;
    return LedgerEntryView(
      id: e.id,
      jobId: e.job.id,
      jobCode: e.job.code,
      entryNo: e.entryNo,
      kind: e.kind,
      grossMg: e.grossMg,
      stoneMg: e.stoneMg,
      purityPpt: e.purityPpt,
      fineMg: e.fineMg,
      amountPaise: e.amountPaise,
      note: e.note,
      createdByName: profiles[e.createdBy]!.name,
      createdAt: e.createdAt,
      status: statusOf(e),
      jewellerConfirmed: decisionOf(e, rel.jewellerId)?.confirmed ?? false,
      karigarConfirmed: decisionOf(e, rel.karigarId)?.confirmed ?? false,
      flagComment: flag,
      waitingForMe: isWaitingFor(e, requireUserId),
    );
  }

  /// open → returned once a return is agreed → settled once a settlement is
  /// agreed.
  JobStatus jobStatusOf(FakeJob job) {
    final agreed = entries
        .where((e) => e.job == job && statusOf(e) == EntryStatus.agreed)
        .map((e) => e.kind)
        .toSet();
    if (agreed.contains(EntryKind.settlement)) return JobStatus.settled;
    if (agreed.contains(EntryKind.returnPiece) ||
        agreed.contains(EntryKind.returnScrap)) {
      return JobStatus.returned;
    }
    return JobStatus.open;
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.store);
  final FakeStore store;

  @override
  Profile? get currentProfile =>
      store.currentUserId == null ? null : store.profiles[store.currentUserId];

  @override
  Future<Profile> signInAsDemo(Role role) async {
    store.currentUserId =
        role == Role.jeweller ? demoJewellerId : demoKarigarId;
    return currentProfile!;
  }

  @override
  Future<void> signOut() async {
    store.currentUserId = null;
  }
}

class FakeJobsRepository implements JobsRepository {
  FakeJobsRepository(this.store);
  final FakeStore store;

  @override
  Future<List<JobSummary>> myJobs() async {
    final me = store.requireUserId;
    final mine =
        store.jobs.where((j) => !j.archived && j.hasParty(me)).toList();
    return [
      for (final job in mine.reversed)
        JobSummary(
          id: job.id,
          code: job.code,
          description: job.description,
          purityPpt: job.purityPpt,
          wastageBp: job.wastageBp,
          dueDate: job.dueDate,
          occasionDate: job.occasionDate,
          status: store.jobStatusOf(job),
          counterpartName: store.profiles[me == job.relationship.jewellerId
                  ? job.relationship.karigarId
                  : job.relationship.jewellerId]!
              .name,
          waitingForMe: store.entries
              .where((e) => e.job == job && store.isWaitingFor(e, me))
              .length,
        ),
    ];
  }

  @override
  Future<List<KarigarOption>> myKarigars() async {
    final me = store.requireUserId;
    return [
      for (final rel in store.relationships.values)
        if (rel.jewellerId == me)
          KarigarOption(
            relationshipId: rel.id,
            karigarId: rel.karigarId,
            name: store.profiles[rel.karigarId]!.name,
            defaultWastageBp: rel.defaultWastageBp,
          ),
    ];
  }

  @override
  Future<String> createJobWithIssue(
    NewJob job, {
    required int grossMg,
    int stoneMg = 0,
  }) async {
    final me = store.requireUserId;
    final rel = store.relationships[job.relationshipId];
    if (rel == null || rel.jewellerId != me) {
      throw StateError('Only the jeweller can start a job with this karigar');
    }
    final code = job.code.trim();
    if (code.isEmpty || code.length > 20) {
      throw ArgumentError.value(job.code, 'code', 'must be 1 to 20 letters');
    }
    final taken = store.jobs.any(
        (j) => j.relationship == rel && !j.archived && j.code == code);
    if (taken) {
      throw StateError('Job $code already exists');
    }
    // The engine checks purity, wastage and the weights before anything is
    // saved, so a bad value leaves no half-made job behind.
    engine.fineMg(grossMg, stoneMg, job.purityPpt);
    engine.allowanceMg(0, job.wastageBp);

    final created = store.addJob(NewJob(
      relationshipId: job.relationshipId,
      code: code,
      description: job.description,
      purityPpt: job.purityPpt,
      wastageBp: job.wastageBp,
      dueDate: job.dueDate,
      occasionDate: job.occasionDate,
    ));
    final entry = store.addEntry(
      job: created,
      kind: EntryKind.issue,
      createdBy: me,
      grossMg: grossMg,
      stoneMg: stoneMg,
      purityPpt: job.purityPpt,
    );
    store.addDecision(entry, me, confirmed: true);
    return created.id;
  }
}

class FakeLedgerRepository implements LedgerRepository {
  FakeLedgerRepository(this.store);
  final FakeStore store;

  @override
  Future<List<LedgerEntryView>> timeline(String jobId) async {
    final job = store.jobById(jobId);
    return [
      for (final e in store.entries)
        if (e.job == job) store.viewOf(e),
    ];
  }

  @override
  Future<List<LedgerEntryView>> waitingForMe() async {
    final me = store.requireUserId;
    return [
      for (final e in store.entries)
        if (!e.job.archived && e.job.hasParty(me) && store.isWaitingFor(e, me))
          store.viewOf(e),
    ];
  }

  @override
  Future<void> confirm(String entryId) async {
    store.addDecision(store.entryById(entryId), store.requireUserId,
        confirmed: true);
  }

  @override
  Future<void> flag(String entryId, String comment) async {
    store.addDecision(store.entryById(entryId), store.requireUserId,
        confirmed: false, comment: comment);
  }

  @override
  Future<void> addReturn(
    String jobId,
    EntryKind kind, {
    required int grossMg,
    int stoneMg = 0,
    required int purityPpt,
    String? note,
  }) async {
    if (kind != EntryKind.returnPiece && kind != EntryKind.returnScrap) {
      throw ArgumentError.value(kind, 'kind', 'must be returnPiece or returnScrap');
    }
    final me = store.requireUserId;
    final entry = store.addEntry(
      job: store.jobById(jobId),
      kind: kind,
      createdBy: me,
      grossMg: grossMg,
      stoneMg: stoneMg,
      purityPpt: purityPpt,
      note: note,
    );
    store.addDecision(entry, me, confirmed: true);
  }

  @override
  Future<JobBalance> balance(String jobId) async {
    final job = store.jobById(jobId);
    // Only entries both parties agreed count, as in the job_balances view.
    // (Adjustments can't be made through the contract yet, so none exist.)
    final lines = [
      for (final e in store.entries)
        if (e.job == job && store.statusOf(e) == EntryStatus.agreed)
          if (_lineKinds[e.kind] case final lineKind?)
            engine.WeightLine(
              kind: lineKind,
              grossMg: e.grossMg!,
              stoneMg: e.stoneMg,
              purityPpt: e.purityPpt!,
            ),
    ];
    final r = engine.reconcile(lines, job.wastageBp);
    return JobBalance(
      issuedFineMg: r.issuedMg,
      returnedFineMg: r.returnedMg,
      lossMg: r.lossMg,
      allowanceMg: r.allowanceMg,
      excessMg: r.excessMg,
      withinAllowance: r.withinAllowance,
      looksWrong: r.looksWrong,
      purityPpt: job.purityPpt,
      wastageBp: job.wastageBp,
    );
  }

  static const _lineKinds = {
    EntryKind.issue: engine.LineKind.issue,
    EntryKind.returnPiece: engine.LineKind.returnPiece,
    EntryKind.returnScrap: engine.LineKind.returnScrap,
  };

  @override
  Future<List<int>> tamperedEntryNumbers(String jobId) async {
    final job = store.jobById(jobId);
    return [
      for (final e in store.entries)
        if (e.job == job && store.tamperedEntryIds.contains(e.id)) e.entryNo,
    ];
  }

  /// The choice is saved at the start of the entry's note
  /// (`deductFromLabour: reason`), because a ledger entry has no field for it.
  @override
  Future<void> settle(
    String jobId,
    SettlementChoice choice, {
    required int amountPaise,
    String note = '',
  }) async {
    if (amountPaise < 0) {
      throw ArgumentError.value(amountPaise, 'amountPaise', 'must not be negative');
    }
    final me = store.requireUserId;
    final entry = store.addEntry(
      job: store.jobById(jobId),
      kind: EntryKind.settlement,
      createdBy: me,
      amountPaise: amountPaise,
      note: note.isEmpty ? choice.name : '${choice.name}: $note',
    );
    store.addDecision(entry, me, confirmed: true);
  }
}

/// Fixed sample answers; the real ones come from Lyzr and Sarvam (H4, H5).
///
/// With a [store], it checks that the job or entry exists for the logged-in
/// person, like the other fakes. Without one (real data, before H4/H5) the
/// ids come from Supabase, so it answers without checking them.
class FakeAiRepository implements AiRepository {
  FakeAiRepository([this.store]);
  final FakeStore? store;

  @override
  Future<String> explainBalance(String jobId, String language) async {
    store?.jobById(jobId);
    return 'Sample explanation: FairGram compared the fine gold that came '
        'back with the gold issued and the agreed wastage. The real '
        'explanation will come from the AI assistant.';
  }

  @override
  Future<DisputeHelp> disputeHelp(String jobId, String language) async {
    store?.jobById(jobId);
    return const DisputeHelp(
      positions: [
        'Jeweller: more gold was lost than the agreed wastage allows.',
        'Karigar: the design needed extra filing and soldering.',
      ],
      options: [
        DisputeOption(
          option: 'Karigar returns the extra gold',
          whenFair: 'When the extra loss was avoidable.',
        ),
        DisputeOption(
          option: 'Deduct its value from labour',
          whenFair: 'When the karigar has no gold to return now.',
        ),
        DisputeOption(
          option: 'Jeweller accepts it with a reason',
          whenFair: 'When the design really needed more work.',
        ),
      ],
      note: 'Sample text. The AI only explains; you both decide.',
    );
  }

  @override
  Future<Uri> readAloud(String entryId, String language) async {
    store?.entryById(entryId);
    return Uri.parse('https://fairgram.test/audio/sample.mp3');
  }
}

class FakeDemoRepository implements DemoRepository {
  FakeDemoRepository(this.store);
  final FakeStore store;

  /// Archives every live job (their entries stay, as the ledger is
  /// append-only) and starts a fresh A-214.
  @override
  Future<void> resetDemo() async {
    for (final job in store.jobs) {
      job.archived = true;
    }
    store.seedDemoJob();
  }
}

// The store's own records. Only the fakes use these; screens only ever see
// the models.

class FakeRelationship {
  const FakeRelationship({
    required this.id,
    required this.jewellerId,
    required this.karigarId,
    required this.defaultWastageBp,
  });

  final String id;
  final String jewellerId;
  final String karigarId;
  final int defaultWastageBp;
}

class FakeJob {
  FakeJob({
    required this.id,
    required this.relationship,
    required this.code,
    required this.description,
    required this.purityPpt,
    required this.wastageBp,
    required this.dueDate,
    required this.occasionDate,
    required this.createdAt,
  });

  final String id;
  final FakeRelationship relationship;
  final String code;
  final String description;
  final int purityPpt;
  final int wastageBp;
  final DateTime? dueDate;
  final DateTime? occasionDate;
  final DateTime createdAt;

  /// Set by Reset demo; the only thing about a job that ever changes here.
  bool archived = false;

  bool hasParty(String userId) =>
      relationship.jewellerId == userId || relationship.karigarId == userId;
}

class FakeEntry {
  const FakeEntry({
    required this.id,
    required this.job,
    required this.entryNo,
    required this.kind,
    required this.grossMg,
    required this.stoneMg,
    required this.purityPpt,
    required this.fineMg,
    required this.amountPaise,
    required this.note,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final FakeJob job;
  final int entryNo;
  final EntryKind kind;
  final int? grossMg;
  final int stoneMg;
  final int? purityPpt;
  final int? fineMg;
  final int? amountPaise;
  final String? note;
  final String createdBy;
  final DateTime createdAt;
}

class FakeDecision {
  const FakeDecision({
    required this.entry,
    required this.partyId,
    required this.confirmed,
    this.comment,
  });

  final FakeEntry entry;
  final String partyId;

  /// true = confirmed, false = flagged.
  final bool confirmed;
  final String? comment;
}

DateTime _dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);
