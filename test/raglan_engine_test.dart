import 'package:flutter_test/flutter_test.dart';
import 'package:pracownia_raglanu/engine/raglan_engine.dart';
import 'package:pracownia_raglanu/engine/raglan_models.dart';
import 'package:pracownia_raglanu/engine/stitch_catalog.dart';
import 'package:pracownia_raglanu/services/cloud_projects_service.dart';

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
      final target = findFirstIncompleteTarget(p, p.rows[1].rowNumber, 0);
      expect(target.section, equals('body'));
      expect(target.rowNumber, equals(p.rows[2].rowNumber));
      expect(target.index, equals(2));
      expect(target.allDone, isFalse);
    });

    test('returns first missing sleeve row when body is 100% completed', () {
      final p = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final target = findFirstIncompleteTarget(
        p,
        p.rows.last.rowNumber,
        p.sleeveRows[0].rowNumber,
      );
      expect(target.section, equals('sleeves'));
      expect(target.rowNumber, equals(p.sleeveRows[1].rowNumber));
      expect(target.index, equals(1));
      expect(target.allDone, isFalse);
    });

    test('returns allDone=true for completed hat and completed cardigan', () {
      final hat = RaglanEngine.calculatePattern(
        builtInPresets['raglan_hat']!,
      );
      final hatTarget = findFirstIncompleteTarget(
        hat,
        hat.rows.last.rowNumber,
        0,
      );
      expect(hatTarget.allDone, isTrue);
      expect(hatTarget.rowNumber, isNull);
      expect(hatTarget.section, equals('body'));
      expect(hatTarget.index, equals(0));

      final cardigan = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final cardTarget = findFirstIncompleteTarget(
        cardigan,
        cardigan.rows.last.rowNumber,
        cardigan.sleeveRows.last.rowNumber,
      );
      expect(cardTarget.allDone, isTrue);
      expect(cardTarget.rowNumber, isNull);
      expect(cardTarget.section, equals('body'));
      expect(cardTarget.index, equals(0));
    });
  });

  group('Contiguous row cursors & Firestore compatibility (261226-bvy)', () {
    test('underarmSplitRowNumber matches totalYokeRows + 1 for cardigan/pullover and null for hat', () {
      final cardigan = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final pullover = RaglanEngine.calculatePattern(
        builtInPresets['cable_pullover']!,
      );
      final hat = RaglanEngine.calculatePattern(
        builtInPresets['raglan_hat']!,
      );

      expect(
        underarmSplitRowNumber(cardigan),
        equals(cardigan.summary.totalYokeRows + 1),
      );
      expect(
        underarmSplitRowNumber(pullover),
        equals(pullover.summary.totalYokeRows + 1),
      );
      expect(underarmSplitRowNumber(hat), isNull);
    });

    test('body forward prefix marking and rollback work contiguously', () {
      final p = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final forward = toggleContiguousBodyRow(
        p,
        currentBody: 4,
        currentSleeve: 0,
        tappedRow: 10,
      );
      expect(forward.body, equals(10));
      expect(forward.sleeve, equals(0));

      final rollback = toggleContiguousBodyRow(
        p,
        currentBody: 10,
        currentSleeve: 0,
        tappedRow: 6,
      );
      expect(rollback.body, equals(5));
      expect(rollback.sleeve, equals(0));
    });

    test('sleeves lock before splitRow, allow parallel knitting after splitRow, and reset only below splitRow', () {
      final p = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final splitRow = underarmSplitRowNumber(p)!;
      expect(splitRow, lessThan(p.rows.last.rowNumber));

      // Before splitRow: locked to 0
      expect(
        clampContiguousProgress(p, lastBodyRow: splitRow - 1, lastSleeveRow: 5),
        equals((body: splitRow - 1, sleeve: 0)),
      );
      expect(
        toggleContiguousSleeveRow(
          p,
          currentBody: splitRow - 1,
          currentSleeve: 0,
          tappedRow: 3,
        ),
        equals(0),
      );

      // At splitRow (body unfinished): parallel sleeve knitting enabled
      final sleeveForward = toggleContiguousSleeveRow(
        p,
        currentBody: splitRow,
        currentSleeve: 0,
        tappedRow: 4,
      );
      expect(sleeveForward, equals(4));
      final sleeveRollback = toggleContiguousSleeveRow(
        p,
        currentBody: splitRow,
        currentSleeve: 4,
        tappedRow: 2,
      );
      expect(sleeveRollback, equals(1));

      // Roll back body to >= splitRow: preserves sleeve progress
      final bodyKeepSleeve = toggleContiguousBodyRow(
        p,
        currentBody: splitRow + 5,
        currentSleeve: 4,
        tappedRow: splitRow + 1,
      );
      expect(bodyKeepSleeve.body, equals(splitRow));
      expect(bodyKeepSleeve.sleeve, equals(4));

      // Roll back body below splitRow: resets sleeve cursor to 0
      final bodyResetSleeve = toggleContiguousBodyRow(
        p,
        currentBody: splitRow + 5,
        currentSleeve: 4,
        tappedRow: splitRow,
      );
      expect(bodyResetSleeve.body, equals(splitRow - 1));
      expect(bodyResetSleeve.sleeve, equals(0));

      // Hat always keeps sleeve cursor at 0
      final hat = RaglanEngine.calculatePattern(builtInPresets['raglan_hat']!);
      expect(
        clampContiguousProgress(hat, lastBodyRow: 10, lastSleeveRow: 5),
        equals((body: 10, sleeve: 0)),
      );
      expect(
        toggleContiguousSleeveRow(
          hat,
          currentBody: hat.rows.last.rowNumber,
          currentSleeve: 0,
          tappedRow: 1,
        ),
        equals(0),
      );
    });

    test('encodeRowCursor, decodeMaxRowCursor, and legacy normalization match Firestore wire rules', () {
      expect(CloudProjectsService.encodeRowCursor(0), equals('[]'));
      expect(CloudProjectsService.encodeRowCursor(-3), equals('[]'));
      expect(CloudProjectsService.encodeRowCursor(45), equals('[45]'));

      expect(CloudProjectsService.decodeMaxRowCursor([1, 2, 4]), equals(4));
      expect(CloudProjectsService.decodeMaxRowCursor([45]), equals(45));
      expect(CloudProjectsService.decodeMaxRowCursor([]), equals(0));
      expect(CloudProjectsService.decodeMaxRowCursor({}), equals(0));
      expect(
        CloudProjectsService.decodeMaxRowCursor([-2, 'x', double.nan, 7.0]),
        equals(7),
      );
      expect(CloudProjectsService.decodeMaxRowCursor([-5, -1]), equals(0));

      final p = RaglanEngine.calculatePattern(
        builtInPresets['wife_turquoise_cardigan']!,
      );
      final normalized = clampContiguousProgress(
        p,
        lastBodyRow: CloudProjectsService.decodeMaxRowCursor([1, 2, 4]),
        lastSleeveRow: CloudProjectsService.decodeMaxRowCursor([1, 2]),
      );
      expect(normalized, equals((body: 4, sleeve: 0)));
    });
  });

  group('Code review regressions (CR-03, WR-02, WR-03, WR-12)', () {
    test('CR-03: fromJson rejects NaN/Infinity and mergePatch preserves valid config against bad types/enums/id', () {
      final base = builtInPresets['wife_turquoise_cardigan']!;
      final json = base.toJson();
      json['gaugeSts'] = 'NaN';
      json['chestCircCm'] = double.nan;
      json['origChestSts'] = double.infinity;
      json['motifW'] = double.nan;

      final parsed = RaglanConfig.fromJson(json);
      expect(parsed.gaugeSts, equals(18.0));
      expect(parsed.chestCircCm, equals(94.0));
      expect(parsed.origChestSts, equals(122));
      expect(parsed.motifW, equals(3));

      final patched = base.mergePatch({
        'id': 'hijacked_id',
        'gaugeSts': 'NaN',
        'chestCircCm': 'not-a-number',
        'garmentType': 'sweater',
        'mainStitch': 'unknown_stitch',
        'raglanStyle': 'invalid_style',
        'hasCollarTab': 'yes',
        'titlePl': '   ',
        'needleMm': 4.0,
      });
      expect(patched.id, equals(base.id));
      expect(patched.gaugeSts, equals(base.gaugeSts));
      expect(patched.chestCircCm, equals(base.chestCircCm));
      expect(patched.garmentType, equals(base.garmentType));
      expect(patched.mainStitch, equals(base.mainStitch));
      expect(patched.raglanStyle, equals(base.raglanStyle));
      expect(patched.hasCollarTab, equals(base.hasCollarTab));
      expect(patched.titlePl, equals(base.titlePl));
      expect(patched.needleMm, equals(4.0));
    });

    test('WR-02: hat with raglanStripSts 1 or 2 emits bind_off alert in final crown round and passes invariants', () {
      for (final stripSts in [1, 2]) {
        final cfg = createNeutralConfigForType(GarmentType.hat)
            .copyWith(raglanStripSts: stripSts);
        final p = RaglanEngine.calculatePattern(cfg);
        expect(p.invariants.allPassed, isTrue);
        final lastRow = p.rows.last;
        expect(
          lastRow.alerts.any((a) => a.type == 'bind_off'),
          isTrue,
          reason: 'Missing bind_off alert for hat raglanStripSts=$stripSts',
        );
      }
    });

    test('WR-03: cardigan with bandSts=0 produces zero buttonholes and no negative stitch counts', () {
      final cfg = builtInPresets['wife_turquoise_cardigan']!.copyWith(
        bandSts: 0,
        buttonholeStartRow: 11,
        buttonholeSpacingRows: 20,
        buttonholeWidthSts: 2,
      );
      final p = RaglanEngine.calculatePattern(cfg);
      for (final row in p.rows) {
        expect(row.alerts.any((a) => a.type == 'buttonhole'), isFalse);
        for (final line in row.instructionsPl) {
          expect(line.contains('-1'), isFalse, reason: 'Row ${row.rowNumber}: $line');
          expect(line.contains('-4'), isFalse, reason: 'Row ${row.rowNumber}: $line');
        }
      }
    });

    test('WR-12: buildBoundedCopyTitle does not split UTF-16 surrogate pairs', () {
      // 111 'a' + 1 emoji (2 UTF-16 units) = 113 > 112 base budget before ' (kopia)'
      final title = '${'a' * 111}🧶extra';
      final copy = buildBoundedCopyTitle(title);
      expect(copy.endsWith(' (kopia)'), isTrue);
      expect(copy.length, lessThanOrEqualTo(kMaxPatternTitleLength));
      // Ensure no lone UTF-16 surrogates remain
      for (final unit in copy.codeUnits) {
        final isHigh = unit >= 0xD800 && unit <= 0xDBFF;
        final isLow = unit >= 0xDC00 && unit <= 0xDFFF;
        expect(isHigh || isLow, isFalse);
      }
    });
  });
}
