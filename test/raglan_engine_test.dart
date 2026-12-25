import 'package:flutter_test/flutter_test.dart';
import 'package:pracownia_raglanu/engine/raglan_engine.dart';
import 'package:pracownia_raglanu/engine/raglan_models.dart';
import 'package:pracownia_raglanu/engine/stitch_catalog.dart';

void main() {
  test('all built-in presets pass all 7 invariants', () {
    for (final entry in builtInPresets.entries) {
      final pattern = RaglanEngine.calculatePattern(entry.value);
      expect(
        pattern.invariants.allPassed,
        isTrue,
        reason:
            'Preset ${entry.key} failed invariants: ${pattern.invariants.checks.where((c) => !c.passed).map((c) => '${c.id}: ${c.detailPl}').join('; ')}',
      );
      expect(pattern.invariants.checks.length, equals(7));
    }
  });

  test('wife_turquoise_cardigan exact milestones match Python/JS engine', () {
    final p = RaglanEngine.calculatePattern(
      builtInPresets['wife_turquoise_cardigan']!,
    );
    expect(p.summary.castOnTotal, equals(97));
    expect(p.summary.effectiveNeckCircCm, closeTo(50.0, 0.2));
    expect(p.rows[0].totalStitches, equals(101));
    expect(p.rows[5].totalStitches, equals(113));
    expect(p.rows[7].totalStitches, equals(121));
    expect(p.rows[8].totalStitches, equals(129));
    expect(p.rows[10].alerts.any((a) => a.type == 'buttonhole'), isTrue);
    expect(p.rows[11].alerts.any((a) => a.type == 'buttonhole_close'), isTrue);
    expect(p.summary.sleeveRestRows, equals([15, 23, 31, 39, 47]));
    expect(p.summary.backDropRows, equals(4));
    expect(p.summary.buttonedChestCircCm, closeTo(93.3, 1.0));
    expect(p.summary.bicepCircCm, closeTo(35.0, 1.0));
    expect(p.summary.yarnEstimate.primaryOk, isTrue);
    expect(p.summary.yarnEstimate.secondaryOk, isTrue);
  });

  test('straightCyclic vs curvedCompound keep final counts with different schedules', () {
    final straight = RaglanEngine.calculatePattern(
      builtInPresets['wife_turquoise_cardigan']!.copyWith(
        raglanLineStyle: RaglanLineStyle.straightCyclic,
      ),
    );
    final curved = RaglanEngine.calculatePattern(
      builtInPresets['wife_turquoise_cardigan']!.copyWith(
        raglanLineStyle: RaglanLineStyle.curvedCompound,
      ),
    );
    expect(straight.summary.sleeveRestRows.length, equals(curved.summary.sleeveRestRows.length));
    expect(straight.summary.sleeveRestRows, isNot(equals(curved.summary.sleeveRestRows)));
    expect(straight.summary.bicepCircCm, equals(curved.summary.bicepCircCm));
    expect(curved.invariants.allPassed, isTrue);
    // Curved compound groups sleeve rests toward the lower yoke
    expect(curved.summary.sleeveRestRows.first, greaterThan(straight.summary.sleeveRestRows.first));
  });

  test('cable_pullover applies horizontal draw-in compensation (α_w = 0.78)', () {
    final cable = RaglanEngine.calculatePattern(builtInPresets['cable_pullover']!);
    final stock = RaglanEngine.calculatePattern(
      builtInPresets['cable_pullover']!.copyWith(mainStitch: 'stockinette'),
    );
    expect(cable.summary.castOnTotal, greaterThan(stock.summary.castOnTotal));
    expect(cable.summary.drawInAdjustments.any((a) => a.cableFlareSts > 0), isTrue);
    expect(cable.invariants.allPassed, isTrue);
  });

  test('raglan_hat uses negative ease and converges to 8-12 stitches', () {
    final hat = RaglanEngine.calculatePattern(builtInPresets['raglan_hat']!);
    expect(hat.summary.hatNegativeEasePct, inInclusiveRange(5.0, 10.0));
    expect(hat.summary.hatFinalStitches, inInclusiveRange(8, 12));
    expect(hat.rows.last.totalStitches, inInclusiveRange(8, 12));
    expect(hat.invariants.allPassed, isTrue);
  });

  test('normalize mode converts 13x20 book pattern to 18x24 swatch', () {
    final norm = RaglanEngine.calculatePattern(
      builtInPresets['wife_turquoise_cardigan']!.copyWith(
        sizingMode: SizingMode.normalize,
        origGaugeSts: 13.0,
        origGaugeRows: 20.0,
        origNeckSts: 65,
        origChestSts: 122,
        origSleeveSts: 46,
        origYokeRows: 40,
      ),
    );
    expect(norm.summary.castOnTotal, equals(97));
    expect(norm.summary.buttonedChestCircCm, closeTo(93.3, 1.5));
    expect(norm.invariants.allPassed, isTrue);
  });

  test('foldedCuff uses seamless needle join wording (no sewing)', () {
    final folded = RaglanEngine.calculatePattern(
      builtInPresets['wife_turquoise_cardigan']!.copyWith(foldedCuff: true),
    );
    final lastSleeve = folded.sleeveRows.last;
    expect(
      lastSleeve.instructionsPl.join(' ').toLowerCase(),
      contains('bezszwowo na drutach'),
    );
  });

  test('zero compressed notation across all stitch types', () {
    for (final stId in stitchCatalog.keys) {
      final p = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!.copyWith(
          mainStitch: stId,
          sleeveStitch: stId,
        ),
      );
      for (final r in p.rows) {
        for (final line in r.instructionsPl) {
          expect(
            compressedNotationRe.hasMatch(line),
            isFalse,
            reason: 'Compressed notation in stitch=$stId row=${r.rowNumber}: $line',
          );
        }
      }
      expect(p.invariants.allPassed, isTrue);
    }
  });

  test('diagnoseRow detects Row 27 +1 stitch and shifted marker', () {
    final p = RaglanEngine.calculatePattern(
      builtInPresets['wife_turquoise_cardigan']!,
    );
    final expLf = p.rows[26].sectionCounts['left_front']!;
    final expLb = p.rows[26].sectionCounts['left_band']!;

    final plusOne = RaglanEngine.diagnoseRow(
      p,
      27,
      actualSections: {'left_front': expLf + 1},
    );
    expect(plusOne.status, equals('mismatch'));
    expect(plusOne.hypotheses.first.type, equals('accidental_yarn_over'));
    expect(plusOne.hypotheses[1].type, equals('extra_increase'));

    final shifted = RaglanEngine.diagnoseRow(
      p,
      27,
      actualSections: {'left_front': expLf + 1, 'left_band': expLb - 1},
    );
    expect(shifted.hypotheses.first.type, equals('shifted_marker'));
    expect(shifted.hypotheses.first.titlePl, contains('P2'));
  });

  test('simulated komin triggers no_komin invariant failure', () {
    final bad = RaglanEngine.calculatePattern(
      builtInPresets['wife_turquoise_cardigan']!.copyWith(
        unIncreasedNeckRows: 16,
      ),
    );
    expect(bad.invariants.allPassed, isFalse);
    expect(
      bad.invariants.checks.firstWhere((c) => c.id == 'no_komin').passed,
      isFalse,
    );
  });

  group('createNeutralConfigForType (D-04, D-09)', () {
    test('builtInPresets preserves all 3 entries', () {
      expect(
        builtInPresets.keys,
        containsAll(['wife_turquoise_cardigan', 'cable_pullover', 'raglan_hat']),
      );
    });

    test('all neutral configs pass 7/7 invariants with zero compressed notation', () {
      for (final type in GarmentType.values) {
        final cfg = createNeutralConfigForType(type);
        final p = RaglanEngine.calculatePattern(cfg);
        expect(
          p.invariants.allPassed,
          isTrue,
          reason:
              'Neutral ${type.id} failed invariants: ${p.invariants.checks.where((c) => !c.passed).map((c) => '${c.id}: ${c.detailPl}').join('; ')}',
        );
        expect(p.invariants.checks.length, equals(7));
        expect(cfg.garmentType, equals(type));
        for (final r in p.rows) {
          for (final line in r.instructionsPl) {
            expect(
              compressedNotationRe.hasMatch(line),
              isFalse,
              reason:
                  'Compressed notation in neutral ${type.id} body row=${r.rowNumber}: $line',
            );
          }
        }
        for (final r in p.sleeveRows) {
          for (final line in r.instructionsPl) {
            expect(
              compressedNotationRe.hasMatch(line),
              isFalse,
              reason:
                  'Compressed notation in neutral ${type.id} sleeve row=${r.rowNumber}: $line',
            );
          }
        }
      }
    });

    test('custom titlePl overrides default and blank title falls back', () {
      final custom = createNeutralConfigForType(
        GarmentType.pullover,
        titlePl: '  Mój jesienny sweter  ',
      );
      expect(custom.titlePl, equals('Mój jesienny sweter'));

      final blank = createNeutralConfigForType(
        GarmentType.hat,
        titlePl: '   ',
      );
      expect(blank.titlePl, equals('Nowa czapka raglanowa'));
    });
  });

  group('hasStructuralDifferenceFrom (D-06)', () {
    test('ignores non-structural metadata, colors, yarn stock, and <= 1e-6 float delta', () {
      final base = builtInPresets['wife_turquoise_cardigan']!;
      final modified = base.copyWith(
        id: 'wzor_other_1234',
        titlePl: 'Nowa nazwa robocza',
        yarnPrimaryColor: '#000000',
        yarnMohairColor: '#ffffff',
        mohairFuzz: 0.15,
        primaryYarnName: 'Inna wełna',
        secondaryYarnName: 'Inny moher',
        primarySkeinsAvailable: 99,
        primaryMetersPerSkein: 500,
        secondarySkeinsAvailable: 42,
        secondaryMetersPerSkein: 400,
        gaugeSts: base.gaugeSts + 1e-8,
      );
      expect(base.hasStructuralDifferenceFrom(modified), isFalse);
      expect(modified.hasStructuralDifferenceFrom(base), isFalse);
    });

    test('detects structural changes including needle sizes and garment fields', () {
      final base = builtInPresets['wife_turquoise_cardigan']!;
      final cases = <String, RaglanConfig>{
        'chestCircCm': base.copyWith(chestCircCm: base.chestCircCm + 2.0),
        'gaugeSts': base.copyWith(gaugeSts: base.gaugeSts + 1.0),
        'needleMm': base.copyWith(needleMm: base.needleMm + 0.5),
        'ribNeedleMm': base.copyWith(ribNeedleMm: base.ribNeedleMm + 0.5),
        'mainStitch': base.copyWith(mainStitch: 'stockinette'),
        'raglanLineStyle': base.copyWith(
          raglanLineStyle: RaglanLineStyle.curvedCompound,
        ),
        'garmentType': base.copyWith(garmentType: GarmentType.pullover),
        'buttonholeStartRow': base.copyWith(
          buttonholeStartRow: base.buttonholeStartRow + 2,
        ),
        'unIncreasedNeckRows': base.copyWith(
          unIncreasedNeckRows: base.unIncreasedNeckRows + 2,
        ),
        'hatHeadCircCm': base.copyWith(hatHeadCircCm: base.hatHeadCircCm + 1.0),
      };
      for (final entry in cases.entries) {
        expect(
          base.hasStructuralDifferenceFrom(entry.value),
          isTrue,
          reason: 'Expected structural change for ${entry.key}',
        );
      }
    });
  });

  group('buildBoundedCopyTitle (D-10)', () {
    test('uses default base for empty or whitespace input', () {
      expect(buildBoundedCopyTitle(''), equals('Wzór raglanowy (kopia)'));
      expect(buildBoundedCopyTitle('   \t '), equals('Wzór raglanowy (kopia)'));
    });

    test('appends suffix for short titles', () {
      expect(
        buildBoundedCopyTitle('Kardigan mamy'),
        equals('Kardigan mamy (kopia)'),
      );
      expect(
        buildBoundedCopyTitle('  Kardigan mamy  '),
        equals('Kardigan mamy (kopia)'),
      );
    });

    test('preserves (kopia) suffix within 120 chars including Polish diacritics', () {
      const polish = 'ąćęłńóśźż ';
      final longTitle = List.filled(12, polish).join(); // 120 chars
      expect(longTitle.length, equals(kMaxPatternTitleLength));

      final copy = buildBoundedCopyTitle(longTitle);
      expect(copy.length, lessThanOrEqualTo(kMaxPatternTitleLength));
      expect(copy.endsWith(' (kopia)'), isTrue);

      final exactFit = 'a' * (kMaxPatternTitleLength - ' (kopia)'.length);
      expect(
        buildBoundedCopyTitle(exactFit),
        equals('$exactFit (kopia)'),
      );
      expect(
        buildBoundedCopyTitle(exactFit).length,
        equals(kMaxPatternTitleLength),
      );
    });
  });

  group('findFirstIncompleteTarget (D-11)', () {
    test('returns first missing row in body with matching index', () {
      final p = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final completedBody = {p.rows[0].rowNumber, p.rows[1].rowNumber};
      final target = findFirstIncompleteTarget(p, completedBody, const {});
      expect(target.section, equals('body'));
      expect(target.rowNumber, equals(p.rows[2].rowNumber));
      expect(target.index, equals(2));
      expect(target.allDone, isFalse);
    });

    test('returns first missing sleeve row when body is 100% completed', () {
      final p = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final allBody = p.rows.map((r) => r.rowNumber).toSet();
      final completedSleeves = {p.sleeveRows[0].rowNumber};
      final target = findFirstIncompleteTarget(p, allBody, completedSleeves);
      expect(target.section, equals('sleeves'));
      expect(target.rowNumber, equals(p.sleeveRows[1].rowNumber));
      expect(target.index, equals(1));
      expect(target.allDone, isFalse);
    });

    test('returns allDone=true for completed hat and completed cardigan', () {
      final hat = RaglanEngine.calculatePattern(
        builtInPresets['raglan_hat']!,
      );
      final allHatBody = hat.rows.map((r) => r.rowNumber).toSet();
      final hatTarget = findFirstIncompleteTarget(hat, allHatBody, const {});
      expect(hatTarget.allDone, isTrue);
      expect(hatTarget.rowNumber, isNull);
      expect(hatTarget.section, equals('body'));
      expect(hatTarget.index, equals(0));

      final cardigan = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final allCardiganBody = cardigan.rows.map((r) => r.rowNumber).toSet();
      final allCardiganSleeves =
          cardigan.sleeveRows.map((r) => r.rowNumber).toSet();
      final cardTarget = findFirstIncompleteTarget(
        cardigan,
        allCardiganBody,
        allCardiganSleeves,
      );
      expect(cardTarget.allDone, isTrue);
      expect(cardTarget.rowNumber, isNull);
      expect(cardTarget.section, equals('body'));
      expect(cardTarget.index, equals(0));
    });
  });
}
