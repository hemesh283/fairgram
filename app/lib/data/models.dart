/// FairGram's data models: the shapes of data that screens receive from the
/// repositories (see `repositories.dart`).
///
/// Plain Dart classes, no code generation. Units follow AGENTS.md and are
/// always whole numbers: weights in milligrams, purity in parts per thousand,
/// wastage in basis points, money in paise.
library;

/// Which side of the counter a person is on.
enum Role { jeweller, karigar }

/// What a ledger entry records. Matches the database's `entry_kind`.
enum EntryKind {
  /// Gold given to the karigar.
  issue,

  /// Finished pieces returned to the jeweller.
  returnPiece,

  /// Scrap and filings returned to the jeweller.
  returnScrap,

  /// A correction of an earlier issue or return entry.
  adjustment,

  /// The agreed settlement of a job (money, no weight).
  settlement,

  /// Labour paid (money, no weight).
  payment,
}

/// Where an entry stands between the two parties.
enum EntryStatus {
  /// At least one party has not decided yet.
  pending,

  /// Both parties confirmed it. Only agreed entries count.
  agreed,

  /// One party said "something's wrong".
  flagged,
}

/// Where a job stands.
enum JobStatus { open, returned, settled }

/// How an excess (loss beyond the allowance) is settled.
enum SettlementChoice {
  /// The karigar gives back the excess gold.
  karigarReturnsGold,

  /// The excess is taken off the karigar's labour payment.
  deductFromLabour,

  /// The jeweller accepts the excess, with a written reason.
  acceptWithReason,

  /// Nothing to settle: the loss was within the allowance.
  noExcess,
}

/// The person who is logged in.
class Profile {
  const Profile({
    required this.id,
    required this.role,
    required this.name,
    required this.language,
  });

  final String id;
  final Role role;
  final String name;

  /// `en`, `kn` or `hi`.
  final String language;
}

/// A karigar the jeweller works with, for the "new job" picker.
class KarigarOption {
  const KarigarOption({
    required this.relationshipId,
    required this.karigarId,
    required this.name,
    required this.defaultWastageBp,
  });

  final String relationshipId;
  final String karigarId;
  final String name;

  /// The wastage normally agreed with this karigar (300 = 3%).
  final int defaultWastageBp;
}

/// One job in a list.
class JobSummary {
  const JobSummary({
    required this.id,
    required this.code,
    required this.description,
    required this.purityPpt,
    required this.wastageBp,
    this.dueDate,
    this.occasionDate,
    required this.status,
    required this.counterpartName,
    required this.waitingForMe,
  });

  final String id;

  /// The job's short name, such as `A-214`.
  final String code;
  final String description;
  final int purityPpt;
  final int wastageBp;
  final DateTime? dueDate;

  /// The wedding or festival the piece is for.
  final DateTime? occasionDate;
  final JobStatus status;

  /// The other party: the karigar's name for a jeweller, and the other way
  /// round.
  final String counterpartName;

  /// How many entries of this job the logged-in person still has to confirm.
  final int waitingForMe;
}

/// One entry in a job's timeline, with both parties' decisions.
class LedgerEntryView {
  const LedgerEntryView({
    required this.id,
    required this.jobId,
    required this.jobCode,
    required this.entryNo,
    required this.kind,
    this.grossMg,
    this.stoneMg = 0,
    this.purityPpt,
    this.fineMg,
    this.amountPaise,
    this.note,
    required this.createdByName,
    required this.createdAt,
    required this.status,
    required this.jewellerConfirmed,
    required this.karigarConfirmed,
    this.flagComment,
    required this.waitingForMe,
  });

  final String id;
  final String jobId;
  final String jobCode;

  /// 1, 2, 3… within the job.
  final int entryNo;
  final EntryKind kind;

  /// Weight on the scale. Null for money entries (settlement, payment).
  final int? grossMg;
  final int stoneMg;

  /// Null for money entries.
  final int? purityPpt;

  /// Fine gold, worked out by the weight engine or the database. Null for
  /// money entries.
  final int? fineMg;

  /// Null for weighed entries.
  final int? amountPaise;
  final String? note;
  final String createdByName;
  final DateTime createdAt;
  final EntryStatus status;
  final bool jewellerConfirmed;
  final bool karigarConfirmed;

  /// What the party who flagged the entry wrote.
  final String? flagComment;

  /// True when the logged-in person has not yet confirmed or flagged it.
  final bool waitingForMe;
}

/// A job's agreed numbers: fine gold out and back, and how the loss compares
/// with the agreed wastage. All weights are fine gold in milligrams; use
/// `fineToGrossMg` from the weight engine to show them in the job's purity.
class JobBalance {
  const JobBalance({
    required this.issuedFineMg,
    required this.returnedFineMg,
    required this.lossMg,
    required this.allowanceMg,
    required this.excessMg,
    required this.withinAllowance,
    required this.looksWrong,
    required this.purityPpt,
    required this.wastageBp,
  });

  final int issuedFineMg;
  final int returnedFineMg;

  /// issued − returned. Negative when more came back than went out.
  final int lossMg;

  /// The loss the agreed wastage allows.
  final int allowanceMg;

  /// Loss beyond the allowance; 0 when within it (rule A).
  final int excessMg;
  final bool withinAllowance;

  /// More fine gold came back than went out: probably a typing mistake.
  final bool looksWrong;
  final int purityPpt;
  final int wastageBp;
}

/// What the jeweller types to start a job. The first issue's weight is
/// passed separately to `JobsRepository.createJobWithIssue`.
class NewJob {
  const NewJob({
    required this.relationshipId,
    required this.code,
    required this.description,
    required this.purityPpt,
    required this.wastageBp,
    this.dueDate,
    this.occasionDate,
  });

  final String relationshipId;
  final String code;
  final String description;
  final int purityPpt;
  final int wastageBp;
  final DateTime? dueDate;
  final DateTime? occasionDate;
}

/// One way to settle a dispute, and when it would be fair.
class DisputeOption {
  const DisputeOption({required this.option, required this.whenFair});

  final String option;
  final String whenFair;
}

/// The AI's summary of a dispute. It explains; it never decides, and never
/// works out a number itself.
class DisputeHelp {
  const DisputeHelp({
    required this.positions,
    required this.options,
    required this.note,
  });

  /// Each side's position, in plain words.
  final List<String> positions;
  final List<DisputeOption> options;
  final String note;
}
