import 'package:fairgram/core/weight_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shortcuts for building job lines in the tests.
WeightLine issue(int grossMg, {int stoneMg = 0, int purityPpt = 916}) =>
    WeightLine(
        kind: LineKind.issue,
        grossMg: grossMg,
        stoneMg: stoneMg,
        purityPpt: purityPpt);

WeightLine piece(int grossMg, {int stoneMg = 0, int purityPpt = 916}) =>
    WeightLine(
        kind: LineKind.returnPiece,
        grossMg: grossMg,
        stoneMg: stoneMg,
        purityPpt: purityPpt);

WeightLine scrap(int grossMg, {int purityPpt = 916}) => WeightLine(
    kind: LineKind.returnScrap, grossMg: grossMg, purityPpt: purityPpt);

void main() {
  group('parseGramsToMg accepts', () {
    final good = {
      '47.7': 47700,
      '47.700': 47700,
      '47,700': 47700,
      ' 47.7 g ': 47700,
      '47.7g': 47700,
      '47.7 gm': 47700,
      '47.7 G': 47700,
      '50': 50000,
      '0.550': 550,
      '0.5': 500,
      '0.05': 50,
      '0.001': 1,
      '0': 0,
      '0.000': 0,
      '007.5': 7500,
      '9999999.999': 9999999999,
    };
    good.forEach((text, mg) {
      test('"$text" -> $mg', () => expect(parseGramsToMg(text), mg));
    });
  });

  group('parseGramsToMg rejects', () {
    const bad = [
      '',
      '   ',
      'g',
      '-1',
      '-47.7',
      '+47.7',
      '47.7001',
      '47.1234',
      'abc',
      '47a',
      '4 7.7',
      '47.7 kg',
      '47.7 mg',
      '47.',
      '.5',
      '47.7.1',
      '1,234.5',
      '10000000',
      '1e3',
      '٤٧', // Arabic-Indic digits
    ];
    for (final text in bad) {
      test('"$text"', () => expect(parseGramsToMg(text), isNull));
    }
  });

  group('formatMg', () {
    test('always 3 decimals', () {
      expect(formatMg(47700), '47.700 g');
      expect(formatMg(550), '0.550 g');
      expect(formatMg(1), '0.001 g');
      expect(formatMg(0), '0.000 g');
      expect(formatMg(50000), '50.000 g');
    });

    test('keeps a minus sign', () {
      expect(formatMg(-229), '-0.229 g');
      expect(formatMg(-1603), '-1.603 g');
    });

    test('round-trips with parseGramsToMg', () {
      for (final mg in [0, 1, 550, 47700, 1234567]) {
        expect(parseGramsToMg(formatMg(mg)), mg);
      }
    });
  });

  group('fineMg rounding (half up)', () {
    test('43693.2 -> 43693 (47.700 g of 22K)', () {
      expect(fineMg(47700, 0, 916), 43693);
    });

    test('503.8 -> 504 (0.550 g of 22K)', () {
      expect(fineMg(550, 0, 916), 504);
    });

    test('0.5 -> 1 (exactly half rounds up)', () {
      expect(fineMg(1, 0, 500), 1);
    });

    test('0.499 -> 0', () {
      expect(fineMg(1, 0, 499), 0);
    });

    test('whole results stay whole', () {
      expect(fineMg(50000, 0, 916), 45800);
      expect(fineMg(10000, 0, 1000), 10000);
      expect(fineMg(0, 0, 916), 0);
    });
  });

  group('fineMg with stone weight', () {
    test('stone weight is taken off before purity', () {
      // (10.000 - 1.250) g = 8750 mg of 18K -> 6562.5 -> 6563
      expect(fineMg(10000, 1250, 750), 6563);
    });

    test('all stone gives 0 fine gold', () {
      expect(fineMg(1000, 1000, 916), 0);
    });
  });

  group('fineMg argument checks', () {
    test('negative gross', () {
      expect(() => fineMg(-1, 0, 916), throwsArgumentError);
    });
    test('negative stone', () {
      expect(() => fineMg(1000, -1, 916), throwsArgumentError);
    });
    test('stone heavier than gross', () {
      expect(() => fineMg(1000, 1001, 916), throwsArgumentError);
    });
    test('purity 0', () {
      expect(() => fineMg(1000, 0, 0), throwsArgumentError);
    });
    test('purity above 1000', () {
      expect(() => fineMg(1000, 0, 1001), throwsArgumentError);
    });
  });

  group('fineToGrossMg', () {
    test('229 mg fine = 250 mg of 22K', () {
      expect(fineToGrossMg(229, 916), 250);
    });

    test('rounds half up', () {
      // 1 * 1000 / 400 = 2.5 -> 3
      expect(fineToGrossMg(1, 400), 3);
      // 1 * 1000 / 916 = 1.09 -> 1
      expect(fineToGrossMg(1, 916), 1);
    });

    test('24K is unchanged', () {
      expect(fineToGrossMg(1603, 1000), 1603);
    });

    test('argument checks', () {
      expect(() => fineToGrossMg(-1, 916), throwsArgumentError);
      expect(() => fineToGrossMg(229, 0), throwsArgumentError);
    });
  });

  group('valuePaise', () {
    test('1 g of fine gold at Rs 7,500.00 per g', () {
      expect(valuePaise(1000, 750000), 750000);
    });

    test('rounds half up to the nearest paisa', () {
      // 229 mg at 750000 paise/g = 171750 paise exactly
      expect(valuePaise(229, 750000), 171750);
      // 1 mg at 500 paise/g = 0.5 paise -> 1
      expect(valuePaise(1, 500), 1);
      // 1 mg at 499 paise/g = 0.499 paise -> 0
      expect(valuePaise(1, 499), 0);
    });

    test('argument checks', () {
      expect(() => valuePaise(-1, 750000), throwsArgumentError);
      expect(() => valuePaise(1000, -1), throwsArgumentError);
    });
  });

  group('allowanceMg', () {
    test('3% of 45800 = 1374', () {
      expect(allowanceMg(45800, 300), 1374);
    });

    test('rounds half up', () {
      // 50 * 100 / 10000 = 0.5 -> 1
      expect(allowanceMg(50, 100), 1);
      // 49 * 100 / 10000 = 0.49 -> 0
      expect(allowanceMg(49, 100), 0);
    });

    test('argument checks', () {
      expect(() => allowanceMg(-1, 300), throwsArgumentError);
      expect(() => allowanceMg(45800, -1), throwsArgumentError);
      expect(() => allowanceMg(45800, 10001), throwsArgumentError);
    });
  });

  group('reconcile: the demo job from CLAUDE.md', () {
    // 50.000 g of 22K issued; 47.700 g of pieces and 0.550 g of scrap
    // returned; 3% wastage.
    final result = reconcile([issue(50000), piece(47700), scrap(550)], 300);

    test('issued 45800', () => expect(result.issuedMg, 45800));
    test('returned 44197', () => expect(result.returnedMg, 44197));
    test('loss 1603', () => expect(result.lossMg, 1603));
    test('allowance 1374', () => expect(result.allowanceMg, 1374));
    test('excess 229', () => expect(result.excessMg, 229));
    test('not within allowance', () => expect(result.withinAllowance, isFalse));
    test('does not look wrong', () => expect(result.looksWrong, isFalse));
    test('excess is 0.250 g of 22K', () {
      expect(formatMg(fineToGrossMg(result.excessMg, 916)), '0.250 g');
    });
  });

  group('reconcile: other jobs', () {
    test('several issues and returns, rounded per line then summed', () {
      final result = reconcile([
        issue(30000), // 27480
        issue(20000), // 18320
        piece(20000), // 18320
        piece(27700), // 25373.2 -> 25373
        scrap(550), // 503.8 -> 504
      ], 300);
      expect(result.issuedMg, 45800);
      expect(result.returnedMg, 44197);
      expect(result.lossMg, 1603);
      expect(result.excessMg, 229);
    });

    test('mixed purities and stones', () {
      final result = reconcile([
        issue(10000, purityPpt: 1000), // 10000
        issue(10000, purityPpt: 750), // 7500
        piece(19000, stoneMg: 2000, purityPpt: 916), // 15572
      ], 1000);
      expect(result.issuedMg, 17500);
      expect(result.returnedMg, 15572);
      expect(result.lossMg, 1928);
      expect(result.allowanceMg, 1750);
      expect(result.excessMg, 178);
    });

    test('loss within allowance', () {
      final result = reconcile([issue(50000), piece(49000)], 300);
      expect(result.lossMg, 916);
      expect(result.allowanceMg, 1374);
      expect(result.excessMg, 0);
      expect(result.withinAllowance, isTrue);
      expect(result.looksWrong, isFalse);
    });

    test('loss exactly equal to allowance is within it', () {
      // 1000 mg fine issued, 10% allowance = 100; 900 back -> loss 100
      final result = reconcile(
          [issue(1000, purityPpt: 1000), piece(900, purityPpt: 1000)], 1000);
      expect(result.lossMg, 100);
      expect(result.allowanceMg, 100);
      expect(result.excessMg, 0);
      expect(result.withinAllowance, isTrue);
    });

    test('more back than issued looks wrong', () {
      final result = reconcile([issue(10000), piece(10500)], 300);
      expect(result.issuedMg, 9160);
      expect(result.returnedMg, 9618);
      expect(result.lossMg, -458);
      expect(result.excessMg, 0);
      expect(result.withinAllowance, isTrue);
      expect(result.looksWrong, isTrue);
    });

    test('returns with no issue look wrong', () {
      final result = reconcile([piece(1000)], 300);
      expect(result.issuedMg, 0);
      expect(result.looksWrong, isTrue);
    });

    test('nothing returned yet: whole issue is loss', () {
      final result = reconcile([issue(50000)], 300);
      expect(result.returnedMg, 0);
      expect(result.lossMg, 45800);
      expect(result.excessMg, 45800 - 1374);
    });

    test('empty job is all zeros', () {
      final result = reconcile([], 300);
      expect(result.issuedMg, 0);
      expect(result.returnedMg, 0);
      expect(result.lossMg, 0);
      expect(result.allowanceMg, 0);
      expect(result.excessMg, 0);
      expect(result.withinAllowance, isTrue);
      expect(result.looksWrong, isFalse);
    });

    test('0% wastage: any loss is excess', () {
      final result = reconcile([issue(50000), piece(49999)], 0);
      expect(result.allowanceMg, 0);
      expect(result.excessMg, result.lossMg);
      expect(result.withinAllowance, isFalse);
    });

    test('bad wastage is rejected', () {
      expect(() => reconcile([issue(1000)], -1), throwsArgumentError);
      expect(() => reconcile([issue(1000)], 10001), throwsArgumentError);
    });

    test('bad line is rejected', () {
      expect(() => reconcile([issue(1000, stoneMg: 2000)], 300),
          throwsArgumentError);
    });
  });

  group('goldOutMg (jeweller dashboard)', () {
    test('A-214 with only the issue agreed: all 45.800 g fine is out', () {
      expect(goldOutMg([(issuedFineMg: 45800, returnedFineMg: 0)]), 45800);
    });

    test('A-214 after both returns: 1.603 g fine still out', () {
      expect(goldOutMg([(issuedFineMg: 45800, returnedFineMg: 44197)]), 1603);
    });

    test('jobs are added up', () {
      expect(
        goldOutMg([
          (issuedFineMg: 45800, returnedFineMg: 44197),
          (issuedFineMg: 18320, returnedFineMg: 0),
        ]),
        1603 + 18320,
      );
    });

    test('more back than out counts as 0, not minus', () {
      expect(
        goldOutMg([
          (issuedFineMg: 1000, returnedFineMg: 1500),
          (issuedFineMg: 45800, returnedFineMg: 0),
        ]),
        45800,
      );
    });

    test('no jobs: 0', () {
      expect(goldOutMg(const []), 0);
    });

    test('negative weights are refused', () {
      expect(
        () => goldOutMg([(issuedFineMg: -1, returnedFineMg: 0)]),
        throwsArgumentError,
      );
    });
  });

  group('wastageGaugePermille (Reconcile gauge)', () {
    test('A-214: loss 1.603 g against allowance 1.374 g -> 583', () {
      expect(wastageGaugePermille(1603, 1374), 583);
    });

    test('loss equal to the allowance sits in the middle', () {
      expect(wastageGaugePermille(1374, 1374), 500);
    });

    test('within the allowance stays below the middle', () {
      // A-214 with 48.500 g + 0.500 g returned: loss 45800 - 44884 = 916.
      expect(wastageGaugePermille(916, 1374), 333);
    });

    test('twice the allowance or more is full', () {
      expect(wastageGaugePermille(2748, 1374), 1000);
      expect(wastageGaugePermille(45800, 1374), 1000);
    });

    test('no loss, or more back than out, is empty', () {
      expect(wastageGaugePermille(0, 1374), 0);
      expect(wastageGaugePermille(-916, 1374), 0);
    });

    test('a loss with no allowance is full; nothing at all is empty', () {
      expect(wastageGaugePermille(10, 0), 1000);
      expect(wastageGaugePermille(0, 0), 0);
    });

    test('rounds half up', () {
      // 1 * 500 / 3 = 166.67 -> 167; 1 * 500 / 1000 = 0.5 -> 1.
      expect(wastageGaugePermille(1, 3), 167);
      expect(wastageGaugePermille(1, 1000), 1);
    });

    test('a negative allowance is refused', () {
      expect(() => wastageGaugePermille(10, -1), throwsArgumentError);
    });
  });
}
