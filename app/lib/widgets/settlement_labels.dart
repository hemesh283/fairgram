/// Words for settlement choices, so no screen ever shows a raw enum name
/// such as `karigarReturnsGold`.
///
/// A settlement's choice is saved at the start of its ledger note
/// (`deductFromLabour: reason`), because a ledger entry has no column for it.
/// [entryNoteText] turns that back into the translated label.
library;

import '../data/models.dart';
import '../l10n/app_localizations.dart';

/// The translated label of [choice].
String settlementChoiceLabel(
  AppLocalizations strings,
  SettlementChoice choice,
) {
  return switch (choice) {
    SettlementChoice.karigarReturnsGold => strings.settlementChoiceReturnGold,
    SettlementChoice.deductFromLabour => strings.settlementChoiceDeductLabour,
    SettlementChoice.acceptWithReason => strings.settlementChoiceAcceptReason,
    SettlementChoice.noExcess => strings.settlementChoiceNoExcess,
  };
}

/// A settlement note with its leading choice name replaced by the label:
/// `deductFromLabour: rate ₹6000/g` → `Deduct value from labour: rate ₹6000/g`.
/// A note that doesn't start with a choice name comes back unchanged.
String settlementNoteText(AppLocalizations strings, String rawNote) {
  for (final choice in SettlementChoice.values) {
    if (rawNote == choice.name) {
      return settlementChoiceLabel(strings, choice);
    }
    final prefix = '${choice.name}: ';
    if (rawNote.startsWith(prefix)) {
      final detail = rawNote.substring(prefix.length).trim();
      final label = settlementChoiceLabel(strings, choice);
      return detail.isEmpty ? label : '$label: $detail';
    }
  }
  return rawNote;
}

/// The note to show for any entry: settlement notes get their choice
/// translated; every other note is shown as written.
String entryNoteText(AppLocalizations strings, LedgerEntryView entry) {
  final note = entry.note ?? '';
  return entry.kind == EntryKind.settlement
      ? settlementNoteText(strings, note)
      : note;
}

/// The dispute agent names its options with three fixed English phrases
/// (`SETTLE_OPTIONS` in `supabase/functions/agent-dispute/dispute.ts`).
/// Those are shown as the matching translated label; any other text is
/// shown as the agent wrote it.
String disputeOptionLabel(AppLocalizations strings, String option) {
  return switch (option.trim().toLowerCase()) {
    'karigar returns the gold' => strings.settlementChoiceReturnGold,
    'deduct from labour' => strings.settlementChoiceDeductLabour,
    'accept with a reason' => strings.settlementChoiceAcceptReason,
    _ => option,
  };
}
