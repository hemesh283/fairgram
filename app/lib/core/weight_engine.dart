/// FairGram weight engine: the only place in the app that does gold arithmetic.
///
/// Units (see CLAUDE.md), all whole numbers, never `double`:
/// - weight: milligrams (47.700 g -> 47700)
/// - purity: parts per thousand (22K -> 916)
/// - wastage: basis points (3% -> 300)
/// - money: paise (Rs 12.50 -> 1250)
///
/// The same formulas live in the database's `job_balances` view. Both must
/// give identical results, so change them together or not at all.
library;

/// 1 to 7 digits of grams, then optionally a `.` or `,` and 1 to 3 more
/// digits. Seven digits (up to 9999999 g) keeps every number far below the
/// largest whole number that web browsers can hold exactly.
final RegExp _weightPattern = RegExp(r'^(\d{1,7})(?:[.,](\d{1,3}))?$');

/// Turns typed or scanned text like `"47.7"`, `"47,700"` or `" 47.7 g "`
/// into milligrams (`47700`).
///
/// A comma is read as the decimal point, as some scales and keyboards show it.
/// An optional `g` or `gm` at the end is ignored.
///
/// Returns `null` when the text is not a valid weight: empty, negative,
/// letters, more than 3 decimals, or more than one separator.
int? parseGramsToMg(String input) {
  var text = input.trim().toLowerCase();
  if (text.endsWith('gm')) {
    text = text.substring(0, text.length - 2).trimRight();
  } else if (text.endsWith('g')) {
    text = text.substring(0, text.length - 1).trimRight();
  }

  final match = _weightPattern.firstMatch(text);
  if (match == null) return null;

  final grams = int.parse(match.group(1)!);
  // "7" means 700 mg, "75" means 750 mg, "755" means 755 mg.
  final milligrams = int.parse((match.group(2) ?? '').padRight(3, '0'));
  return grams * 1000 + milligrams;
}

/// Shows milligrams as grams with exactly 3 decimals: `47700` -> `"47.700 g"`,
/// `-229` -> `"-0.229 g"`.
String formatMg(int mg) {
  final sign = mg < 0 ? '-' : '';
  final abs = mg.abs();
  final grams = abs ~/ 1000;
  final rest = (abs % 1000).toString().padLeft(3, '0');
  return '$sign$grams.$rest g';
}

/// Fine (pure) gold in a weighed item, in milligrams, rounded half up.
///
/// `((grossMg - stoneMg) * purityPpt + 500) ~/ 1000`
int fineMg(int grossMg, int stoneMg, int purityPpt) {
  _checkNotNegative(grossMg, 'grossMg');
  _checkNotNegative(stoneMg, 'stoneMg');
  if (stoneMg > grossMg) {
    throw ArgumentError.value(
        stoneMg, 'stoneMg', 'must not be more than grossMg ($grossMg)');
  }
  _checkPurity(purityPpt);
  return ((grossMg - stoneMg) * purityPpt + 500) ~/ 1000;
}

/// How much gold of [purityPpt] contains [fineMg] of fine gold, rounded
/// half up. 229 mg fine at 916 -> 250 mg of 22K.
int fineToGrossMg(int fineMg, int purityPpt) {
  _checkNotNegative(fineMg, 'fineMg');
  _checkPurity(purityPpt);
  // fineMg * 1000 / purityPpt, rounded half up, in whole numbers only.
  return (2 * fineMg * 1000 + purityPpt) ~/ (2 * purityPpt);
}

/// Value of [fineMg] of fine gold at [ratePaisePerGram] (the price of one
/// gram of fine gold, in paise), rounded half up to the nearest paisa.
int valuePaise(int fineMg, int ratePaisePerGram) {
  _checkNotNegative(fineMg, 'fineMg');
  _checkNotNegative(ratePaisePerGram, 'ratePaisePerGram');
  return (fineMg * ratePaisePerGram + 500) ~/ 1000;
}

/// The loss the karigar is allowed, in fine milligrams.
///
/// `(issuedFineMg * wastageBp + 5000) ~/ 10000`
int allowanceMg(int issuedFineMg, int wastageBp) {
  _checkNotNegative(issuedFineMg, 'issuedFineMg');
  _checkWastage(wastageBp);
  return (issuedFineMg * wastageBp + 5000) ~/ 10000;
}

/// What a weighed line in a job is.
enum LineKind { issue, returnPiece, returnScrap }

/// One weighing in a job: gold going out (issue) or coming back.
class WeightLine {
  const WeightLine({
    required this.kind,
    required this.grossMg,
    this.stoneMg = 0,
    required this.purityPpt,
  });

  final LineKind kind;
  final int grossMg;
  final int stoneMg;
  final int purityPpt;

