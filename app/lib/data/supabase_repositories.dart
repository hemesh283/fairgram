/// The real repositories: the same contract as `fake_repositories.dart`, but
/// backed by the Supabase database from
/// `supabase/migrations/20261208120000_init.sql`.
///
/// How they map onto the database:
/// - reads use the tables (`profiles`, `relationships`, `jobs`,
///   `ledger_entries`, `entry_confirmations`) and the views `entry_status`
///   (each entry's two decisions) and `job_balances` (the numbers);
/// - writes are only ever inserts. A new entry sends its job, kind, weights,
///   purity, amount and note; the database trigger fills in `entry_no`,
///   `created_at`, `prev_hash` and `hash`, so the app never sends them;
/// - the tamper check calls the database function `verify_job_chain`.
///
/// Row level security makes every query see only the logged-in person's own
/// jobs. No gold maths happens here: fine gold comes from the database's
/// `fine_mg` column and balances from `job_balances`.
///
/// The functions at the top turn database rows (JSON maps) into models. They
/// are public so `test/data/supabase_repositories_test.dart` can check them
/// without a database.
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/weight_engine.dart' as engine;
import 'app_config.dart';
import 'models.dart';
import 'repositories.dart';
import 'voice_player.dart';

/// One row from Supabase, as a JSON map.
typedef DbRow = Map<String, dynamic>;

// ---------------------------------------------------------------------------
// Rows → models
// ---------------------------------------------------------------------------

const _kindNames = {
  EntryKind.issue: 'issue',
  EntryKind.returnPiece: 'return_piece',
  EntryKind.returnScrap: 'return_scrap',
  EntryKind.adjustment: 'adjustment',
  EntryKind.settlement: 'settlement',
  EntryKind.payment: 'payment',
};

/// The database's name for [kind] (`returnPiece` → `return_piece`).
String entryKindToDb(EntryKind kind) => _kindNames[kind]!;

/// The [EntryKind] for a database name (`return_piece` → `returnPiece`).
EntryKind entryKindFromDb(String name) {
  for (final pair in _kindNames.entries) {
    if (pair.value == name) return pair.key;
  }
  throw ArgumentError.value(name, 'name', 'unknown entry kind');
}

/// A date column's value, such as `2026-12-16`.
String dbDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

