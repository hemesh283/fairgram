// Settlement choices are always shown as translated labels, never as raw
// enum names such as `karigarReturnsGold`.

import 'package:fairgram/data/models.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/widgets/settlement_labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

LedgerEntryView _entry(EntryKind kind, String? note) => LedgerEntryView(
  id: 'e1',
  jobId: 'j1',
  jobCode: 'A-214',
  entryNo: 4,
  kind: kind,
  createdByName: 'Suresh',
  createdAt: DateTime(2026, 12, 11),
  note: note,
  status: EntryStatus.agreed,
  jewellerConfirmed: true,
  karigarConfirmed: true,
  waitingForMe: false,
);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final kn = lookupAppLocalizations(const Locale('kn'));

  test('every choice has its own translated label', () {
    final labels = {
      for (final c in SettlementChoice.values) settlementChoiceLabel(en, c),
    };
    expect(labels, hasLength(SettlementChoice.values.length));
    for (final c in SettlementChoice.values) {
      expect(settlementChoiceLabel(en, c), isNot(c.name));
      expect(settlementChoiceLabel(kn, c), isNot(c.name));
    }
    expect(
      settlementChoiceLabel(en, SettlementChoice.karigarReturnsGold),
      'Karigar returns extra gold',
    );
  });

  test('a note that is only the choice name becomes its label', () {
    expect(
      settlementNoteText(en, 'karigarReturnsGold'),
      'Karigar returns extra gold',
    );
    expect(
      settlementNoteText(kn, 'noExcess'),
      kn.settlementChoiceNoExcess,
    );
  });

  test('a note with detail keeps the detail after the label', () {
    expect(
      settlementNoteText(en, 'acceptWithReason: old customer'),
      'Accept excess with reason: old customer',
    );
    expect(
      settlementNoteText(en, 'deductFromLabour: '),
      'Deduct value from labour',
    );
  });

  test('other notes are left as written', () {
    expect(settlementNoteText(en, 'Bridal necklace'), 'Bridal necklace');
  });

  test('only settlement entries have their note translated', () {
    expect(
      entryNoteText(en, _entry(EntryKind.settlement, 'karigarReturnsGold')),
      'Karigar returns extra gold',
    );
    expect(
      entryNoteText(en, _entry(EntryKind.issue, 'noExcess')),
      'noExcess',
    );
    expect(entryNoteText(en, _entry(EntryKind.issue, null)), '');
  });

  test("the dispute agent's fixed options are translated", () {
    expect(
      disputeOptionLabel(kn, 'karigar returns the gold'),
      kn.settlementChoiceReturnGold,
    );
    expect(
      disputeOptionLabel(en, 'Deduct from labour'),
      en.settlementChoiceDeductLabour,
    );
    expect(
      disputeOptionLabel(en, 'accept with a reason'),
      en.settlementChoiceAcceptReason,
    );
    expect(disputeOptionLabel(en, 'Something else'), 'Something else');
  });
}
