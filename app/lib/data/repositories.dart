/// The app contract: everything a screen can ask for or do.
///
/// Screens use only these abstract classes, through the providers in
/// `providers.dart`. Two versions keep these promises: the fake one
/// (`fake_repositories.dart`, demo data in memory) and the real one (Supabase,
/// task H2). Changing a name or signature here means updating the contract in
/// `docs/TEAM_PLAN.md` too.
library;

import 'models.dart';

/// Who is logged in.
abstract class AuthRepository {
  /// The logged-in person, or null when nobody is.
  Profile? get currentProfile;

  /// Logs in as the demo jeweller or the demo karigar.
  Future<Profile> signInAsDemo(Role role);

  Future<void> signOut();
}

/// The logged-in person's jobs.
abstract class JobsRepository {
  /// Newest first; archived jobs are hidden.
  Future<List<JobSummary>> myJobs();

  /// The karigars this jeweller works with. Jeweller only.
  Future<List<KarigarOption>> myKarigars();

  /// Creates [job] and its first issue entry, confirmed by the jeweller and
  /// waiting for the karigar. Returns the new job's id.
  Future<String> createJobWithIssue(
    NewJob job, {
    required int grossMg,
    int stoneMg = 0,
  });
}

/// The append-only ledger. Entries are never changed: a decision, a flag or a
/// correction is always something new added.
abstract class LedgerRepository {
  /// Every entry of a job, oldest first.
  Future<List<LedgerEntryView>> timeline(String jobId);

  /// Every entry, in all my jobs, that I have not yet confirmed or flagged.
  Future<List<LedgerEntryView>> waitingForMe();

  /// Records my "yes, this is right" on an entry.
  Future<void> confirm(String entryId);

  /// Records my "something's wrong" on an entry, with a comment.
  Future<void> flag(String entryId, String comment);

  /// Adds returned pieces or scrap ([kind] is `returnPiece` or
  /// `returnScrap`), confirmed by me and waiting for the other party.
  Future<void> addReturn(
    String jobId,
    EntryKind kind, {
    required int grossMg,
    int stoneMg = 0,
    required int purityPpt,
    String? note,
  });

  /// The job's numbers, counting only entries both parties agreed.
  Future<JobBalance> balance(String jobId);

  /// Entry numbers changed after they were saved. Empty list = record intact.
  Future<List<int>> tamperedEntryNumbers(String jobId);

  /// Proposes a settlement, confirmed by me and waiting for the other party.
  Future<void> settle(
    String jobId,
    SettlementChoice choice, {
    required int amountPaise,
    String note = '',
  });
}

/// AI help. Explains numbers the engine or database produced; never
/// calculates.
abstract class AiRepository {
  Future<String> explainBalance(String jobId, String language);

  Future<DisputeHelp> disputeHelp(String jobId, String language);

  /// URL of an audio file reading the entry aloud.
  Future<Uri> readAloud(String entryId, String language);
}

/// Demo controls.
abstract class DemoRepository {
  /// Archives the demo jobs and starts a fresh A-214.
  Future<void> resetDemo();
}