  /// Fine gold in this line, rounded on its own (as the database does per
  /// entry) before any adding up.
  int get fine => fineMg(grossMg, stoneMg, purityPpt);

  bool get isIssue => kind == LineKind.issue;
}

/// The result of checking a job's returns against what was issued.
/// All weights are fine gold in milligrams.
class Reconciliation {
  const Reconciliation({
    required this.issuedMg,
    required this.returnedMg,
    required this.lossMg,
    required this.allowanceMg,
    required this.excessMg,
    required this.withinAllowance,
    required this.looksWrong,
  });

  /// Fine gold given to the karigar.
  final int issuedMg;

  /// Fine gold that came back (pieces and scrap).
  final int returnedMg;

  /// issued - returned. Negative when more came back than went out.
  final int lossMg;

  /// The loss allowed by the agreed wastage.
  final int allowanceMg;

  /// Loss beyond the allowance; 0 when the loss is within it.
  final int excessMg;

  /// True when the loss is no more than the allowance.
  final bool withinAllowance;

  /// True when more fine gold came back than was issued, which usually
  /// means a typing mistake or a missing issue entry.
  final bool looksWrong;

  @override
  String toString() => 'Reconciliation(issued: $issuedMg, returned: '
      '$returnedMg, loss: $lossMg, allowance: $allowanceMg, excess: '
      '$excessMg, withinAllowance: $withinAllowance, looksWrong: $looksWrong)';
}

/// Adds up a job's [lines] and compares the loss with the [wastageBp]
/// allowance.
Reconciliation reconcile(List<WeightLine> lines, int wastageBp) {
  _checkWastage(wastageBp);

  var issued = 0;
  var returned = 0;
  for (final line in lines) {
    if (line.isIssue) {
      issued += line.fine;
    } else {
      returned += line.fine;
    }
  }

  final loss = issued - returned;
  final allowance = allowanceMg(issued, wastageBp);
  final excess = loss > allowance ? loss - allowance : 0;

  return Reconciliation(
    issuedMg: issued,
    returnedMg: returned,
    lossMg: loss,
    allowanceMg: allowance,
    excessMg: excess,
    withinAllowance: loss <= allowance,
    looksWrong: returned > issued,
  );
}

/// Fine gold still out with karigars, in milligrams, for the jeweller's
/// dashboard: for each job, agreed fine gold issued minus agreed fine gold
/// returned, never below 0, added up.
///
/// Pass only jobs that are not settled yet (a settled job's gold is
/// accounted for). A job where more came back than went out (a typing
/// mistake, `looksWrong`) counts as 0, so it can't hide gold out on
/// another job. Display only: the database has no total like this.
///
/// A-214 with only the issue agreed: 45800. After both returns: 1603.
int goldOutMg(Iterable<({int issuedFineMg, int returnedFineMg})> jobs) {
  var total = 0;
  for (final job in jobs) {
    _checkNotNegative(job.issuedFineMg, 'issuedFineMg');
    _checkNotNegative(job.returnedFineMg, 'returnedFineMg');
    final out = job.issuedFineMg - job.returnedFineMg;
    if (out > 0) total += out;
  }
  return total;
}

/// How full the Reconcile screen's wastage gauge is, in thousandths
/// (0 to 1000). The gauge runs from no loss to twice the allowance, so the
/// allowance mark sits exactly in the middle (500):
/// - 0 when nothing was lost (or more came back than went out);
/// - 500 when the loss equals the allowance;
/// - 1000 (full) when the loss is twice the allowance or more, or when
///   there is a loss and no allowance at all.
///
/// `(lossMg * 500 + allowanceMg ~/ 2) ~/ allowanceMg`, rounded half up.
/// A-214: loss 1603, allowance 1374 -> 583 (just past the middle).
int wastageGaugePermille(int lossMg, int allowanceMg) {
  _checkNotNegative(allowanceMg, 'allowanceMg');
  if (lossMg <= 0) return 0;
  if (allowanceMg == 0) return 1000;
  final permille = (lossMg * 500 + allowanceMg ~/ 2) ~/ allowanceMg;
  return permille > 1000 ? 1000 : permille;
}

void _checkNotNegative(int value, String name) {
  if (value < 0) throw ArgumentError.value(value, name, 'must not be negative');
}

void _checkPurity(int purityPpt) {
  if (purityPpt < 1 || purityPpt > 1000) {
    throw ArgumentError.value(
        purityPpt, 'purityPpt', 'must be between 1 and 1000');
  }
}

void _checkWastage(int wastageBp) {
  if (wastageBp < 0 || wastageBp > 10000) {
    throw ArgumentError.value(
        wastageBp, 'wastageBp', 'must be between 0 and 10000');
  }
}