int _int(Object? value) => (value as num).toInt();
int? _intOrNull(Object? value) => value == null ? null : _int(value);
DateTime? _dateOrNull(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

Profile profileFromRow(DbRow row) => Profile(
  id: row['id'] as String,
  role: Role.values.byName(row['role'] as String),
  name: row['name'] as String,
  language: row['language'] as String,
);

/// A row of `relationships`: one jeweller and one karigar.
class DbRelationship {
  const DbRelationship({
    required this.id,
    required this.jewellerId,
    required this.karigarId,
    required this.defaultWastageBp,
  });

  factory DbRelationship.fromRow(DbRow row) => DbRelationship(
    id: row['id'] as String,
    jewellerId: row['jeweller_id'] as String,
    karigarId: row['karigar_id'] as String,
    defaultWastageBp: _int(row['default_wastage_bp']),
  );

  final String id;
  final String jewellerId;
  final String karigarId;
  final int defaultWastageBp;

  /// The other party's id, seen from [me].
  String counterpartOf(String me) => me == jewellerId ? karigarId : jewellerId;
}

/// True when the person whose decision column is checked has not confirmed
/// or flagged this `entry_status` row yet. A flagged entry waits for a
/// correction, not for a decision (as in the fakes).
bool isWaitingFor(DbRow status, {required bool meIsJeweller}) =>
    status[meIsJeweller ? 'jeweller_decision' : 'karigar_decision'] == null &&
    status['status'] != 'flagged';

/// open → returned once a return is agreed → settled once a settlement is
/// agreed. Worked out from the job's `entry_status` rows, as in the fakes;
/// `jobs.status` is not used.
JobStatus jobStatusFromStatuses(Iterable<DbRow> statuses) {
  final agreedKinds = {
    for (final s in statuses)
      if (s['status'] == 'agreed') s['kind'] as String,
  };
  if (agreedKinds.contains('settlement')) return JobStatus.settled;
  if (agreedKinds.contains('return_piece') ||
      agreedKinds.contains('return_scrap')) {
    return JobStatus.returned;
  }
  return JobStatus.open;
}

/// A `jobs` row as seen by [me]. [statuses] are the job's `entry_status`
/// rows.
JobSummary jobSummaryFromRows({
  required DbRow job,
  required DbRelationship relationship,
  required Map<String, Profile> profiles,
  required Iterable<DbRow> statuses,
  required String me,
}) {
  final meIsJeweller = me == relationship.jewellerId;
  return JobSummary(
    id: job['id'] as String,
    code: job['code'] as String,
    description: job['description'] as String,
    purityPpt: _int(job['purity_ppt']),
    wastageBp: _int(job['wastage_bp']),
    dueDate: _dateOrNull(job['due_date']),
    occasionDate: _dateOrNull(job['occasion_date']),
    status: jobStatusFromStatuses(statuses),
    counterpartName: profiles[relationship.counterpartOf(me)]?.name ?? '',
    waitingForMe: statuses
        .where((s) => isWaitingFor(s, meIsJeweller: meIsJeweller))
        .length,
  );
}

/// A `ledger_entries` row with its `entry_status` row, as seen by [me].
LedgerEntryView ledgerEntryViewFromRows({
  required DbRow entry,
  required DbRow status,
  required String jobCode,
  required DbRelationship relationship,
  required Map<String, Profile> profiles,
  required String me,
  String? flagComment,
}) {
  return LedgerEntryView(
    id: entry['id'] as String,
    jobId: entry['job_id'] as String,
    jobCode: jobCode,
    entryNo: _int(entry['entry_no']),
    kind: entryKindFromDb(entry['kind'] as String),
    grossMg: _intOrNull(entry['gross_mg']),
    stoneMg: _intOrNull(entry['stone_mg']) ?? 0,
    purityPpt: _intOrNull(entry['purity_ppt']),
    fineMg: _intOrNull(entry['fine_mg']),
    amountPaise: _intOrNull(entry['amount_paise']),
    note: entry['note'] as String?,
    createdByName: profiles[entry['created_by']]?.name ?? '',
    // Stored in UTC; shown in the phone's time.
    createdAt: DateTime.parse(entry['created_at'] as String).toLocal(),
    status: EntryStatus.values.byName(status['status'] as String),
    jewellerConfirmed: status['jeweller_decision'] == 'confirmed',
    karigarConfirmed: status['karigar_decision'] == 'confirmed',
    flagComment: flagComment,
    waitingForMe: isWaitingFor(
      status,
      meIsJeweller: me == relationship.jewellerId,
    ),
  );
}

/// The first flag comment of each entry, from `entry_confirmations` rows
/// with decision `flagged`, oldest first.
Map<String, String?> flagCommentsFromRows(Iterable<DbRow> flagged) {
  final comments = <String, String?>{};
  for (final row in flagged) {
    comments.putIfAbsent(
      row['entry_id'] as String,
      () => row['comment'] as String?,
    );
  }
  return comments;
}

/// A `job_balances` row. The view has no purity, so it comes from the job.
JobBalance jobBalanceFromRow(DbRow row, {required int purityPpt}) => JobBalance(
  issuedFineMg: _int(row['issued_fine_mg']),
  returnedFineMg: _int(row['returned_fine_mg']),
  lossMg: _int(row['loss_mg']),
  allowanceMg: _int(row['allowance_mg']),
  excessMg: _int(row['excess_mg']),
  withinAllowance: row['within_allowance'] as bool,
  looksWrong: row['looks_wrong'] as bool,
  purityPpt: purityPpt,
  wastageBp: _int(row['wastage_bp']),
);

/// The entry numbers in `verify_job_chain`'s result, each once, smallest
/// first. One entry can have several problems.
List<int> tamperedEntryNumbersFromRows(List<dynamic> rows) {
  final numbers = {for (final r in rows) _int((r as Map)['entry_no'])}.toList()
    ..sort();
  return numbers;
}

/// A settlement's note: the choice first (`deductFromLabour: reason`), as in
/// the fakes, because a ledger entry has no column for the choice.
String settlementNote(SettlementChoice choice, String note) =>
    note.isEmpty ? choice.name : '${choice.name}: $note';

// ---------------------------------------------------------------------------
// Reading helpers shared by the jobs and ledger repositories
// ---------------------------------------------------------------------------

const _jobColumns =
    'id, relationship_id, code, description, purity_ppt, '
    'wastage_bp, due_date, occasion_date, created_at';
const _entryColumns =
    'id, job_id, entry_no, kind, gross_mg, stone_mg, '
    'purity_ppt, fine_mg, amount_paise, note, created_by, created_at';
const _statusColumns =
    'entry_id, job_id, kind, status, jeweller_decision, karigar_decision';

class _Reader {
  _Reader(this.client);
  final SupabaseClient client;

  /// The logged-in person's id.
  String get me =>
      client.auth.currentUser?.id ?? (throw StateError('Nobody is logged in'));

  /// My relationships, by id (row level security shows only mine).
  Future<Map<String, DbRelationship>> relationships() async {
    final rows = await client
        .from('relationships')
        .select('id, jeweller_id, karigar_id, default_wastage_bp');
    return {for (final r in rows) r['id'] as String: DbRelationship.fromRow(r)};
  }

  /// Me and the people I work with, by id.
  Future<Map<String, Profile>> profiles() async {
    final rows = await client
        .from('profiles')
        .select('id, role, name, language');
    return {for (final r in rows) r['id'] as String: profileFromRow(r)};
  }

  /// My jobs that are not archived, newest first.
  Future<List<DbRow>> liveJobs() => client
      .from('jobs')
      .select(_jobColumns)
      .isFilter('archived_at', null)
      .order('created_at', ascending: false);

  Future<DbRow> job(String jobId) async {
    final row = await client
        .from('jobs')
        .select(_jobColumns)
        .eq('id', jobId)
        .maybeSingle();
    return row ?? (throw StateError('No job $jobId'));
  }

  Future<List<DbRow>> statuses(List<String> jobIds) async {
    if (jobIds.isEmpty) return [];
    return client
        .from('entry_status')
        .select(_statusColumns)
        .inFilter('job_id', jobIds);
  }

  /// Every entry of [jobs], with both decisions and any flag comment.
  Future<List<LedgerEntryView>> entryViews(List<DbRow> jobs) async {
    if (jobs.isEmpty) return [];
    final me = this.me;
    final jobIds = [for (final j in jobs) j['id'] as String];
    final jobsById = {for (final j in jobs) j['id'] as String: j};

    final rels = await relationships();
    final people = await profiles();
    final entries = await client
        .from('ledger_entries')
        .select(_entryColumns)
        .inFilter('job_id', jobIds);
    final statusById = {
      for (final s in await statuses(jobIds)) s['entry_id'] as String: s,
    };
    final entryIds = [for (final e in entries) e['id'] as String];
    final flagged = entryIds.isEmpty
        ? <DbRow>[]
        : await client
              .from('entry_confirmations')
              .select('entry_id, comment')
              .eq('decision', 'flagged')
              .inFilter('entry_id', entryIds)
              .order('created_at');
    final comments = flagCommentsFromRows(flagged);

    final views = [
      for (final e in entries)
        ledgerEntryViewFromRows(
          entry: e,
          status: statusById[e['id']]!,
          jobCode: jobsById[e['job_id']]!['code'] as String,
          relationship: rels[jobsById[e['job_id']]!['relationship_id']]!,
          profiles: people,
          me: me,
          flagComment: comments[e['id']],
        ),
    ];
    // Oldest first, as in the fakes.
    views.sort((a, b) {
      final byTime = a.createdAt.compareTo(b.createdAt);
      return byTime != 0 ? byTime : a.entryNo.compareTo(b.entryNo);
    });
    return views;
  }

  /// Adds an entry and my confirmation of it, as the fakes do: whoever
  /// records something has agreed to it. Returns the entry's id.
  ///
  /// [values] never contain entry_no, created_at, prev_hash or hash: the
  /// database trigger sets those.
  Future<String> addEntryConfirmedByMe(DbRow values) async {
    final me = this.me;
    final entry = await client
        .from('ledger_entries')
        .insert({...values, 'created_by': me})
        .select('id')
        .single();
    final entryId = entry['id'] as String;
    await client.from('entry_confirmations').insert({
      'entry_id': entryId,
      'party_id': me,
      'decision': 'confirmed',
    });
    return entryId;
  }
}

// ---------------------------------------------------------------------------
// The repositories
// ---------------------------------------------------------------------------

/// The `profiles` row of the person with this user id.
Future<DbRow> fetchProfileRow(SupabaseClient client, String userId) => client
    .from('profiles')
    .select('id, role, name, language')
    .eq('id', userId)
    .single();

/// Who is already logged in when the app starts, for example after a page
/// reload: Supabase keeps the login in the browser or phone, but not the
/// person's profile. `main()` calls this once, before the first screen.
///
/// [userId] is the saved login's user id, null when there is none. Answers
/// null when nobody is logged in or the profile can't be read in [timeout],
/// so a bad connection never stops the app from opening.
Future<Profile?> loadSavedProfile(
  String? userId,
  Future<DbRow> Function(String userId) fetchRow, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  if (userId == null) return null;
  try {
    return profileFromRow(await fetchRow(userId).timeout(timeout));
  } catch (_) {
    return null;
  }
}

class SupabaseAuthRepository implements AuthRepository {
  /// [savedProfile] is the person who was already logged in when the app
  /// started (see [loadSavedProfile]), or null.
  SupabaseAuthRepository(this.client, {Profile? savedProfile})
    : _profile = savedProfile;
  final SupabaseClient client;

  Profile? _profile;

  @override
  Profile? get currentProfile =>
      client.auth.currentUser?.id == _profile?.id ? _profile : null;

  @override
  Future<Profile> signInAsDemo(Role role) async {
    final (email, password) = role == Role.jeweller
        ? (AppConfig.demoJewellerEmail, AppConfig.demoJewellerPassword)
        : (AppConfig.demoKarigarEmail, AppConfig.demoKarigarPassword);
    if (email.isEmpty || password.isEmpty) {
      throw StateError('The demo ${role.name} login is missing from env.json');
    }
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final row = await fetchProfileRow(client, response.user!.id);
    final profile = profileFromRow(row);
    if (profile.role != role) {
      await signOut();
      throw StateError('$email is not a ${role.name}');
    }
    return _profile = profile;
  }

  @override
  Future<void> signOut() async {
    _profile = null;
    await client.auth.signOut();
  }
}

class SupabaseJobsRepository implements JobsRepository {
  SupabaseJobsRepository(SupabaseClient client) : _db = _Reader(client);
  final _Reader _db;

  @override
  Future<List<JobSummary>> myJobs() async {
    final me = _db.me;
    final jobs = await _db.liveJobs();
    final rels = await _db.relationships();
    final people = await _db.profiles();
    final statuses = await _db.statuses([
      for (final j in jobs) j['id'] as String,
    ]);
    return [
      for (final job in jobs)
        jobSummaryFromRows(
          job: job,
          relationship: rels[job['relationship_id']]!,
          profiles: people,
          statuses: statuses.where((s) => s['job_id'] == job['id']),
          me: me,
        ),
    ];
  }

  @override
  Future<List<KarigarOption>> myKarigars() async {
    final me = _db.me;
    final rels = await _db.relationships();
    final people = await _db.profiles();
    return [
      for (final rel in rels.values)
        if (rel.jewellerId == me)
          KarigarOption(
            relationshipId: rel.id,
            karigarId: rel.karigarId,
            name: people[rel.karigarId]?.name ?? '',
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
    final me = _db.me;
    final rel = (await _db.relationships())[job.relationshipId];
    if (rel == null || rel.jewellerId != me) {
      throw StateError('Only the jeweller can start a job with this karigar');
    }
    final code = job.code.trim();
    if (code.isEmpty || code.length > 20) {
      throw ArgumentError.value(job.code, 'code', 'must be 1 to 20 letters');
    }
    // As in the fakes: the engine checks purity, wastage and the weights
    // before anything is saved. Only a check; the database works out fine_mg.
    engine.fineMg(grossMg, stoneMg, job.purityPpt);
    engine.allowanceMg(0, job.wastageBp);

    final created = await _db.client
        .from('jobs')
        .insert({
          'relationship_id': job.relationshipId,
          'code': code,
          'description': job.description,
          'purity_ppt': job.purityPpt,
          'wastage_bp': job.wastageBp,
          'due_date': job.dueDate == null ? null : dbDate(job.dueDate!),
          'occasion_date': job.occasionDate == null
              ? null
              : dbDate(job.occasionDate!),
        })
        .select('id')
        .single();
    final jobId = created['id'] as String;
    await _db.addEntryConfirmedByMe({
      'job_id': jobId,
      'kind': entryKindToDb(EntryKind.issue),
      'gross_mg': grossMg,
      'stone_mg': stoneMg,
      'purity_ppt': job.purityPpt,
    });
    return jobId;
  }
}

class SupabaseLedgerRepository implements LedgerRepository {
  SupabaseLedgerRepository(SupabaseClient client) : _db = _Reader(client);
  final _Reader _db;

  @override
  Future<List<LedgerEntryView>> timeline(String jobId) async {
    final views = await _db.entryViews([await _db.job(jobId)]);
    return views..sort((a, b) => a.entryNo.compareTo(b.entryNo));
  }

  @override
  Future<List<LedgerEntryView>> waitingForMe() async {
    final views = await _db.entryViews(await _db.liveJobs());
    return [
      for (final v in views)
        if (v.waitingForMe) v,
    ];
  }

  @override
  Future<void> confirm(String entryId) => _decide(entryId, 'confirmed');

  @override
  Future<void> flag(String entryId, String comment) =>
      _decide(entryId, 'flagged', comment: comment);

  /// A second decision by the same person is refused by the database
  /// (one per party per entry).
  Future<void> _decide(String entryId, String decision, {String? comment}) =>
      _db.client.from('entry_confirmations').insert({
        'entry_id': entryId,
        'party_id': _db.me,
        'decision': decision,
        // `?` leaves the key out when there is no comment (a confirm).
        'comment': ?comment,
      });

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
      throw ArgumentError.value(
        kind,
        'kind',
        'must be returnPiece or returnScrap',
      );
    }
    engine.fineMg(grossMg, stoneMg, purityPpt); // checks the weights only
    await _db.addEntryConfirmedByMe({
      'job_id': jobId,
      'kind': entryKindToDb(kind),
      'gross_mg': grossMg,
      'stone_mg': stoneMg,
      'purity_ppt': purityPpt,
      'note': note,
    });
  }

  @override
  Future<JobBalance> balance(String jobId) async {
    final job = await _db.job(jobId);
    final row = await _db.client
        .from('job_balances')
        .select(
          'job_id, wastage_bp, issued_fine_mg, returned_fine_mg, '
          'loss_mg, allowance_mg, excess_mg, within_allowance, looks_wrong',
        )
        .eq('job_id', jobId)
        .single();
    return jobBalanceFromRow(row, purityPpt: _int(job['purity_ppt']));
  }

  @override
  Future<List<int>> tamperedEntryNumbers(String jobId) async {
    final List<dynamic> rows = await _db.client.rpc(
      'verify_job_chain',
      params: {'p_job_id': jobId},
    );
    return tamperedEntryNumbersFromRows(rows);
  }

  @override
  Future<void> settle(
    String jobId,
    SettlementChoice choice, {
    required int amountPaise,
    String note = '',
  }) async {
    if (amountPaise < 0) {
      throw ArgumentError.value(
        amountPaise,
        'amountPaise',
        'must not be negative',
      );
    }
    await _db.addEntryConfirmedByMe({
      'job_id': jobId,
      'kind': entryKindToDb(EntryKind.settlement),
      'amount_paise': amountPaise,
      'note': settlementNote(choice, note),
    });
  }
}

// ---------------------------------------------------------------------------
// Reset demo: calls the Edge Function supabase/functions/reset-demo
// ---------------------------------------------------------------------------

/// Calls an Edge Function by name. The real one is
/// `client.functions.invoke`; tests pass a stand-in so no network is needed.
typedef InvokeFunction = Future<FunctionResponse> Function(String functionName);

/// Why a reset failed. [status] is the function's HTTP status, or 0 when
/// Supabase couldn't be reached at all.
class DemoResetException implements Exception {
  const DemoResetException(this.status);
  final int status;

  String get message => switch (status) {
    0 => 'Could not reach the server. Check the internet connection.',
    401 => 'Reset needs a demo login.',
    403 => 'Only the demo accounts can reset the demo.',
    409 => 'Demo data is missing on the server (run supabase/seed.sql).',
    _ => 'Reset failed (error $status). Try again.',
  };

  @override
  String toString() => message;
}

class SupabaseDemoRepository implements DemoRepository {
  /// The real one: calls the function through [client].
  SupabaseDemoRepository(SupabaseClient client, this.auth)
    : invoke = ((name) => client.functions.invoke(name));

  /// For tests: [invoke] stands in for the network call.
  SupabaseDemoRepository.withInvoke(this.invoke, this.auth);

  final InvokeFunction invoke;
  final AuthRepository auth;

  /// Asks the server to archive the demo jobs and make a fresh A-214.
  ///
  /// The function only accepts a demo login. The Reset button is on the
  /// login screen, where nobody may be logged in yet, so in that case this
  /// logs in as the demo jeweller just for the call and logs out again.
  @override
  Future<void> resetDemo() async {
    final signedInHere = auth.currentProfile == null;
    if (signedInHere) await auth.signInAsDemo(Role.jeweller);
    try {
      final FunctionResponse response;
      try {
        response = await invoke('reset-demo');
      } on FunctionException catch (e) {
        // Any non-2xx answer, or no answer at all (status 0).
        throw DemoResetException(e.status);
      }
      final data = response.data;
      if (response.status != 200 || data is! Map || data['ok'] != true) {
        throw DemoResetException(response.status);
      }
    } finally {
      if (signedInHere) await auth.signOut();
    }
  }
}

// ---------------------------------------------------------------------------
// AI help: calls the Edge Functions supabase/functions/agent-reconcile and
// agent-dispute, which ask the Lyzr agents. The app never talks to Lyzr and
// never holds its key; it sends only the job id and the language. The
// function reads the numbers from the database itself.
// ---------------------------------------------------------------------------

/// Calls an Edge Function by name with a JSON [body]. The real one is
/// `client.functions.invoke`; tests pass a stand-in.
typedef InvokeFunctionWithBody = Future<FunctionResponse> Function(
  String functionName,
  Map<String, dynamic> body,
);

/// Why AI help failed. [status] is the function's HTTP status, or 0 when
/// Supabase couldn't be reached at all. [serverMessage] is the function's
/// own `error` text, when it sent one.
class AiException implements Exception {
  const AiException(this.status, [this.serverMessage]);
  final int status;
  final String? serverMessage;

  String get message => switch (status) {
    0 => 'Could not reach the server. Check the internet connection.',
    401 => 'Please log in again.',
    404 => 'Job not found.',
    503 => 'The AI helper is not set up on the server yet.',
    // 502: Lyzr failed or its reply was refused; the function says which.
    _ => serverMessage ?? 'The AI helper failed (error $status). Try again.',
  };

  @override
  String toString() => message;
}

class SupabaseAiRepository implements AiRepository {
  /// The real one: calls the functions through [client] and plays voice
  /// summaries with [player].
  SupabaseAiRepository(SupabaseClient client, this.player)
    : invoke = ((name, body) => client.functions.invoke(name, body: body));

  /// For tests: [invoke] stands in for the network call and [player] for
  /// the speaker.
  SupabaseAiRepository.withInvoke(this.invoke, this.player);

  final InvokeFunctionWithBody invoke;
  final VoicePlayer player;

  /// The plain-language explanation of the job's balance.
  @override
  Future<String> explainBalance(String jobId, String language) async {
    final content = await _ask('agent-reconcile', jobId, language);
    final text = content['text'];
    if (text is! String || text.trim().isEmpty) throw const AiException(502);
    return text;
  }

  /// Both sides' positions and fair settle options. The AI suggests; the
  /// jeweller and the karigar decide.
  @override
  Future<DisputeHelp> disputeHelp(String jobId, String language) async {
    final content = await _ask('agent-dispute', jobId, language);
    final positions = content['positions'];
    final options = content['options'];
    final note = content['note'];
    if (positions is! List || options is! List || note is! String) {
      throw const AiException(502);
    }
    return DisputeHelp(
      positions: [for (final p in positions) p.toString()],
      options: [
        for (final o in options)
          if (o is Map)
            DisputeOption(
              option: o['option'].toString(),
              whenFair: o['when_fair'].toString(),
            ),
      ],
      note: note,
    );
  }

  /// Asks the read-aloud Edge Function for a spoken summary of the entry
  /// (Sarvam speaks a fixed sentence built from the database), starts
  /// playing it and returns its link. The link works for about 10 minutes.
  /// Playback runs on; `player.done` says when it ends.
  @override
  Future<Uri> readAloud(String entryId, String language) async {
    final data = await _call('read-aloud', {
      'entryId': entryId,
      'language': language,
    });
    final url = Uri.tryParse(data['url'] is String ? data['url'] : '');
    if (url == null || !(url.isScheme('https') || url.isScheme('http'))) {
      throw const AiException(502);
    }
    try {
      await player.play(url);
    } catch (_) {
      throw const AiException(502, 'Could not play the voice summary.');
    }
    return url;
  }

  /// Calls [function] and returns the saved answer's `content`.
  Future<Map<String, dynamic>> _ask(
    String function,
    String jobId,
    String language,
  ) async {
    final data = await _call(function, {'jobId': jobId, 'language': language});
    final content = data['content'];
    if (content is! Map) throw const AiException(200);
    return Map<String, dynamic>.from(content);
  }

  /// Calls [function] with [body]; returns its answer when it is
  /// `{ ok: true, ... }`, otherwise throws an [AiException].
  Future<Map<String, dynamic>> _call(
    String function,
    Map<String, dynamic> body,
  ) async {
    final FunctionResponse response;
    try {
      response = await invoke(function, body);
    } on FunctionException catch (e) {
      // Any non-2xx answer, or no answer at all (status 0).
      final details = e.details;
      final error = details is Map ? details['error'] : null;
      throw AiException(e.status, error is String ? error : null);
    }
    final data = response.data;
    if (response.status != 200 || data is! Map || data['ok'] != true) {
      throw AiException(response.status);
    }
    return Map<String, dynamic>.from(data);
  }
}
