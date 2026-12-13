// P2.3(d): Reconcile's new look. A hero card with the excess as the big
// number, an animated gauge of loss against the allowance (from
// engine.wastageGaugePermille), and a calm "Nothing returned yet" state
// with no verdict, gauge, AI text, dispute help or settle options.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fairgram/core/router.dart';
import 'package:fairgram/data/fake_repositories.dart';
import 'package:fairgram/data/models.dart';
import 'package:fairgram/data/providers.dart';
import 'package:fairgram/main.dart';
import 'package:fairgram/widgets/app_buttons.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/profile_language.dart';

const _gaugeKey = ValueKey('wastage-gauge');

/// A-214 with the issue agreed and, optionally, returns added (and agreed).
Future<FakeStore> _demo({
  bool addReturns = true,
  bool agreeReturns = true,
  int pieceGrossMg = 47700,
  int scrapGrossMg = 550,
}) async {
  final store = FakeStore(clock: () => DateTime(2026, 12, 9));
  final auth = FakeAuthRepository(store);
  final ledger = FakeLedgerRepository(store);
  final jobId = store.jobs.single.id;

  await auth.signInAsDemo(Role.karigar);
  await ledger.confirm((await ledger.waitingForMe()).single.id);
  if (addReturns) {
    await ledger.addReturn(
      jobId,
      EntryKind.returnPiece,
      grossMg: pieceGrossMg,
      purityPpt: 916,
    );
    if (scrapGrossMg > 0) {
      await ledger.addReturn(
        jobId,
        EntryKind.returnScrap,
        grossMg: scrapGrossMg,
        purityPpt: 916,
      );
    }
  }
  if (agreeReturns) {
    await auth.signInAsDemo(Role.jeweller);
    for (final e in await ledger.waitingForMe()) {
      await ledger.confirm(e.id);
    }
  }
  return store;
}

Future<void> _openReconcile(
  WidgetTester tester,
  FakeStore store, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fakeStoreProvider.overrideWithValue(speakDeviceLanguage(store)),
      ],
      child: const FairGramApp(),
    ),
  );
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(FairGramApp)),
  );
  await container.read(authRepositoryProvider).signInAsDemo(Role.jeweller);
  container
      .read(routerProvider)
      .go(AppRoutes.jobReconcilePath(store.jobs.single.id));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    // Let the route and the fake data load, without finishing animations.
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }
}

/// How far the gauge is drawn right now, 0 to 1.
double _gaugeValue(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byKey(_gaugeKey),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter as dynamic).value as double;
}

void _expectNoResult() {
  expect(find.text('Over the agreed wastage'), findsNothing);
  expect(find.text('Within agreed wastage'), findsNothing);
  expect(find.byKey(_gaugeKey), findsNothing);
  expect(find.text('Explanation'), findsNothing);
  expect(find.text('Help us settle'), findsNothing);
  expect(find.text('Propose settlement'), findsNothing);
  expect(find.text('Agreed balance'), findsNothing);
}

