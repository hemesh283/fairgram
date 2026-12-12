import 'package:fairgram/core/theme.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/l10n/app_localizations.dart';
import 'package:fairgram/widgets/status_chip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_widget.dart';

Color _background(WidgetTester tester) =>
    (tester.widget<Container>(find.byType(Container).first).decoration!
            as BoxDecoration)
        .color!;

void main() {
  for (final dark in [false, true]) {
    final status = dark ? StatusColors.dark : StatusColors.light;
    for (final (kind, expected, icon) in [
      (StatusKind.agreed, status.agreed.container, Icons.check_circle_outline),
      (StatusKind.pending, status.pending.container, Icons.hourglass_top),
      (StatusKind.flagged, status.flagged.container, Icons.flag_outlined),
    ]) {
      testWidgets('${kind.name} (${dark ? 'dark' : 'light'}): its colour, '
          'a word and an icon', (tester) async {
        await pumpInApp(
          tester,
          StatusChip(label: 'Label', kind: kind),
          dark: dark,
        );

        expect(find.text('Label'), findsOneWidget);
        expect(find.byIcon(icon), findsOneWidget);
        expect(_background(tester), expected);
      });
    }
  }

  testWidgets('a custom icon replaces the default', (tester) async {
    await pumpInApp(
      tester,
      const StatusChip(
        label: 'Verified',
        kind: StatusKind.agreed,
        icon: Icons.verified_user_outlined,
      ),
    );
    expect(find.byIcon(Icons.verified_user_outlined), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
  });

  testWidgets('a long Kannada label wraps instead of overflowing', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const StatusChip(
        label: 'ಕಾರಿಗರ್ ಅವರ ದೃಢೀಕರಣಕ್ಕಾಗಿ ಕಾಯಲಾಗುತ್ತಿದೆ ಇನ್ನೂ ಬಹಳ ಉದ್ದವಾದ ಪಠ್ಯ',
        kind: StatusKind.pending,
      ),
      width: 200,
    );
    expect(tester.takeException(), isNull);
  });

  final en = lookupAppLocalizations(const Locale('en'));
  for (final (job, label, kind) in [
    (JobStatus.open, en.jobStatusOpen, StatusKind.info),
    (JobStatus.returned, en.jobStatusReturned, StatusKind.pending),
    (JobStatus.settled, en.jobStatusSettled, StatusKind.agreed),
  ]) {
    testWidgets('JobStatusChip: ${job.name} is "$label" as ${kind.name}', (
      tester,
    ) async {
      await pumpInApp(tester, JobStatusChip(status: job));

      expect(find.text(label), findsOneWidget);
      expect(tester.widget<StatusChip>(find.byType(StatusChip)).kind, kind);
    });
  }
}