void main() {
  group('Nothing returned yet', () {
    testWidgets('issue agreed, no return: calm card, gold out, no verdict', (
      tester,
    ) async {
      await _openReconcile(tester, await _demo(addReturns: false));

      expect(find.text('Nothing returned yet'), findsOneWidget);
      expect(
        find.text(
          'The result appears once a return is confirmed by both of you.',
        ),
        findsOneWidget,
      );
      expect(find.text('Gold out: 50.000 g of 22K'), findsOneWidget);
      _expectNoResult();
    });

    testWidgets('return added but not yet agreed: still nothing returned, '
        'with the pending notice', (tester) async {
      await _openReconcile(tester, await _demo(agreeReturns: false));

      expect(find.text('Nothing returned yet'), findsOneWidget);
      expect(
        find.text(
          '2 pending entries are not counted until both sides confirm.',
        ),
        findsOneWidget,
      );
      _expectNoResult();
    });

    testWidgets('Kannada', (tester) async {
      tester.platformDispatcher.localesTestValue = [const Locale('kn')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await _openReconcile(tester, await _demo(addReturns: false));

      expect(find.text('ಇನ್ನೂ ಏನೂ ಹಿಂತಿರುಗಿಲ್ಲ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Result hero', () {
    testWidgets('A-214: the excess 0.250 is the big number, in 22K', (
      tester,
    ) async {
      await _openReconcile(tester, await _demo());

      expect(find.text('Over the agreed wastage'), findsOneWidget);
      expect(find.text('0.250'), findsOneWidget);
      expect(find.text(' g'), findsOneWidget);
      expect(find.text('Excess loss in 22K'), findsOneWidget);
      final big = tester.widget<Text>(find.text('0.250'));
      expect(big.style?.fontSize, greaterThanOrEqualTo(40));
    });

    // Found on the phone (H7.3): the coloured band covered the gold border
    // at the rounded top corners. Looks at the painted pixels.
    testWidgets('the border is drawn all the way round the corners', (
      tester,
    ) async {
      await _openReconcile(tester, await _demo());

      final card = find
          .ancestor(
            of: find.text('Over the agreed wastage'),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.clipBehavior != Clip.none,
            ),
          )
          .first;
      RenderObject boundary = tester.renderObject(card);
      while (boundary is! RenderRepaintBoundary) {
        boundary = boundary.parent!;
      }
      final layer = boundary;
      final rect = MatrixUtils.transformRect(
        tester.renderObject(card).getTransformTo(layer),
        Offset.zero & tester.getSize(card),
      );
      const scale = 4.0;
      late ui.Image image;
      late ByteData pixels;
      await tester.runAsync(() async {
        image = await layer.toImage(pixelRatio: scale);
        pixels = (await image.toByteData())!;
      });
      int colourAt(Offset p) => pixels.getUint32(
        ((p.dy * scale).round() * image.width + (p.dx * scale).round()) * 4,
      );

      // The middle of the 1.5 px border: on the straight top edge, and
      // halfway round each corner (radius 20).
      final border = colourAt(rect.topCenter + const Offset(0, 0.75));
      const d = 20 - (20 - 0.75) * 0.70711;
      for (final (name, corner) in [
        ('top left', rect.topLeft + const Offset(d, d)),
        ('top right', rect.topRight + const Offset(-d, d)),
        ('bottom left', rect.bottomLeft + const Offset(d, -d)),
        ('bottom right', rect.bottomRight + const Offset(-d, -d)),
      ]) {
        expect(colourAt(corner), border, reason: name);
      }
    });

    testWidgets('A-214 gauge: loss 1.603 g, allowance 1.374 g, 58.3% full', (
      tester,
    ) async {
      await _openReconcile(tester, await _demo());

      expect(find.text('Loss against allowance'), findsOneWidget);
      expect(find.text('Loss 1.603 g'), findsOneWidget);
      expect(find.text('Allowance 1.374 g'), findsOneWidget);
      // engine.wastageGaugePermille(1603, 1374) == 583
      expect(_gaugeValue(tester), closeTo(0.583, 1e-9));
    });

    testWidgets('the gauge grows in and finishes within 400 ms', (
      tester,
    ) async {
      await _openReconcile(tester, await _demo(), settle: false);
      expect(find.byKey(_gaugeKey), findsOneWidget);
      final start = _gaugeValue(tester);
      expect(start, lessThan(0.583));

      await tester.pump(const Duration(milliseconds: 400));
      expect(_gaugeValue(tester), closeTo(0.583, 1e-9));
    });

    testWidgets('reduced motion: the gauge is full size at once', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _openReconcile(tester, await _demo(), settle: false);
      await tester.pump();

      expect(_gaugeValue(tester), closeTo(0.583, 1e-9));
    });

    testWidgets('within the allowance: green verdict, 0.000, gauge below the '
        'middle', (tester) async {
      await _openReconcile(
        tester,
        await _demo(pieceGrossMg: 48500, scrapGrossMg: 500),
      );

      expect(find.text('Within agreed wastage'), findsOneWidget);
      expect(find.text('0.000'), findsOneWidget);
      // engine.wastageGaugePermille(916, 1374) == 333
      expect(_gaugeValue(tester), closeTo(0.333, 1e-9));
    });

    testWidgets('more returned than issued: red verdict, no big number, no '
        'gauge', (tester) async {
      await _openReconcile(
        tester,
        await _demo(pieceGrossMg: 51000, scrapGrossMg: 0),
      );

      expect(
        find.text('Check entries — more returned than issued'),
        findsOneWidget,
      );
      expect(find.text('Excess loss in 22K'), findsNothing);
      expect(find.byKey(_gaugeKey), findsNothing);
    });
  });

  testWidgets('settle area: Help us settle is calm, Propose is gold', (
    tester,
  ) async {
    await _openReconcile(tester, await _demo());

    expect(
      find.widgetWithText(SecondaryButton, 'Help us settle'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(GoldButton, 'Propose settlement'),
      findsOneWidget,
    );
  });
}
