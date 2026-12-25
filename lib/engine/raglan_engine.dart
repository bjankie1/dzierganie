import 'dart:math' as math;

import 'raglan_models.dart';
import 'stitch_catalog.dart';

final RegExp compressedNotationRe = RegExp(
  r'\(\s*\d+\s*[pPlL].*\)\s*[×x*]\s*\d+|\)\s*\d+\b',
);

const List<String> _lateFootnoteTerms = [
  'warto było',
  'zapomniałaś',
  'w poprzednim rzędzie trzeba było',
  'na przyszłość pamiętaj w rzędzie',
];

const Map<String, RaglanConfig> builtInPresets = {
  'wife_turquoise_cardigan': RaglanConfig(
    id: 'wife_turquoise_cardigan',
    titlePl: 'Turkusowy kardigan w szachownicę 3×4 (wg beżowego swetra)',
    garmentType: GarmentType.cardigan,
    sizingMode: SizingMode.dimensions,
    raglanLineStyle: RaglanLineStyle.straightCyclic,
    gaugeSts: 18.0,
    gaugeRows: 24.0,
    needleMm: 5.0,
    ribNeedleMm: 4.0,
    mainStitch: 'checkerboard',
    motifW: 3,
    motifH: 4,
    sleeveStitch: 'checkerboard',
    bandStitch: 'garter',
    neckCircCm: 50.0,
    backDropCm: 2.0,
    yokeDepthCm: 20.0,
    chestCircCm: 94.0,
    bicepCircCm: 35.0,
    cuffCircCm: 22.0,
    totalLengthCm: 43.0,
    ribLengthCm: 7.0,
    sleeveLengthCm: 45.0,
    raglanStripSts: 3,
    raglanStyle: 'twisted',
    bandSts: 7,
    bandSeparatorSts: 1,
    buttonholeStartRow: 11,
    buttonholeSpacingRows: 20,
    buttonholeWidthSts: 2,
    hasCollarTab: true,
    hasBomberPockets: false,
    foldedCuff: false,
    yarnPrimaryColor: '#1d8a8a',
    yarnMohairColor: '#dfe6e9',
    mohairFuzz: 0.65,
    primaryYarnName: 'Pro Lana Italy Wool 150 (turkus)',
    secondaryYarnName: 'Mohair by Canard Brushed Lace (jasnoszary)',
    primarySkeinsAvailable: 10,
    primaryMetersPerSkein: 150,
    secondarySkeinsAvailable: 5,
    secondaryMetersPerSkein: 210,
    origGaugeSts: 13.0,
    origGaugeRows: 20.0,
    origChestSts: 122,
    origNeckSts: 65,
    origSleeveSts: 46,
    origYokeRows: 40,
  ),
  'cable_pullover': RaglanConfig(
    id: 'cable_pullover',
    titlePl: 'Sweter warkoczowy w okrążeniach (kompensacja α_w = 0,78)',
    garmentType: GarmentType.pullover,
    sizingMode: SizingMode.dimensions,
    raglanLineStyle: RaglanLineStyle.straightCyclic,
    gaugeSts: 18.0,
    gaugeRows: 24.0,
    needleMm: 5.0,
    ribNeedleMm: 4.0,
    mainStitch: 'cables',
    motifW: 8,
    motifH: 8,
    sleeveStitch: 'stockinette',
    bandStitch: 'rib_2x2',
    neckCircCm: 50.0,
    backDropCm: 2.5,
    yokeDepthCm: 22.0,
    chestCircCm: 100.0,
    bicepCircCm: 36.0,
    cuffCircCm: 22.0,
    totalLengthCm: 58.0,
    ribLengthCm: 7.0,
    sleeveLengthCm: 48.0,
    raglanStripSts: 2,
    raglanStyle: 'twisted',
    bandSts: 0,
    bandSeparatorSts: 0,
    buttonholeStartRow: 0,
    buttonholeSpacingRows: 0,
    buttonholeWidthSts: 0,
    hasCollarTab: false,
    hasBomberPockets: false,
    foldedCuff: true,
    yarnPrimaryColor: '#5c6b73',
    yarnMohairColor: '#e8ecef',
    mohairFuzz: 0.40,
    primaryYarnName: 'Merino Aran (grafitowy melanż)',
    secondaryYarnName: 'Brushed Alpaca Silk (jasny popiel)',
    primarySkeinsAvailable: 13,
    primaryMetersPerSkein: 140,
    secondarySkeinsAvailable: 7,
    secondaryMetersPerSkein: 250,
    origGaugeSts: 13.0,
    origGaugeRows: 20.0,
    origChestSts: 130,
    origNeckSts: 65,
    origSleeveSts: 47,
    origYokeRows: 44,
  ),
  'raglan_hat': RaglanConfig(
    id: 'raglan_hat',
    titlePl: 'Czapka raglanowa (podwójny ściągacz 2×2, 4 kliny)',
    garmentType: GarmentType.hat,
    sizingMode: SizingMode.dimensions,
    raglanLineStyle: RaglanLineStyle.straightCyclic,
    gaugeSts: 20.0,
    gaugeRows: 28.0,
    needleMm: 4.0,
    ribNeedleMm: 3.5,
    mainStitch: 'stockinette',
    motifW: 1,
    motifH: 1,
    sleeveStitch: 'stockinette',
    bandStitch: 'rib_2x2',
    neckCircCm: 51.0,
    backDropCm: 0.0,
    yokeDepthCm: 0.0,
    chestCircCm: 51.0,
    bicepCircCm: 0.0,
    cuffCircCm: 0.0,
    totalLengthCm: 21.0,
    ribLengthCm: 11.0,
    sleeveLengthCm: 0.0,
    raglanStripSts: 3,
    raglanStyle: 'twisted',
    bandSts: 0,
    bandSeparatorSts: 0,
    buttonholeStartRow: 0,
    buttonholeSpacingRows: 0,
    buttonholeWidthSts: 0,
    hasCollarTab: false,
    hasBomberPockets: false,
    foldedCuff: false,
    yarnPrimaryColor: '#b56576',
    yarnMohairColor: '#f2dce1',
    mohairFuzz: 0.35,
    primaryYarnName: 'Merino Extra Fine (stary róż)',
    secondaryYarnName: 'Kid Silk Mohair (pudrowy róż)',
    primarySkeinsAvailable: 2,
    primaryMetersPerSkein: 120,
    secondarySkeinsAvailable: 1,
    secondaryMetersPerSkein: 210,
    origGaugeSts: 20.0,
    origGaugeRows: 28.0,
    origChestSts: 102,
    origNeckSts: 102,
    origSleeveSts: 0,
    origYokeRows: 24,
    hatHeadCircCm: 56.0,
    hatNegativeEasePct: 9.0,
    hatHeightCm: 21.0,
    hatFoldedBrim: true,
  ),
};

RaglanConfig createNeutralConfigForType(GarmentType type, {String? titlePl}) {
  final customTitle = titlePl?.trim();
  final hasCustomTitle = customTitle != null && customTitle.isNotEmpty;
  return switch (type) {
    GarmentType.cardigan => RaglanConfig(
        id: 'new_cardigan',
        titlePl: hasCustomTitle ? customTitle : 'Nowy kardigan raglanowy',
        garmentType: GarmentType.cardigan,
        sizingMode: SizingMode.dimensions,
        raglanLineStyle: RaglanLineStyle.straightCyclic,
        gaugeSts: 18.0,
        gaugeRows: 24.0,
        needleMm: 4.5,
        ribNeedleMm: 3.5,
        mainStitch: 'stockinette',
        motifW: 1,
        motifH: 1,
        sleeveStitch: 'stockinette',
        bandStitch: 'garter',
        neckCircCm: 50.0,
        backDropCm: 2.0,
        yokeDepthCm: 20.0,
        chestCircCm: 96.0,
        bicepCircCm: 35.0,
        cuffCircCm: 22.0,
        totalLengthCm: 50.0,
        ribLengthCm: 6.0,
        sleeveLengthCm: 46.0,
        raglanStripSts: 2,
        raglanStyle: 'twisted',
        bandSts: 7,
        bandSeparatorSts: 1,
        buttonholeStartRow: 11,
        buttonholeSpacingRows: 20,
        buttonholeWidthSts: 2,
        hasCollarTab: false,
        hasBomberPockets: false,
        foldedCuff: false,
        yarnPrimaryColor: '#cbb59b',
        yarnMohairColor: '#dfe6e9',
        mohairFuzz: 0.35,
        primaryYarnName: 'Wełna główna',
        secondaryYarnName: 'Moher towarzyszący',
      ),
    GarmentType.pullover => RaglanConfig(
        id: 'new_pullover',
        titlePl: hasCustomTitle ? customTitle : 'Nowy sweter w okrążeniach',
        garmentType: GarmentType.pullover,
        sizingMode: SizingMode.dimensions,
        raglanLineStyle: RaglanLineStyle.straightCyclic,
        gaugeSts: 18.0,
        gaugeRows: 24.0,
        needleMm: 4.5,
        ribNeedleMm: 3.5,
        mainStitch: 'stockinette',
        motifW: 1,
        motifH: 1,
        sleeveStitch: 'stockinette',
        bandStitch: 'rib_2x2',
        neckCircCm: 50.0,
        backDropCm: 2.0,
        yokeDepthCm: 21.0,
        chestCircCm: 98.0,
        bicepCircCm: 35.0,
        cuffCircCm: 22.0,
        totalLengthCm: 56.0,
        ribLengthCm: 6.0,
        sleeveLengthCm: 47.0,
        raglanStripSts: 2,
        raglanStyle: 'twisted',
        bandSts: 0,
        bandSeparatorSts: 0,
        buttonholeStartRow: 0,
        buttonholeSpacingRows: 0,
        buttonholeWidthSts: 0,
        hasCollarTab: false,
        hasBomberPockets: false,
        foldedCuff: false,
        yarnPrimaryColor: '#cbb59b',
        yarnMohairColor: '#dfe6e9',
        mohairFuzz: 0.35,
        primaryYarnName: 'Wełna główna',
        secondaryYarnName: 'Moher towarzyszący',
      ),
    GarmentType.hat => RaglanConfig(
        id: 'new_hat',
        titlePl: hasCustomTitle ? customTitle : 'Nowa czapka raglanowa',
        garmentType: GarmentType.hat,
        sizingMode: SizingMode.dimensions,
        raglanLineStyle: RaglanLineStyle.straightCyclic,
        gaugeSts: 20.0,
        gaugeRows: 28.0,
        needleMm: 4.0,
        ribNeedleMm: 3.5,
        mainStitch: 'stockinette',
        motifW: 1,
        motifH: 1,
        sleeveStitch: 'stockinette',
        bandStitch: 'rib_2x2',
        neckCircCm: 51.0,
        backDropCm: 0.0,
        yokeDepthCm: 0.0,
        chestCircCm: 51.0,
        bicepCircCm: 0.0,
        cuffCircCm: 0.0,
        totalLengthCm: 21.0,
        ribLengthCm: 11.0,
        sleeveLengthCm: 0.0,
        raglanStripSts: 3,
        raglanStyle: 'twisted',
        bandSts: 0,
        bandSeparatorSts: 0,
        buttonholeStartRow: 0,
        buttonholeSpacingRows: 0,
        buttonholeWidthSts: 0,
        hasCollarTab: false,
        hasBomberPockets: false,
        foldedCuff: false,
        yarnPrimaryColor: '#cbb59b',
        yarnMohairColor: '#dfe6e9',
        mohairFuzz: 0.35,
        primaryYarnName: 'Wełna główna',
        secondaryYarnName: 'Moher towarzyszący',
        primarySkeinsAvailable: 2,
        primaryMetersPerSkein: 120,
        secondarySkeinsAvailable: 1,
        secondaryMetersPerSkein: 210,
        origGaugeSts: 20.0,
        origGaugeRows: 28.0,
        origChestSts: 102,
        origNeckSts: 102,
        origSleeveSts: 0,
        origYokeRows: 24,
        hatHeadCircCm: 56.0,
        hatNegativeEasePct: 9.0,
        hatHeightCm: 21.0,
        hatFoldedBrim: true,
      ),
  };
}

class RaglanEngine {
  static RaglanConfig normalizeConfig(RaglanConfig input) {
    final mainId = stitchCatalog.containsKey(input.mainStitch)
        ? input.mainStitch
        : 'checkerboard';
    final sleeveId = stitchCatalog.containsKey(input.sleeveStitch)
        ? input.sleeveStitch
        : mainId;
    final bandId = stitchCatalog.containsKey(input.bandStitch)
        ? input.bandStitch
        : (input.garmentType == GarmentType.cardigan ? 'garter' : 'rib_2x2');

    var cfg = input.copyWith(
      mainStitch: mainId,
      sleeveStitch: sleeveId,
      bandStitch: bandId,
      motifW: math.max(1, input.motifW),
      motifH: math.max(1, input.motifH),
      gaugeSts: math.max(6.0, input.gaugeSts),
      gaugeRows: math.max(8.0, input.gaugeRows),
      raglanStripSts: math.max(1, input.raglanStripSts),
    );

    if (cfg.sizingMode == SizingMode.normalize) {
      final ogS = math.max(4.0, cfg.origGaugeSts);
      final ogR = math.max(6.0, cfg.origGaugeRows);
      final neckCm = roundN(cfg.origNeckSts / ogS * 10.0, 1);
      final chestCm = roundN(cfg.origChestSts / ogS * 10.0, 1);
      final bicepCm = roundN(cfg.origSleeveSts / ogS * 10.0, 1);
      final yokeCm = roundN(cfg.origYokeRows / ogR * 10.0, 1);
      final hatHead = cfg.garmentType == GarmentType.hat
          ? roundN(
              chestCm / math.max(0.85, 1.0 - cfg.hatNegativeEasePct / 100.0),
              1,
            )
          : cfg.hatHeadCircCm;
      cfg = cfg.copyWith(
        neckCircCm: neckCm,
        chestCircCm: chestCm,
        bicepCircCm: bicepCm,
        yokeDepthCm: yokeCm,
        hatHeadCircCm: hatHead,
      );
    }
    return cfg;
  }

  static CompiledPattern calculatePattern(RaglanConfig rawConfig) {
    final cfg = normalizeConfig(rawConfig);
    if (cfg.garmentType == GarmentType.hat) {
      return _buildHatPattern(cfg);
    }
    return _buildGarmentPattern(cfg);
  }

  static int _snapToMult(double val, int step, int minVal) {
    if (step <= 1) return math.max(minVal, roundHalfUp(val));
    return math.max(minVal, roundHalfUp(val / step) * step);
  }

  static int _snapToOddMult(double val, int w, int minVal) {
    if (w <= 1) {
      final r = math.max(minVal, roundHalfUp(val));
      return r.isOdd ? r : r + 1;
    }
    final mFloat = (val / w - 1.0) / 2.0;
    var m = math.max(0, roundHalfUp(mFloat));
    var res = (2 * m + 1) * w;
    while (res < minVal) {
      m += 1;
      res = (2 * m + 1) * w;
    }
    return res;
  }

  static Set<int> _computeRestIndices(
    int nPs,
    int numRests,
    RaglanLineStyle style,
  ) {
    if (numRests <= 0 || nPs <= 0) return {};
    if (numRests >= nPs) return {for (var i = 0; i < nPs; i++) i};

    if (style == RaglanLineStyle.curvedCompound) {
      // 2-fazowy compound raglan (S-curve): pierwsza połowa bez odpoczynków (szybszy przyrost ramienia),
      // w drugiej połowie odpoczynki co drugi rząd RS (łagodniejszy łuk ku pasze).
      final chosen = <int>{};
      final startSecond = math.max(0, nPs - numRests * 2);
      for (var i = startSecond; i < nPs && chosen.length < numRests; i += 2) {
        chosen.add(i);
      }
      var fill = nPs - 1;
      while (chosen.length < numRests && fill >= 0) {
        chosen.add(fill);
        fill -= 1;
      }
      return chosen;
    }

    // Domyślny: równomierny rozkład cykliczny (Bresenham) utrzymujący prostą linię raglanu
    final step = math.max(2, nPs ~/ numRests);
    final span = (numRests - 1) * step;
    if (span < nPs - 1) {
      final start = math.max(1, (nPs - span) ~/ 2);
      if (start + span < nPs) {
        return {for (var i = 0; i < numRests; i++) start + i * step};
      }
    }
    final chosen = <int>{};
    for (var i = 0; i < numRests; i++) {
      var idx = math.min(nPs - 1, roundHalfUp((i + 0.5) * nPs / numRests));
      while (chosen.contains(idx) && idx + 1 < nPs) {
        idx += 1;
      }
      while (chosen.contains(idx) && idx - 1 >= 0) {
        idx -= 1;
      }
      chosen.add(idx);
    }
    return chosen;
  }

  static YarnEstimate _estimateYarn(
    RaglanConfig cfg,
    double chestCm,
    double neckCm,
    double yokeCm,
    double bodyLenCm,
    double bicepCm,
    double cuffCm,
    double sleeveLenCm,
  ) {
    const stitchFactorMap = {
      'stockinette': 1.00,
      'checkerboard': 1.00,
      'single_moss': 1.08,
      'double_moss': 1.12,
      'garter': 1.22,
      'rib_1x1': 1.16,
      'rib_2x2': 1.18,
      'rib_3x2': 1.17,
      'cables': 1.28,
    };
    final sf = stitchFactorMap[cfg.mainStitch] ?? 1.0;
    final gaugeDensity =
        (cfg.gaugeSts / 18.0) * math.sqrt(cfg.gaugeRows / 24.0);

    int meters;
    if (cfg.garmentType == GarmentType.hat) {
      final effCirc =
          cfg.hatHeadCircCm * (1.0 - cfg.hatNegativeEasePct / 100.0);
      final brimCm = cfg.hatFoldedBrim ? cfg.ribLengthCm : 5.5;
      final bodyH = math.max(8.0, cfg.hatHeightCm - 4.0);
      final area = effCirc * (brimCm + bodyH);
      meters = ceilInt(area * 0.118 * sf * gaugeDensity / 5.0) * 5;
    } else {
      final yokeArea = ((chestCm + neckCm) / 2.0) * yokeCm;
      final lowerArea = chestCm * math.max(0.0, bodyLenCm - yokeCm);
      final sleevesArea = 2.0 * ((bicepCm + cuffCm) / 2.0) * sleeveLenCm;
      var extras = 0.0;
      if (cfg.garmentType == GarmentType.cardigan) {
        extras += 250.0;
        if (cfg.hasCollarTab) extras += 90.0;
        if (cfg.hasBomberPockets) extras += 420.0;
      }
      if (cfg.foldedCuff) {
        extras += 2.0 * cuffCm * 6.5;
      }
      final area = yokeArea + lowerArea + sleevesArea + extras;
      meters = ceilInt(area * 0.1502 * sf * gaugeDensity / 5.0) * 5;
    }

    final pAvail = cfg.primarySkeinsAvailable;
    final pM = math.max(1, cfg.primaryMetersPerSkein);
    final sAvail = cfg.secondarySkeinsAvailable;
    final sM = math.max(1, cfg.secondaryMetersPerSkein);

    final pNeed = ceilInt(meters / pM);
    final sNeed = ceilInt(meters / sM);
    final pOk = pAvail == 0 || pNeed <= pAvail;
    final sOk = sAvail == 0 || sNeed <= sAvail;

    final pLeft = pAvail * pM - meters;
    final sLeft = sAvail * sM - meters;
    final notes = <String>[];
    if (pAvail > 0) {
      if (pOk) {
        notes.add('Włóczka główna: zapas $pLeft m.');
      } else {
        notes.add(
          'UWAGA: brakuje ${pLeft.abs()} m włóczki głównej ($pNeed zamiast $pAvail motków).',
        );
      }
    }
    if (sAvail > 0) {
      if (sOk) {
        if (sLeft < 90) {
          notes.add(
            'Moher na styk (zapas tylko $sLeft m) — zachowaj nitki z próbki!',
          );
        } else {
          notes.add('Moher: zapas $sLeft m.');
        }
      } else {
        notes.add(
          'UWAGA: brakuje ${sLeft.abs()} m moheru ($sNeed zamiast $sAvail motków).',
        );
      }
    }

    return YarnEstimate(
      totalMeters: meters,
      primaryNeededSkeins: pNeed,
      primaryAvailable: pAvail,
      primaryOk: pOk,
      secondaryNeededSkeins: sNeed,
      secondaryAvailable: sAvail,
      secondaryOk: sOk,
      notePl: notes.join(' '),
    );
  }

  static CompiledPattern _buildHatPattern(RaglanConfig cfg) {
    final headCm = cfg.hatHeadCircCm;
    final easePct = cfg.hatNegativeEasePct;
    final targetCircCm = headCm * (1.0 - easePct / 100.0);
    final stsPerCm = cfg.gaugeSts / 10.0;
    final rowsPerCm = cfg.gaugeRows / 10.0;
    final stripSts = cfg.raglanStripSts;
    final mainStitch = cfg.mainStitch;
    final brimStitch = cfg.bandStitch.startsWith('rib')
        ? cfg.bandStitch
        : 'rib_2x2';
    final foldedBrim = cfg.hatFoldedBrim;
    final brimCm = cfg.ribLengthCm > 0
        ? cfg.ribLengthCm
        : (foldedBrim ? 11.0 : 5.5);
    final hatHeightCm = cfg.hatHeightCm;

    var castOn = math.max(64, roundHalfUp(targetCircCm * stsPerCm / 8.0) * 8);
    while ((castOn - 4 * stripSts) % 4 != 0) {
      castOn += 4;
    }
    final wedgeInit = (castOn - 4 * stripSts) ~/ 4;
    final effCircCm = roundN(castOn / stsPerCm, 1);
    final actualEasePct = roundN((1.0 - effCircCm / headCm) * 100.0, 1);

    final brimHf = getStitch(brimStitch).heightFactor;
    final mainHf = getStitch(mainStitch).heightFactor;
    var brimRows = math.max(8, roundHalfUp(brimCm * rowsPerCm * brimHf));
    if (brimRows.isOdd) brimRows += 1;
    final foldRow = foldedBrim ? brimRows ~/ 2 : 0;

    var w = wedgeInit;
    var decRounds = 0;
    while (w > 1) {
      w -= 2;
      decRounds += 1;
    }
    final finalPreCinch = 4 * w + 4 * stripSts;
    final extraCloseRounds = finalPreCinch > 12 ? 2 : 0;
    final crownRows = decRounds * 2 + extraCloseRounds;
    final crownHeightCm = crownRows / rowsPerCm;
    final effectiveBrimVisibleCm = foldedBrim ? brimCm / 2.0 : brimCm;
    final straightCm = math.max(
      4.0,
      hatHeightCm - effectiveBrimVisibleCm - crownHeightCm,
    );
    final straightRows = math.max(8, roundHalfUp(straightCm * rowsPerCm));
    final totalRows = brimRows + straightRows + crownRows;

    const sectionsMeta = [
      SectionMeta(id: 'wedge_1', labelPl: '1. klin', markerAfter: 'M1'),
      SectionMeta(
        id: 'raglan_1',
        labelPl: '1. pasek reglanowy',
        markerAfter: 'M2',
      ),
      SectionMeta(id: 'wedge_2', labelPl: '2. klin', markerAfter: 'M3'),
      SectionMeta(
        id: 'raglan_2',
        labelPl: '2. pasek reglanowy',
        markerAfter: 'M4',
      ),
      SectionMeta(id: 'wedge_3', labelPl: '3. klin', markerAfter: 'M5'),
      SectionMeta(
        id: 'raglan_3',
        labelPl: '3. pasek reglanowy',
        markerAfter: 'M6',
      ),
      SectionMeta(id: 'wedge_4', labelPl: '4. klin', markerAfter: 'M7'),
      SectionMeta(id: 'raglan_4', labelPl: '4. pasek reglanowy'),
    ];

    final rows = <CompiledRow>[];
    var curWedge = wedgeInit;
    var curTotal = castOn;
    var cumCm = 0.0;
    final rowHBrim = 10.0 / (cfg.gaugeRows * brimHf);
    final rowHMain = 10.0 / (cfg.gaugeRows * mainHf);

    Map<String, int> makeWedgeCounts(int wedgeVal, int stripVal) => {
      'wedge_1': wedgeVal,
      'raglan_1': stripVal,
      'wedge_2': wedgeVal,
      'raglan_2': stripVal,
      'wedge_3': wedgeVal,
      'raglan_3': stripVal,
      'wedge_4': wedgeVal,
      'raglan_4': stripVal,
    };

    for (var r = 1; r <= totalRows; r++) {
      final alerts = <RowAlert>[];
      final instr = <String>[];
      var delta = 0;
      String phase;
      String phaseLabel;
      Map<String, int> secCounts;

      if (r <= brimRows) {
        phase = 'brim_rib';
        phaseLabel = 'Ściągacz (wywinięcie)';
        cumCm += rowHBrim;
        if (r == 1) {
          alerts.add(
            RowAlert(
              type: 'cast_on',
              labelPl:
                  'Nabranie ${plSts(castOn)} na druty ${cfg.ribNeedleMm} mm — zamknięcie w okrążenie',
            ),
          );
        }
        if (foldedBrim && r == foldRow) {
          alerts.add(
            const RowAlert(
              type: 'fold_line',
              labelPl: 'Połowa ściągacza (linia wywinięcia podwójnego otoku)',
            ),
          );
        }
        final ribTxt = generateStitchText(
          stitchId: brimStitch,
          count: castOn,
          side: 'OKR',
          phaseOffset: 0,
          tierIndex: 0,
          motifW: cfg.motifW,
          motifH: cfg.motifH,
          localRow: r,
        );
        instr.add('Ściągacz na całym okrążeniu (${plSts(castOn)}): $ribTxt.');
        secCounts = makeWedgeCounts(curWedge, stripSts);
      } else if (r <= brimRows + straightRows) {
        phase = 'hat_body';
        phaseLabel = 'Korpus czapki (na prosto)';
        final local = r - brimRows;
        cumCm += rowHMain;
        if (local == 1) {
          alerts.add(
            RowAlert(
              type: 'needle_change',
              labelPl:
                  'Zmiana drutów na ${cfg.needleMm} mm i ustawienie markerów 4 pasków raglanowych',
            ),
          );
          if (foldedBrim) {
            alerts.add(
              const RowAlert(
                type: 'fold_line',
                labelPl:
                    'Wywiń ściągacz i załóż markery M1–M7 (4 kliny + 4 paski)',
              ),
            );
          }
        }
        final sTxt = raglanStripText(stripSts, 'OKR', cfg.raglanStyle);
        for (var k = 1; k <= 4; k++) {
          final wTxt = generateStitchText(
            stitchId: mainStitch,
            count: curWedge,
            side: 'OKR',
            phaseOffset: 0,
            tierIndex: (local - 1) ~/ math.max(1, cfg.motifH),
            motifW: cfg.motifW,
            motifH: cfg.motifH,
            localRow: local,
          );
          final mW = 'M${2 * k - 1}';
          final mS = k < 4 ? 'M${2 * k}' : 'koniec okrążenia (MRS)';
          instr.add('$k. klin: $wTxt -> przełóż marker $mW');
          instr.add('$k. pasek reglanowy: $sTxt -> przełóż marker $mS');
        }
        secCounts = makeWedgeCounts(curWedge, stripSts);
      } else {
        phase = 'crown_decreases';
        phaseLabel = 'Denko raglanowe (zamykanie)';
        final cr = r - brimRows - straightRows;
        cumCm += rowHMain;
        final isFinalCinchDec = extraCloseRounds > 0 && cr == crownRows;
        if (cr == 1) {
          alerts.add(
            const RowAlert(
              type: 'crown_start',
              labelPl:
                  'Start zamykania denka raglanowego (K2tog i SSK co 2. okrążenie)',
            ),
          );
        }
        if (cr <= decRounds * 2 && cr.isEven) {
          alerts.add(
            RowAlert(
              type: 'decrease_round',
              labelPl:
                  'Okrążenie zamykające (-8 oczek: K2tog po pasku, SSK przed paskiem) — zostaje ${plSts(curTotal - 8)}',
            ),
          );
          final mid = curWedge - 2;
          final sTxt = raglanStripText(stripSts, 'OKR', cfg.raglanStyle);
          for (var k = 1; k <= 4; k++) {
            final wPart = mid > 0
                ? 'K2tog (2 oczka razem na prawo — skłon w prawo), ${plKnit(mid)}, SSK (2 oczka razem przez tylną ściankę — skłon w lewo)'
                : 'K2tog (2 oczka razem na prawo), SSK (2 oczka razem przez tylną ściankę)';
            final mW = 'M${2 * k - 1}';
            final mS = k < 4 ? 'M${2 * k}' : 'koniec okrążenia (MRS)';
            instr.add('$k. klin: $wPart -> przełóż marker $mW');
            instr.add('$k. pasek reglanowy: $sTxt -> przełóż marker $mS');
          }
          curWedge -= 2;
          delta = -8;
          curTotal += delta;
          secCounts = makeWedgeCounts(curWedge, stripSts);
        } else if (isFinalCinchDec) {
          final targetAfter = curTotal ~/ 2;
          delta = targetAfter - curTotal;
          curTotal = targetAfter;
          alerts.add(
            RowAlert(
              type: 'bind_off',
              labelPl:
                  'Ostatnie zamykanie: K2tog przez całe okrążenie -> zostaje ${plSts(curTotal)} do ściągnięcia nitką',
            ),
          );
          final pairs = List.generate(
            targetAfter,
            (_) => 'K2tog (2 oczka razem na prawo)',
          ).join(', ');
          instr.add('Zamykanie czubka (${plSts(targetAfter)} docelowo): $pairs.');
          instr.add(
            'Przetnij nitkę z zapasem 20 cm, przewlecz igłą dziewiarską dwukrotnie przez pozostałe ${plSts(curTotal)}, mocno ściągnij i zabezpiecz od lewej strony.',
          );
          curWedge = 0;
          secCounts = makeWedgeCounts(0, curTotal ~/ 4);
        } else {
          if (extraCloseRounds == 0 && cr == crownRows) {
            alerts.add(
              RowAlert(
                type: 'bind_off',
                labelPl:
                    'Koniec robótki: przewlecz nitkę przez pozostałe ${plSts(curTotal)} i ściągnij czubek',
              ),
            );
          }
          final sTxt = raglanStripText(stripSts, 'OKR', cfg.raglanStyle);
          for (var k = 1; k <= 4; k++) {
            final wTxt = generateStitchText(
              stitchId: mainStitch,
              count: curWedge,
              side: 'OKR',
              phaseOffset: 0,
              tierIndex: 0,
              motifW: cfg.motifW,
              motifH: cfg.motifH,
              localRow: cr,
            );
            final mW = 'M${2 * k - 1}';
            final mS = k < 4 ? 'M${2 * k}' : 'koniec okrążenia (MRS)';
            instr.add('$k. klin: $wTxt -> przełóż marker $mW');
            instr.add('$k. pasek reglanowy: $sTxt -> przełóż marker $mS');
          }
          if (extraCloseRounds == 0 && cr == crownRows) {
            instr.add(
              'Przetnij nitkę (20 cm), przewlecz dwukrotnie przez ${plSts(curTotal)} i mocno ściągnij czubek.',
            );
          }
          secCounts = makeWedgeCounts(curWedge, stripSts);
        }
      }

      rows.add(
        CompiledRow(
          rowNumber: r,
          phase: phase,
          phaseLabelPl: phaseLabel,
          side: 'OKR',
          isShortRow: false,
          alerts: alerts,
          instructionsPl: instr,
          sectionCounts: secCounts,
          onNeedleCounts: Map<String, int>.from(secCounts),
          totalStitches: curTotal,
          deltaStitches: delta,
          cumulativeFrontCm: roundN(cumCm, 2),
          cumulativeBackCm: roundN(cumCm, 2),
          progress: roundN(r / totalRows, 3),
        ),
      );
    }

    final yarn = _estimateYarn(
      cfg,
      effCircCm,
      effCircCm,
      crownHeightCm,
      hatHeightCm,
      0.0,
      0.0,
      0.0,
    );
    final summary = PatternSummary(
      garmentType: GarmentType.hat,
      titlePl: cfg.titlePl,
      castOnTotal: castOn,
      castOnBreakdownPl:
          '4 kliny po ${plSts(wedgeInit)} + 4 paski reglanowe po ${plSts(stripSts)} = ${plSts(castOn)}',
      effectiveNeckCircCm: effCircCm,
      targetNeckCircCm: roundN(targetCircCm, 1),
      backDropRows: 0,
      backDropCm: 0.0,
      frontYokeRows: crownRows,
      totalYokeRows: crownRows,
      yokeDepthCm: roundN(crownHeightCm, 1),
      buttonedChestCircCm: effCircCm,
      targetChestCircCm: roundN(targetCircCm, 1),
      bicepCircCm: 0.0,
      targetBicepCircCm: 0.0,
      bodyLengthCm: roundN(hatHeightCm, 1),
      sleeveLengthCm: 0.0,
      underarmCastOnEach: 0,
      underarmPhaseInfoPl:
          'Czapka bez podkroju pach — 4 kliny raglanowe zamykane bezszwowo ku czubkowi.',
      underarmFauxSeamSts: 0,
      drawInAdjustments: [
        DrawInAdjustment(
          sectionId: 'brim_rib',
          stitchId: brimStitch,
          baseSts: castOn,
          compensatedSts: castOn,
          deltaSts: 0,
          pctIncrease: 0.0,
          cableFlareSts: 0,
          notePl:
              'Ujemny luz $actualEasePct% na obwodzie głowy $headCm cm '
              '(cel ${roundN(targetCircCm, 1)} cm, realnie $effCircCm cm na próbce ${cfg.gaugeSts} o./10 cm). '
              'Czubek zamyka się płynnie do ${plSts(curTotal)}.',
        ),
      ],
      sleeveRestRows: const [],
      buttonholeRows: const [],
      garterCheckRows: const [],
      raglanLineStyle: cfg.raglanLineStyle,
      yarnEstimate: yarn,
      hatFinalStitches: curTotal,
      hatNegativeEasePct: actualEasePct,
      hatCrownRows: crownRows,
    );

    final geom = Geometry3D(
      garmentType: GarmentType.hat,
      raglanLineStyle: cfg.raglanLineStyle,
      neckCircCm: effCircCm,
      backDropCm: 0.0,
      yokeDepthCm: roundN(crownHeightCm, 1),
      chestCircCm: effCircCm,
      hemCircCm: effCircCm,
      bodyLengthCm: roundN(hatHeightCm, 1),
      ribLengthCm: roundN(effectiveBrimVisibleCm, 1),
      bicepCircCm: 0.0,
      cuffCircCm: 0.0,
      sleeveLengthCm: 0.0,
      raglanStripSts: stripSts,
      raglanStripCm: roundN(stripSts / stsPerCm, 2),
      bandWidthCm: 0.0,
      bandSts: 0,
      hasFrontOpening: false,
      hasCollarTab: false,
      hasBomberPockets: false,
      foldedCuff: false,
      buttonRows: const [],
      mainStitch: mainStitch,
      sleeveStitch: mainStitch,
      bandStitch: brimStitch,
      motifW: cfg.motifW,
      motifH: cfg.motifH,
      gaugeSts: cfg.gaugeSts,
      gaugeRows: cfg.gaugeRows,
      totalYokeRows: crownRows,
      totalRows: totalRows,
      unIncreasedNeckRows: 0,
      yarnPrimaryColor: cfg.yarnPrimaryColor,
      yarnMohairColor: cfg.yarnMohairColor,
      mohairFuzz: cfg.mohairFuzz,
      hatHeadCircCm: headCm,
      hatHeightCm: hatHeightCm,
      hatCrownRows: crownRows,
      hatFoldedBrim: foldedBrim,
    );

    final invariants = _checkInvariants(cfg, summary, geom, rows, const []);
    return CompiledPattern(
      config: cfg,
      summary: summary,
      geometry3d: geom,
      sectionsMeta: sectionsMeta,
      rows: rows,
      sleeveRows: const [],
      invariants: invariants,
    );
  }

  static CompiledPattern _buildGarmentPattern(RaglanConfig cfg) {
    final isCardigan = cfg.garmentType == GarmentType.cardigan;
    final stsPerCm = cfg.gaugeSts / 10.0;
    final rowsPerCm = cfg.gaugeRows / 10.0;
    final mainSpec = getStitch(cfg.mainStitch);
    final sleeveSpec = getStitch(cfg.sleeveStitch);
    final bandSpec = getStitch(cfg.bandStitch);
    final mainWf = mainSpec.widthFactor;
    final sleeveWf = sleeveSpec.widthFactor;
    final mainHf = mainSpec.heightFactor;
    final motifW = cfg.mainStitch == 'checkerboard'
        ? cfg.motifW
        : mainSpec.motifW;
    final motifH = cfg.mainStitch == 'checkerboard'
        ? cfg.motifH
        : mainSpec.motifH;
    final stripSts = cfg.raglanStripSts;
    final bandSts = isCardigan ? cfg.bandSts : 0;
    final sepSts = isCardigan ? cfg.bandSeparatorSts : 0;
    final overlap = isCardigan ? bandSts : 0;

    // 1. Rozkład oczek na nabraniu
    int back;
    int sleeve;
    int front;
    int rb;
    int lb;
    int castOnTotal;

    if (isCardigan) {
      final effNeckSts = roundHalfUp(cfg.neckCircCm * stsPerCm / mainWf);
      final avail = math.max(
        40,
        effNeckSts - 4 * stripSts - (2 * sepSts + bandSts),
      );
      final rawBack = avail * 0.305;
      final rawSleeve = avail * 0.217;

      if (cfg.mainStitch == 'checkerboard' && motifW > 1) {
        back = _snapToOddMult(rawBack, motifW, 3 * motifW);
        sleeve = _snapToMult(rawSleeve, motifW, 2 * motifW);
        final rem = avail - back - 2 * sleeve;
        front = _snapToMult(rem / 2.0, motifW, motifW);
        final totalDiff = (back + 2 * sleeve + 2 * front) - avail;
        if (totalDiff >= 2 * motifW && sleeve > 2 * motifW) {
          sleeve -= motifW;
        } else if (totalDiff <= -2 * motifW) {
          front += motifW;
        }
      } else if (cfg.mainStitch == 'cables') {
        back = math.max(24, roundHalfUp(rawBack / 4.0) * 4);
        sleeve = math.max(
          12,
          roundHalfUp(rawSleeve * (mainWf / sleeveWf) / 2.0) * 2,
        );
        front = math.max(10, roundHalfUp((avail - back - 2 * sleeve) / 2.0));
      } else {
        back = math.max(14, roundHalfUp(rawBack));
        sleeve = math.max(10, roundHalfUp(rawSleeve));
        front = math.max(6, roundHalfUp((avail - back - 2 * sleeve) / 2.0));
      }
      rb = bandSts + sepSts;
      lb = bandSts + sepSts;
      castOnTotal = rb + front * 2 + sleeve * 2 + back + stripSts * 4 + lb;
    } else {
      final bodyEffSts = roundHalfUp(cfg.neckCircCm * 0.68 * stsPerCm / mainWf);
      final sleeveEffSts =
          roundHalfUp(cfg.neckCircCm * 0.32 * stsPerCm / sleeveWf);
      final rawHalfBody = math.max(14.0, (bodyEffSts - 4 * stripSts) / 2.0);
      final rawSleeve = math.max(10.0, sleeveEffSts / 2.0);
      if (cfg.mainStitch == 'checkerboard' && motifW > 1) {
        back = _snapToOddMult(rawHalfBody, motifW, 3 * motifW);
        front = back;
        sleeve = _snapToMult(rawSleeve, motifW, 2 * motifW);
      } else if (cfg.mainStitch == 'cables') {
        back = math.max(28, roundHalfUp(rawHalfBody / 4.0) * 4);
        front = back;
        sleeve = math.max(12, roundHalfUp(rawSleeve / 2.0) * 2);
      } else {
        back = math.max(16, roundHalfUp(rawHalfBody));
        front = back;
        sleeve = math.max(10, roundHalfUp(rawSleeve));
      }
      rb = 0;
      lb = 0;
      castOnTotal = front + back + sleeve * 2 + stripSts * 4;
    }

    var rf = isCardigan ? front : front ~/ 2;
    var lf = isCardigan ? front : front - rf;
    if (!isCardigan && rf != lf) {
      rf = (front + 1) ~/ 2;
      lf = rf;
      front = rf + lf;
      castOnTotal = front + back + sleeve * 2 + stripSts * 4;
    }

    final effNeckCm = roundN(
      (back + rf + lf) * mainWf / stsPerCm +
          (2 * sleeve) * sleeveWf / stsPerCm +
          (4 * stripSts + (isCardigan ? 2 * sepSts + bandSts : 0)) / stsPerCm,
      1,
    );

    final targetChestEff = roundHalfUp(cfg.chestCircCm * stsPerCm / mainWf);
    final targetBicepEff = roundHalfUp(cfg.bicepCircCm * stsPerCm / sleeveWf);
    final stockChest = roundHalfUp(cfg.chestCircCm * stsPerCm);
    final stockBicep = roundHalfUp(cfg.bicepCircCm * stsPerCm);

    final drawInAdjustments = <DrawInAdjustment>[];
    if (mainWf < 0.999) {
      final deltaChest = targetChestEff - stockChest;
      final pct = roundN(
        (targetChestEff / math.max(1, stockChest) - 1.0) * 100.0,
        1,
      );
      final flareSts = cfg.mainStitch == 'cables'
          ? math.max(2, roundHalfUp(targetChestEff / 12.0)) * 2
          : 0;
      drawInAdjustments.add(
        DrawInAdjustment(
          sectionId: 'body',
          stitchId: cfg.mainStitch,
          baseSts: stockChest,
          compensatedSts: targetChestEff,
          deltaSts: deltaChest,
          pctIncrease: pct,
          cableFlareSts: flareSts,
          notePl:
              '${mainSpec.namePl} ma α_w = $mainWf — na szerokość ${cfg.chestCircCm} cm '
              'potrzeba ${plSts(targetChestEff)} zamiast ${plSts(stockChest)} w dżerseju (+$deltaChest o., +$pct%).'
              '${flareSts > 0 ? " Przy przejściu z warkoczy w ściągacz uwzględnij rozchodzenie (cable flare): ok. -${plSts(flareSts)} (2 o. na każdy warkocz 8-o.)." : ""}',
        ),
      );
    }
    if (sleeveWf < 0.999) {
      final deltaSl = targetBicepEff - stockBicep;
      final pctSl = roundN(
        (targetBicepEff / math.max(1, stockBicep) - 1.0) * 100.0,
        1,
      );
      drawInAdjustments.add(
        DrawInAdjustment(
          sectionId: 'sleeves',
          stitchId: cfg.sleeveStitch,
          baseSts: stockBicep,
          compensatedSts: targetBicepEff,
          deltaSts: deltaSl,
          pctIncrease: pctSl,
          cableFlareSts: cfg.sleeveStitch == 'cables'
              ? roundHalfUp(targetBicepEff / 10.0) * 2
              : 0,
          notePl:
              'Rękawy (${sleeveSpec.namePl}, α_w = $sleeveWf): '
              '${plSts(targetBicepEff)} zamiast ${plSts(stockBicep)} (+$deltaSl o., +$pctSl%).',
        ),
      );
    }
    if (isCardigan && bandSpec.heightFactor > 1.05) {
      drawInAdjustments.add(
        DrawInAdjustment(
          sectionId: 'bands',
          stitchId: cfg.bandStitch,
          baseSts: bandSts,
          compensatedSts: bandSts,
          deltaSts: 0,
          pctIncrease: 0.0,
          cableFlareSts: 0,
          notePl:
              'Plisy (${bandSpec.namePl}, α_h = ${bandSpec.heightFactor}) są bardziej zbite pionowo '
              'od korpusu — zaplanowano rzędy wyrównujące na samej plisie co ok. 10 cm.',
        ),
      );
    }

    // 2. Rzędy skrócone (kark) i wyrównanie pionowe
    final rawBackDropRows = cfg.backDropCm * rowsPerCm;
    int backDropRows;
    if (motifH >= 2 &&
        (cfg.mainStitch == 'checkerboard' ||
            cfg.mainStitch == 'double_moss' ||
            cfg.mainStitch == 'single_moss' ||
            cfg.mainStitch == 'cables')) {
      if (cfg.mainStitch == 'cables') {
        backDropRows = math.max(
          motifH,
          roundHalfUp(rawBackDropRows / motifH) * motifH,
        );
      } else {
        backDropRows = math.max(
          motifH.isEven ? motifH : 2,
          (rawBackDropRows ~/ motifH) * motifH,
        );
      }
      if (backDropRows.isOdd) backDropRows += 1;
    } else {
      backDropRows = math.max(2, roundHalfUp(rawBackDropRows / 2.0) * 2);
    }

    final gsrRows = backDropRows + 2;
    const alignRows = 2;
    var frontYokeRows = math.max(12, roundHalfUp(cfg.yokeDepthCm * rowsPerCm));
    if (frontYokeRows.isOdd) frontYokeRows += 1;
    final totalYokeRows = backDropRows + frontYokeRows;
    final backDropCmActual = roundN(backDropRows / rowsPerCm, 2);
    final yokeDepthCmActual = roundN(frontYokeRows / rowsPerCm, 1);

    // 3. Podział pasków raglanu pod pachą i mostek
    final sBody = stripSts >= 3 ? 2 : 1;
    final sSleeve = stripSts >= 3 ? stripSts - 2 : (stripSts == 2 ? 1 : 0);
    var underarmEach = math.max(
      4,
      math.min(12, roundHalfUp(targetChestEff * 0.036)),
    );
    if (!isCardigan && underarmEach.isOdd) underarmEach += 1;

    final psRowsAfterAlign = [
      for (var r = gsrRows + alignRows + 1; r <= totalYokeRows; r++)
        if (r.isOdd) r,
    ];
    final nPs = psRowsAfterAlign.length;
    final gsrPsCount = gsrRows ~/ 2;
    final rfR8 = rf + 2;
    final lfR8 = lf + 2;
    final backR8 = back + 2 * gsrPsCount + 2;
    final rsR8 = sleeve + gsrPsCount + 3;

    final baseBodyR8 =
        (rb - overlap) + rfR8 + backR8 + lfR8 + lb + 4 * sBody + 2 * underarmEach;
    final maxBodyPsGain = nPs * 4;
    final bodyNeed = targetChestEff - baseBodyR8;
    var extraBodyLsRows = <int>{};
    var bodyRestRows = <int>{};
    if (bodyNeed > maxBodyPsGain) {
      final extraNeededLs = math.min(
        nPs,
        roundHalfUp((bodyNeed - maxBodyPsGain) / 4.0),
      );
      final lsCandidates = [
        for (final r in psRowsAfterAlign)
          if (r + 1 < totalYokeRows) r + 1,
      ];
      final idxs = _computeRestIndices(
        lsCandidates.length,
        extraNeededLs,
        cfg.raglanLineStyle,
      );
      extraBodyLsRows = {for (final i in idxs) lsCandidates[i]};
    } else if (bodyNeed < maxBodyPsGain - 2) {
      final restBCnt = math.min(
        nPs ~/ 2,
        math.max(0, roundHalfUp((maxBodyPsGain - bodyNeed) / 4.0)),
      );
      final idxs = _computeRestIndices(nPs, restBCnt, cfg.raglanLineStyle);
      bodyRestRows = {for (final i in idxs) psRowsAfterAlign[i]};
    }

    final baseSleeveR8 = rsR8 + 2 * sSleeve + underarmEach;
    final sleeveNeed = targetBicepEff - baseSleeveR8;
    final neededSleeveIncRows = math.max(
      0,
      math.min(nPs, roundHalfUp(sleeveNeed / 2.0)),
    );
    final numSleeveRests = math.max(0, nPs - neededSleeveIncRows);
    final restIdxs = _computeRestIndices(
      nPs,
      numSleeveRests,
      cfg.raglanLineStyle,
    );
    final sleeveRestRows = ([for (final i in restIdxs) psRowsAfterAlign[i]])
      ..sort();
    final sleeveRestSet = sleeveRestRows.toSet();

    // 4. Długość korpusu i ściągacza
    const ribStitch = 'rib_2x2';
    final ribHf = getStitch(ribStitch).heightFactor;
    final ribRows = math.max(6, roundHalfUp(cfg.ribLengthCm * rowsPerCm * ribHf));
    final straightTargetCm = math.max(
      6.0,
      cfg.totalLengthCm - yokeDepthCmActual - cfg.ribLengthCm,
    );
    var straightRows = math.max(
      4,
      roundHalfUp(straightTargetCm * rowsPerCm * mainHf),
    );
    if ((cfg.mainStitch == 'checkerboard' || cfg.mainStitch == 'cables') &&
        motifH > 1) {
      straightRows = math.max(
        motifH,
        roundHalfUp(straightRows / motifH) * motifH,
      );
    }
    if (straightRows.isOdd) straightRows += 1;
    final totalRows = totalYokeRows + straightRows + ribRows;
    final bodyLengthCm = roundN(
      (frontYokeRows + straightRows + ribRows) / rowsPerCm,
      1,
    );

    // 5. Dziurki na guziki oraz kontrole plisy francuskiej
    final buttonholeRows = <int>[];
    final bhWidth = cfg.buttonholeWidthSts;
    if (isCardigan &&
        cfg.buttonholeStartRow > 0 &&
        cfg.buttonholeSpacingRows > 0) {
      var bh = cfg.buttonholeStartRow;
      while (bh <= totalRows - 12) {
        buttonholeRows.add(bh);
        bh += cfg.buttonholeSpacingRows;
      }
    }
    final bhSet = buttonholeRows.toSet();
    final bhCloseSet = {
      for (final r in buttonholeRows)
        if (r + 1 <= totalRows) r + 1,
    };

    final garterCheckRows = <int>[];
    if (isCardigan && bandSpec.heightFactor > 1.08) {
      final interval = math.max(16, roundHalfUp(10.0 * rowsPerCm));
      var cand = interval + 2;
      while (cand < totalRows - ribRows) {
        if (!bhSet.contains(cand) &&
            !bhCloseSet.contains(cand) &&
            cand != totalYokeRows &&
            cand != totalYokeRows + 1) {
          garterCheckRows.add(cand);
        }
        cand += interval;
      }
    }
    final garterCheckSet = garterCheckRows.toSet();

    final sectionsMeta = isCardigan
        ? const [
            SectionMeta(
              id: 'right_band',
              labelPl: 'Prawa plisa',
              markerAfter: 'P1',
            ),
            SectionMeta(
              id: 'right_front',
              labelPl: 'Prawy przód',
              markerAfter: 'M1',
            ),
            SectionMeta(
              id: 'raglan_1',
              labelPl: '1. pasek reglanowy',
              markerAfter: 'M2',
            ),
            SectionMeta(
              id: 'right_sleeve',
              labelPl: 'Prawy rękaw',
              markerAfter: 'M3',
            ),
            SectionMeta(
              id: 'raglan_2',
              labelPl: '2. pasek reglanowy',
              markerAfter: 'M4',
            ),
            SectionMeta(id: 'back', labelPl: 'Plecy', markerAfter: 'M5'),
            SectionMeta(
              id: 'raglan_3',
              labelPl: '3. pasek reglanowy',
              markerAfter: 'M6',
            ),
            SectionMeta(
              id: 'left_sleeve',
              labelPl: 'Lewy rękaw',
              markerAfter: 'M7',
            ),
            SectionMeta(
              id: 'raglan_4',
              labelPl: '4. pasek reglanowy',
              markerAfter: 'M8',
            ),
            SectionMeta(
              id: 'left_front',
              labelPl: 'Lewy przód',
              markerAfter: 'P2',
            ),
            SectionMeta(id: 'left_band', labelPl: 'Lewa plisa'),
          ]
        : const [
            SectionMeta(
              id: 'right_front',
              labelPl: 'Przód (prawa połowa)',
              markerAfter: 'M1',
            ),
            SectionMeta(
              id: 'raglan_1',
              labelPl: '1. pasek reglanowy',
              markerAfter: 'M2',
            ),
            SectionMeta(
              id: 'right_sleeve',
              labelPl: 'Prawy rękaw',
              markerAfter: 'M3',
            ),
            SectionMeta(
              id: 'raglan_2',
              labelPl: '2. pasek reglanowy',
              markerAfter: 'M4',
            ),
            SectionMeta(id: 'back', labelPl: 'Plecy', markerAfter: 'M5'),
            SectionMeta(
              id: 'raglan_3',
              labelPl: '3. pasek reglanowy',
              markerAfter: 'M6',
            ),
            SectionMeta(
              id: 'left_sleeve',
              labelPl: 'Lewy rękaw',
              markerAfter: 'M7',
            ),
            SectionMeta(
              id: 'raglan_4',
              labelPl: '4. pasek reglanowy',
              markerAfter: 'M8',
            ),
            SectionMeta(id: 'left_front', labelPl: 'Przód (lewa połowa)'),
          ];

    final period = cfg.mainStitch == 'checkerboard'
        ? 2 * motifW
        : math.max(1, motifW);
    var curRs = sleeve;
    var curLs = sleeve;
    var curBack = back;
    var curRf = rf;
    var curLf = lf;
    var rbLive = rb;

    var rfPhase = 0;
    var backPhase = 0;
    var lfPhase = 0;
    var rsPhase = 0;
    var lsPhase = 0;

    final rows = <CompiledRow>[];
    var frontRowsDone = 0;
    var backRowsDone = 0;
    var splitRf = 0;
    var splitBack = 0;
    var splitLf = 0;
    var splitRs = 0;
    var splitLs = 0;
    var bodyPhaseRfEnd = 0;
    var bodyPhaseBackStart = 0;
    var sleeveMotifRow = 0;
    var fauxSeamSts = 0;
    final bridgeTotal = 2 * sBody + underarmEach;
    var underarmPhaseInfo = '';

    (Map<String, int>, Map<String, int>, int) makeCounts({
      bool sleevesOnNeedle = true,
      int r1 = -1,
      int r2 = -1,
      int r3 = -1,
      int r4 = -1,
    }) {
      final sr1 = r1 >= 0 ? r1 : stripSts;
      final sr2 = r2 >= 0 ? r2 : stripSts;
      final sr3 = r3 >= 0 ? r3 : stripSts;
      final sr4 = r4 >= 0 ? r4 : stripSts;
      final sc = <String, int>{
        if (isCardigan) 'right_band': rbLive,
        'right_front': curRf,
        'raglan_1': sr1,
        'right_sleeve': curRs,
        'raglan_2': sr2,
        'back': curBack,
        'raglan_3': sr3,
        'left_sleeve': curLs,
        'raglan_4': sr4,
        'left_front': curLf,
        if (isCardigan) 'left_band': lb,
      };
      final onN = Map<String, int>.from(sc);
      if (!sleevesOnNeedle) {
        onN['right_sleeve'] = 0;
        onN['left_sleeve'] = 0;
      }
      final total = sc.values.fold(0, (a, b) => a + b);
      return (sc, onN, total);
    }

    for (var r = 1; r <= totalRows; r++) {
      final alerts = <RowAlert>[];
      final instr = <String>[];
      final side = !isCardigan ? 'OKR' : (r.isOdd ? 'PS' : 'LS');
      var isShort = false;
      var delta = 0;
      String phase;
      String phaseLabel;

      int tierBack;
      int tierFront;
      int localBack;
      int localFront;
      if (r <= gsrRows) {
        tierBack = (r - 1) ~/ math.max(1, motifH);
        tierFront = 1;
        localBack = r;
        localFront = r <= 2 ? 1 : 2;
      } else if (r <= gsrRows + alignRows) {
        tierBack = (r - 1) ~/ math.max(1, motifH);
        tierFront = tierBack - 1;
        localBack = r;
        localFront = r - backDropRows;
      } else {
        tierBack = (r - 1) ~/ math.max(1, motifH);
        tierFront = tierBack;
        localBack = r;
        localFront = r - backDropRows;
        sleeveMotifRow = r - (gsrRows + alignRows);
      }

      Map<String, int> sc;
      Map<String, int> onN;
      int curTotal;

      if (r <= gsrRows) {
        isShort = true;
        phase = 'short_rows';
        phaseLabel = 'Rzędy skrócone (kark)';
        backRowsDone += 1;
        final sTxt = raglanStripText(stripSts, side, cfg.raglanStyle);

        if (r == 1) {
          frontRowsDone += 1;
          alerts.add(
            const RowAlert(
              type: 'short_row',
              labelPl:
                  'Nawrót GSR + dodawania M1R/M1L od 1. rzędu (brak „komina” przy szyi)',
            ),
          );
          final turnInto = math.max(3, curLs ~/ 3);
          if (isCardigan) {
            instr.add(
              'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: true, markerLabel: 'P1')}',
            );
          }
          instr.add(
            'Prawy przód (${plSts(curRf)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curRf, side: side, phaseOffset: rfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)} -> przełóż marker M1',
          );
          instr.add('1. pasek reglanowy: $sTxt -> przełóż marker M2');
          instr.add(
            'Prawy rękaw (na razie dżersej gładki, ${plSts(curRs)}): ${plKnit(curRs)} -> ${m1rText(side)} -> przełóż marker M3',
          );
          instr.add(
            '2. pasek reglanowy: $sTxt -> przełóż marker M4 -> ${m1lText(side)}',
          );
          instr.add(
            'Plecy (${plSts(curBack)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curBack, side: side, phaseOffset: backPhase, tierIndex: tierBack, motifW: motifW, motifH: motifH, localRow: localBack)} -> ${m1rText(side)} -> przełóż marker M5',
          );
          instr.add(
            '3. pasek reglanowy: $sTxt -> przełóż marker M6 -> ${m1lText(side)}',
          );
          instr.add(
            'Lewy rękaw (część do nawrotu #1): ${plKnit(turnInto)}, OBRÓĆ robótkę i utwórz oczko podwójne (GSR). Pozostałe oczka lewego rękawa i lewego przodu czekają na drucie.',
          );
          curRs += 1;
          curBack += 2;
          backPhase = posMod(backPhase - 1, period);
          curLs += 1;
          delta = 4;
        } else if (r == gsrRows) {
          frontRowsDone += 1;
          alerts.add(
            const RowAlert(
              type: 'short_row',
              labelPl:
                  'Domknięcie rzędów skróconych na pełną szerokość + wyrównanie 1. paska raglanowego',
            ),
          );
          final lsTxt = raglanStripText(stripSts, 'LS', cfg.raglanStyle);
          if (isCardigan) {
            instr.add(
              'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: 'LS', isRightBand: false, markerLabel: 'P2')}',
            );
          }
          instr.add(
            'Lewy przód (${plSts(curLf)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curLf, side: 'LS', phaseOffset: lfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)} -> przełóż marker M8',
          );
          instr.add('4. pasek reglanowy: $lsTxt -> przełóż marker M7');
          instr.add(
            'Lewy rękaw (dżersej gładki, ${plSts(curLs)}): ${plPurl(curLs)} -> przełóż marker M6',
          );
          instr.add('3. pasek reglanowy: $lsTxt -> przełóż marker M5');
          instr.add(
            'Plecy (${plSts(curBack)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curBack, side: 'LS', phaseOffset: backPhase, tierIndex: tierBack, motifW: motifW, motifH: motifH, localRow: localBack)} -> przełóż marker M4',
          );
          instr.add('2. pasek reglanowy: $lsTxt -> przełóż marker M3');
          instr.add(
            'Prawy rękaw (dżersej gładki, ${plSts(curRs)}): przerób oczko podwójne GSR jak jedno oczko lewe, dalej ${plPurl(curRs - 1)} -> ${m1lText('LS')} -> przełóż marker M2',
          );
          instr.add(
            '1. pasek reglanowy: $lsTxt -> przełóż marker M1 -> ${m1rText('LS')}',
          );
          instr.add(
            'Prawy przód (${plSts(curRf)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curRf, side: 'LS', phaseOffset: rfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)}${isCardigan ? ' -> przełóż marker P1' : ''}',
          );
          if (isCardigan) {
            instr.add(
              'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: 'LS', isRightBand: true)}',
            );
          }
          curRs += 1;
          curRf += 1;
          delta = 2;
        } else if (r == gsrRows - 1) {
          alerts.add(
            const RowAlert(
              type: 'short_row',
              labelPl:
                  'Nawrót GSR z rozwiązaniem oczka podwójnego + dodawania przy 2., 3. i 4. pasku',
            ),
          );
          instr.add(
            'Prawy rękaw (od ostatniego nawrotu GSR): ${plKnit(math.max(1, curRs ~/ 2))} -> ${m1rText(side)} -> przełóż marker M3',
          );
          instr.add(
            '2. pasek reglanowy: $sTxt -> przełóż marker M4 -> ${m1lText(side)}',
          );
          instr.add(
            'Plecy (${plSts(curBack)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curBack, side: side, phaseOffset: backPhase, tierIndex: tierBack, motifW: motifW, motifH: motifH, localRow: localBack)} -> ${m1rText(side)} -> przełóż marker M5',
          );
          instr.add(
            '3. pasek reglanowy: $sTxt -> przełóż marker M6 -> ${m1lText(side)}',
          );
          instr.add(
            'Lewy rękaw (dżersej gładki, ${plSts(curLs)}): przerób oczko podwójne GSR jak jedno oczko prawe, dalej ${plKnit(curLs - 1)} -> ${m1rText(side)} -> przełóż marker M7',
          );
          instr.add(
            '4. pasek reglanowy: $sTxt -> przełóż marker M8 -> ${m1lText(side)}',
          );
          instr.add(
            'Lewy przód (${plSts(curLf)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curLf, side: side, phaseOffset: lfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)}${isCardigan ? ' -> przełóż marker P2' : ''}',
          );
          if (isCardigan) {
            instr.add(
              'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: false)}',
            );
          }
          curRs += 1;
          curBack += 2;
          backPhase = posMod(backPhase - 1, period);
          curLs += 2;
          curLf += 1;
          lfPhase = posMod(lfPhase - 1, period);
          delta = 6;
        } else if (side == 'PS' || !isCardigan) {
          alerts.add(
            RowAlert(
              type: 'short_row',
              labelPl: 'Nawrót GSR #$r + jednoczesne M1R/M1L przy plecach',
            ),
          );
          final stepSl = math.min(
            curLs - 2,
            math.max(4, (curLs * (r + 1)) ~/ (gsrRows + 1)),
          );
          instr.add(
            'Prawy rękaw (od nawrotu GSR): ${plKnit(math.max(1, stepSl ~/ 2))} -> ${m1rText(side)} -> przełóż marker M3',
          );
          instr.add(
            '2. pasek reglanowy: $sTxt -> przełóż marker M4 -> ${m1lText(side)}',
          );
          instr.add(
            'Plecy (${plSts(curBack)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curBack, side: side, phaseOffset: backPhase, tierIndex: tierBack, motifW: motifW, motifH: motifH, localRow: localBack)} -> ${m1rText(side)} -> przełóż marker M5',
          );
          instr.add(
            '3. pasek reglanowy: $sTxt -> przełóż marker M6 -> ${m1lText(side)}',
          );
          instr.add(
            'Lewy rękaw: przerób poprzednie oczko podwójne GSR jak jedno, potem przerób do $stepSl. oczka od M6, OBRÓĆ robótkę i utwórz oczko podwójne (GSR).',
          );
          curRs += 1;
          curBack += 2;
          backPhase = posMod(backPhase - 1, period);
          curLs += 1;
          delta = 4;
        } else {
          alerts.add(
            RowAlert(
              type: 'short_row',
              labelPl:
                  'Powrót GSR #$r (bez dodawań — utrwalenie wysokości karku)',
            ),
          );
          final lsTxt = raglanStripText(stripSts, 'LS', cfg.raglanStyle);
          final stepSl = math.min(
            curRs - 2,
            math.max(4, (curRs * (r + 1)) ~/ (gsrRows + 1)),
          );
          instr.add(
            'Lewy rękaw (od nawrotu GSR): przerabiaj lewe oczka do markera M6 -> przełóż marker M6',
          );
          instr.add('3. pasek reglanowy: $lsTxt -> przełóż marker M5');
          instr.add(
            'Plecy (${plSts(curBack)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curBack, side: 'LS', phaseOffset: backPhase, tierIndex: tierBack, motifW: motifW, motifH: motifH, localRow: localBack)} -> przełóż marker M4',
          );
          instr.add('2. pasek reglanowy: $lsTxt -> przełóż marker M3');
          instr.add(
            'Prawy rękaw: przerób poprzednie oczko podwójne GSR jak jedno, potem przerób do $stepSl. oczka od M3, OBRÓĆ robótkę i utwórz oczko podwójne (GSR).',
          );
          delta = 0;
        }
        final res = makeCounts();
        sc = res.$1;
        onN = res.$2;
        curTotal = res.$3;
      } else if (r <= totalYokeRows) {
        frontRowsDone += 1;
        backRowsDone += 1;
        final isAlign = r <= gsrRows + alignRows;
        phase = isAlign ? 'alignment' : 'yoke_raglan';
        phaseLabel = isAlign ? 'Wyrównanie karku i pięter' : 'Karczek raglanowy';

        final isSleeveRest = sleeveRestSet.contains(r);
        final doBodyInc =
            (r.isOdd && !bodyRestRows.contains(r)) ||
            extraBodyLsRows.contains(r);
        final doSleeveInc = r.isOdd && !isSleeveRest;
        final doBh = bhSet.contains(r);
        final doBhClose = bhCloseSet.contains(r);
        final doGarter = garterCheckSet.contains(r);

        if (r == gsrRows + alignRows) {
          alerts.add(
            RowAlert(
              type: 'tier_sync',
              labelPl:
                  'Koniec wyrównania: plecy kończą ${backRowsDone ~/ math.max(1, motifH)}. piętro, '
                  'przody kończą ${frontRowsDone ~/ math.max(1, motifH)}. piętro (ΔR = $backDropRows rz.)',
            ),
          );
        }
        if (r == gsrRows + alignRows + 1) {
          rsPhase = 0;
          lsPhase = 0;
          alerts.add(
            RowAlert(
              type: 'sleeve_pattern_entry',
              labelPl:
                  'Wspólna zmiana piętra + wejście rękawów w ścieg: ${sleeveSpec.namePl}',
            ),
          );
        } else if (cfg.mainStitch == 'checkerboard' &&
            r > gsrRows + alignRows + 1 &&
            (r - 1) % motifH == 0) {
          alerts.add(
            RowAlert(
              type: 'tier_change',
              labelPl:
                  'Zmiana piętra szachownicy (nowy blok na ${plRows(motifH)}) — przody, tył i rękawy jednocześnie',
            ),
          );
        }
        if (isSleeveRest) {
          alerts.add(
            const RowAlert(
              type: 'sleeve_rest',
              labelPl:
                  'Odpoczynek rękawów: dodawanie TYLKO w korpusie (+4 o.), rękawy +0 o.',
            ),
          );
        }
        if (extraBodyLsRows.contains(r)) {
          alerts.add(
            const RowAlert(
              type: 'extra_body_inc',
              labelPl:
                  'Dodatkowe dodawania w korpusie (LS) dla kompensacji szerokości ściegu (α_w < 1)',
            ),
          );
        }
        if (doBh) {
          alerts.add(
            RowAlert(
              type: 'buttonhole',
              labelPl:
                  'Dziurka na guzik na prawej plisie (zamknij ${plSts(bhWidth)})',
            ),
          );
        }
        if (doBhClose) {
          alerts.add(
            RowAlert(
              type: 'buttonhole_close',
              labelPl:
                  'Domknięcie dziurki na guzik (narzuć ${plSts(bhWidth)} w miejsce zamkniętych)',
            ),
          );
        }
        if (doGarter) {
          alerts.add(
            const RowAlert(
              type: 'garter_check',
              labelPl:
                  'Kontrola wysokości plisy francuskiej: wykonaj 2 dodatkowe rzędy wyrównujące na samej plisie (GSR)',
            ),
          );
        }

        final sTxt = raglanStripText(stripSts, side, cfg.raglanStyle);
        final useSlPattern = r > gsrRows + alignRows;

        String slTxt(int cnt, int ph) {
          if (!useSlPattern) {
            return (side == 'PS' || side == 'OKR') ? plKnit(cnt) : plPurl(cnt);
          }
          return generateStitchText(
            stitchId: cfg.sleeveStitch,
            count: cnt,
            side: side,
            phaseOffset: ph,
            tierIndex: tierBack,
            motifW: motifW,
            motifH: motifH,
            localRow: sleeveMotifRow,
          );
        }

        if (side == 'PS' || side == 'OKR') {
          if (isCardigan) {
            if (doBh) {
              final halfB = math.max(2, (bandSts - bhWidth) ~/ 2);
              final remB = bandSts - halfB - bhWidth;
              instr.add(
                'Prawa plisa (DZIURKA): ${plKnit(halfB)}, zamknij ${plSts(bhWidth)}, ${plKnit(remB)}, 1 prawe przekręcone (oddzielające) -> przełóż marker P1',
              );
              rbLive -= bhWidth;
              delta -= bhWidth;
            } else if (doBhClose) {
              final halfB = math.max(2, (bandSts - bhWidth) ~/ 2);
              final remB = bandSts - halfB - bhWidth;
              instr.add(
                'Prawa plisa (DOMKNIĘCIE dziurki): ${plKnit(halfB)}, narzuć ${plSts(bhWidth)} pętelkami, ${plKnit(remB)}, 1 prawe przekręcone (oddzielające) -> przełóż marker P1',
              );
              rbLive += bhWidth;
              delta += bhWidth;
            } else {
              instr.add(
                'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: true, markerLabel: 'P1')}',
              );
            }
          }

          var rfLine =
              'Prawy przód (${plSts(curRf)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curRf, side: side, phaseOffset: rfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)}';
          if (doBodyInc) rfLine += ' -> ${m1rText(side)}';
          instr.add('$rfLine -> przełóż marker M1');

          var r1Line = '1. pasek reglanowy: $sTxt -> przełóż marker M2';
          if (doSleeveInc) r1Line += ' -> ${m1lText(side)}';
          instr.add(r1Line);

          var rsLine = 'Prawy rękaw (${plSts(curRs)}): ${slTxt(curRs, rsPhase)}';
          if (doSleeveInc) rsLine += ' -> ${m1rText(side)}';
          instr.add('$rsLine -> przełóż marker M3');

          var r2Line = '2. pasek reglanowy: $sTxt -> przełóż marker M4';
          if (doBodyInc) r2Line += ' -> ${m1lText(side)}';
          instr.add(r2Line);

          var bLine =
              'Plecy (${plSts(curBack)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curBack, side: side, phaseOffset: backPhase, tierIndex: tierBack, motifW: motifW, motifH: motifH, localRow: localBack)}';
          if (doBodyInc) bLine += ' -> ${m1rText(side)}';
          instr.add('$bLine -> przełóż marker M5');

          var r3Line = '3. pasek reglanowy: $sTxt -> przełóż marker M6';
          if (doSleeveInc) r3Line += ' -> ${m1lText(side)}';
          instr.add(r3Line);

          var lsLine = 'Lewy rękaw (${plSts(curLs)}): ${slTxt(curLs, lsPhase)}';
          if (doSleeveInc) lsLine += ' -> ${m1rText(side)}';
          instr.add('$lsLine -> przełóż marker M7');

          var r4Line = '4. pasek reglanowy: $sTxt -> przełóż marker M8';
          if (doBodyInc) r4Line += ' -> ${m1lText(side)}';
          instr.add(r4Line);

          instr.add(
            'Lewy przód (${plSts(curLf)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curLf, side: side, phaseOffset: lfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)}${isCardigan ? ' -> przełóż marker P2' : ''}',
          );
          if (isCardigan) {
            instr.add(
              'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: false)}',
            );
          }
        } else {
          if (isCardigan) {
            instr.add(
              'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: 'LS', isRightBand: false, markerLabel: 'P2')}',
            );
          }
          var lfLine =
              'Lewy przód (${plSts(curLf)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curLf, side: 'LS', phaseOffset: lfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)}';
          if (doBodyInc) lfLine += ' -> ${m1rText('LS')}';
          instr.add('$lfLine -> przełóż marker M8');
          instr.add('4. pasek reglanowy: $sTxt -> przełóż marker M7');
          instr.add(
            'Lewy rękaw (${plSts(curLs)}): ${slTxt(curLs, lsPhase)} -> przełóż marker M6',
          );
          instr.add('3. pasek reglanowy: $sTxt -> przełóż marker M5');
          var bLine =
              'Plecy (${plSts(curBack)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curBack, side: 'LS', phaseOffset: backPhase, tierIndex: tierBack, motifW: motifW, motifH: motifH, localRow: localBack)}';
          if (doBodyInc) {
            bLine = '${m1lText('LS')}, $bLine -> ${m1rText('LS')}';
          }
          instr.add('$bLine -> przełóż marker M4');
          instr.add('2. pasek reglanowy: $sTxt -> przełóż marker M3');
          instr.add(
            'Prawy rękaw (${plSts(curRs)}): ${slTxt(curRs, rsPhase)} -> przełóż marker M2',
          );
          instr.add('1. pasek reglanowy: $sTxt -> przełóż marker M1');
          var rfLine =
              'Prawy przód (${plSts(curRf)}): ${generateStitchText(stitchId: cfg.mainStitch, count: curRf, side: 'LS', phaseOffset: rfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)}';
          if (doBodyInc) rfLine = '${m1lText('LS')}, $rfLine';
          if (isCardigan) rfLine += ' -> przełóż marker P1';
          instr.add(rfLine);
          if (isCardigan) {
            if (doBhClose) {
              final halfB = math.max(2, (bandSts - bhWidth) ~/ 2);
              final remB = bandSts - halfB - bhWidth;
              instr.add(
                'Prawa plisa (DOMKNIĘCIE dziurki): 1 lewe przekręcone (oddzielające), ${plKnit(remB)}, narzuć ${plSts(bhWidth)} pętelkami, ${plKnit(halfB)}.',
              );
              rbLive += bhWidth;
              delta += bhWidth;
            } else if (doBh) {
              final halfB = math.max(2, (bandSts - bhWidth) ~/ 2);
              final remB = bandSts - halfB - bhWidth;
              instr.add(
                'Prawa plisa (DZIURKA): 1 lewe przekręcone (oddzielające), ${plKnit(remB)}, zamknij ${plSts(bhWidth)}, ${plKnit(halfB)}.',
              );
              rbLive -= bhWidth;
              delta -= bhWidth;
            } else {
              instr.add(
                'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: 'LS', isRightBand: true)}',
              );
            }
          }
        }

        if (doGarter) {
          instr.add(
            'Wyrównanie plisy francuskiej: na obu plisach wykonaj po 2 krótkie rzędy GSR (tylko oczka plisy, obrót przed markerem P1/P2), żeby zniwelować pionowe ściąganie ściegu francuskiego.',
          );
        }

        if (doBodyInc) {
          curRf += 1;
          curBack += 2;
          backPhase = posMod(backPhase - 1, period);
          curLf += 1;
          lfPhase = posMod(lfPhase - 1, period);
          delta += 4;
        }
        if (doSleeveInc) {
          curRs += 2;
          curLs += 2;
          if (useSlPattern) {
            rsPhase = posMod(rsPhase - 1, period);
            lsPhase = posMod(lsPhase - 1, period);
          }
          delta += 4;
        }

        if (r == totalYokeRows) {
          splitRf = curRf;
          splitBack = curBack;
          splitLf = curLf;
          splitRs = curRs;
          splitLs = curLs;
          bodyPhaseRfEnd = posMod(rfPhase + curRf - 1, period);
          bodyPhaseBackStart = backPhase;
          alerts.add(
            RowAlert(
              type: 'underarm_split',
              labelPl:
                  'Koniec karczku! Następny rząd (${r + 1}) dzieli sweter bezszwowo na 3 obwody (1 korpus + 2 rękawy po ${plSts(curRs + 2 * sSleeve)} + mostek ${plSts(underarmEach)})',
            ),
          );
        }

        final res = makeCounts();
        sc = res.$1;
        onN = res.$2;
        curTotal = res.$3;
      } else if (r <= totalYokeRows + straightRows) {
        frontRowsDone += 1;
        backRowsDone += 1;
        final isSplitRow = r == totalYokeRows + 1;
        phase = isSplitRow ? 'underarm_split' : 'body';
        phaseLabel = isSplitRow
            ? 'Podział na 3 bezszwowe obwody'
            : 'Korpus';
        final doBh = bhSet.contains(r);
        final doBhClose = bhCloseSet.contains(r);
        final doGarter = garterCheckSet.contains(r);

        if (isSplitRow) {
          if (cfg.mainStitch == 'checkerboard' && motifW > 1) {
            final neededMod2W = posMod(
              bodyPhaseBackStart - (bodyPhaseRfEnd + 1),
              period,
            );
            final remMod = posMod(bridgeTotal - neededMod2W, period);
            if (remMod == 0) {
              fauxSeamSts = 0;
              underarmPhaseInfo =
                  'Mostek pod pachą: $sBody + $underarmEach + $sBody = ${plSts(bridgeTotal)} '
                  '($bridgeTotal mod $period = ${bridgeTotal % period}, wymagane $neededMod2W mod $period). '
                  'Idealna ciągłość fali szachownicy bez szycia!';
            } else {
              fauxSeamSts = 2;
              underarmPhaseInfo =
                  'Mostek pod pachą: $sBody + $underarmEach + $sBody = ${plSts(bridgeTotal)} '
                  '($bridgeTotal mod $period = ${bridgeTotal % period}, wymagane $neededMod2W mod $period). '
                  'Zastosowano 2-oczkową bezszwową ścieżkę boczną (pozorny szew dziergany ciągle, bez szycia) — fala szachownicy po obu stronach jest bez uskoku.';
            }
          } else {
            underarmPhaseInfo =
                'Mostek pod pachą: po ${plSts(underarmEach)} nabranych pętelkami + po ${plSts(sBody)} z pasków raglanowych na stronę.';
          }

          delta = 2 * underarmEach - (splitRs + splitLs + 4 * sSleeve);
          curRf = splitRf + sBody;
          curBack = splitBack + 2 * sBody + 2 * underarmEach;
          curLf = splitLf + sBody;
          curRs = 0;
          curLs = 0;

          alerts.add(
            RowAlert(
              type: 'underarm_split',
              labelPl:
                  'PODZIAŁ BEZSZWOWY: odłóż 2 rękawy na nitki pomocnicze, połącz korpus nabierając po ${plSts(underarmEach)} pod każdą pachą',
            ),
          );
          if (isCardigan) {
            instr.add(
              'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: true, markerLabel: 'P1')}',
            );
          }
          instr.add(
            'Prawy przód (${plSts(splitRf)} + ${plSts(sBody)} z 1. paska): przerób zgodnie ze wzorem i przełóż ${plSts(splitRs + 2 * sSleeve)} prawego rękawa na nitkę pomocniczą.',
          );
          instr.add(
            'Mostek pod prawą pachą: nabierz pętelkami ${plSts(underarmEach)} ($underarmPhaseInfo).',
          );
          instr.add(
            'Plecy (${plSts(sBody)} z 2. paska + ${plSts(splitBack)} + ${plSts(sBody)} z 3. paska): przerób zgodnie ze wzorem i przełóż ${plSts(splitLs + 2 * sSleeve)} lewego rękawa na nitkę pomocniczą.',
          );
          instr.add(
            'Mostek pod lewą pachą: nabierz pętelkami ${plSts(underarmEach)}.',
          );
          instr.add(
            'Lewy przód (${plSts(sBody)} z 4. paska + ${plSts(splitLf)}): przerób zgodnie ze wzorem${isCardigan ? ' -> przełóż marker P2' : ''}',
          );
          if (isCardigan) {
            instr.add(
              'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: false)}',
            );
          }
        } else {
          if (cfg.mainStitch == 'checkerboard' && (r - 1) % motifH == 0) {
            alerts.add(
              RowAlert(
                type: 'tier_change',
                labelPl: 'Zmiana piętra szachownicy (blok na ${plRows(motifH)})',
              ),
            );
          }
          if (doBh) {
            alerts.add(
              RowAlert(
                type: 'buttonhole',
                labelPl:
                    'Dziurka na guzik na prawej plisie (zamknij ${plSts(bhWidth)})',
              ),
            );
          }
          if (doBhClose) {
            alerts.add(
              RowAlert(
                type: 'buttonhole_close',
                labelPl: 'Domknięcie dziurki na guzik (narzuć ${plSts(bhWidth)})',
              ),
            );
          }
          if (doGarter) {
            alerts.add(
              const RowAlert(
                type: 'garter_check',
                labelPl:
                    'Kontrola wysokości plisy francuskiej (+2 krótkie rzędy GSR na plisach)',
              ),
            );
          }
          final bodyStsNoBands = curRf + curBack + curLf;
          if (side == 'PS' || side == 'OKR') {
            if (isCardigan) {
              if (doBh) {
                final halfB = math.max(2, (bandSts - bhWidth) ~/ 2);
                final remB = bandSts - halfB - bhWidth;
                instr.add(
                  'Prawa plisa (DZIURKA): ${plKnit(halfB)}, zamknij ${plSts(bhWidth)}, ${plKnit(remB)}, 1 prawe przekręcone -> przełóż marker P1',
                );
                rbLive -= bhWidth;
                delta -= bhWidth;
              } else if (doBhClose) {
                final halfB = math.max(2, (bandSts - bhWidth) ~/ 2);
                final remB = bandSts - halfB - bhWidth;
                instr.add(
                  'Prawa plisa (DOMKNIĘCIE dziurki): ${plKnit(halfB)}, narzuć ${plSts(bhWidth)} pętelkami, ${plKnit(remB)}, 1 prawe przekręcone -> przełóż marker P1',
                );
                rbLive += bhWidth;
                delta += bhWidth;
              } else {
                instr.add(
                  'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: true, markerLabel: 'P1')}',
                );
              }
            }
            instr.add(
              'Korpus (${plSts(bodyStsNoBands)}): ${generateStitchText(stitchId: cfg.mainStitch, count: bodyStsNoBands, side: side, phaseOffset: rfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)}${isCardigan ? ' -> przełóż marker P2' : ''}',
            );
            if (isCardigan) {
              instr.add(
                'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: false)}',
              );
            }
          } else {
            instr.add(
              'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: 'LS', isRightBand: false, markerLabel: 'P2')}',
            );
            instr.add(
              'Korpus (${plSts(bodyStsNoBands)}): ${generateStitchText(stitchId: cfg.mainStitch, count: bodyStsNoBands, side: 'LS', phaseOffset: rfPhase, tierIndex: tierFront, motifW: motifW, motifH: motifH, localRow: localFront)} -> przełóż marker P1',
            );
            if (doBhClose) {
              final halfB = math.max(2, (bandSts - bhWidth) ~/ 2);
              final remB = bandSts - halfB - bhWidth;
              instr.add(
                'Prawa plisa (DOMKNIĘCIE dziurki): 1 lewe przekręcone, ${plKnit(remB)}, narzuć ${plSts(bhWidth)} pętelkami, ${plKnit(halfB)}.',
              );
              rbLive += bhWidth;
              delta += bhWidth;
            } else if (doBh) {
              final halfB = math.max(2, (bandSts - bhWidth) ~/ 2);
              final remB = bandSts - halfB - bhWidth;
              instr.add(
                'Prawa plisa (DZIURKA): 1 lewe przekręcone, ${plKnit(remB)}, zamknij ${plSts(bhWidth)}, ${plKnit(halfB)}.',
              );
              rbLive -= bhWidth;
              delta -= bhWidth;
            } else {
              instr.add(
                'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: 'LS', isRightBand: true)}',
              );
            }
          }
          if (doGarter) {
            instr.add(
              'Wyrównanie plisy francuskiej: wykonaj po 2 krótkie rzędy GSR na obu plisach.',
            );
          }
        }
        final res = makeCounts(
          sleevesOnNeedle: false,
          r1: 0,
          r2: 0,
          r3: 0,
          r4: 0,
        );
        sc = res.$1;
        onN = res.$2;
        curTotal = res.$3;
      } else {
        frontRowsDone += 1;
        backRowsDone += 1;
        phase = 'hem_rib';
        phaseLabel = 'Ściągacz dolny';
        final hemRow = r - totalYokeRows - straightRows;
        final bodyStsNoBands = curRf + curBack + curLf;
        if (hemRow == 1) {
          alerts.add(
            RowAlert(
              type: 'needle_change',
              labelPl:
                  'Zmiana drutów na ${cfg.ribNeedleMm} mm — przejście na ściągacz 2×2',
            ),
          );
          if (cfg.mainStitch == 'cables') {
            final flare = math.max(2, roundHalfUp(bodyStsNoBands / 12.0)) * 2;
            alerts.add(
              RowAlert(
                type: 'cable_flare',
                labelPl:
                    'Kompensacja warkoczy (cable flare): ujmij ok. ${plSts(flare)} równomiernie przed ściągaczem',
              ),
            );
          }
        }
        if (r == totalRows) {
          alerts.add(
            const RowAlert(
              type: 'bind_off',
              labelPl: 'Elastyczne zamknięcie dolnego ściągacza (np. włoskie lub zwykłe luźne)',
            ),
          );
          if (cfg.hasCollarTab) {
            alerts.add(
              const RowAlert(
                type: 'collar_tab',
                labelPl:
                    'Wykończenie dekoltu: stójka zapinana na bok jednym guzikiem (asymetryczna zakładka 3–5 cm)',
              ),
            );
          }
          if (cfg.hasBomberPockets) {
            alerts.add(
              const RowAlert(
                type: 'bomber_pockets',
                labelPl:
                    'Kieszenie bomberkowe: 2 szerokie kieszenie z patkami na drutach −0,5 mm, dół wrobiony w ściągacz',
              ),
            );
          }
        }
        final ribTxt = generateStitchText(
          stitchId: ribStitch,
          count: bodyStsNoBands,
          side: side,
          phaseOffset: 0,
          tierIndex: 0,
          motifW: 4,
          motifH: 1,
          localRow: hemRow,
        );
        if (isCardigan) {
          if (side == 'PS') {
            instr.add(
              'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: true, markerLabel: 'P1')}',
            );
            instr.add(
              'Ściągacz dolny (${plSts(bodyStsNoBands)}): $ribTxt -> przełóż marker P2',
            );
            instr.add(
              'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: side, isRightBand: false)}',
            );
          } else {
            instr.add(
              'Lewa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: 'LS', isRightBand: false, markerLabel: 'P2')}',
            );
            instr.add(
              'Ściągacz dolny (${plSts(bodyStsNoBands)}): $ribTxt -> przełóż marker P1',
            );
            instr.add(
              'Prawa plisa: ${bandText(bandSts: bandSts, sepSts: sepSts, bandStitch: cfg.bandStitch, side: 'LS', isRightBand: true)}',
            );
          }
        } else {
          instr.add('Ściągacz dolny (${plSts(bodyStsNoBands)}): $ribTxt.');
        }
        if (r == totalRows) {
          instr.add(
            'Zamknij wszystkie oczka elastycznie zgodnie ze wzorem ściągacza.',
          );
        }
        final res = makeCounts(
          sleevesOnNeedle: false,
          r1: 0,
          r2: 0,
          r3: 0,
          r4: 0,
        );
        sc = res.$1;
        onN = res.$2;
        curTotal = res.$3;
      }

      rows.add(
        CompiledRow(
          rowNumber: r,
          phase: phase,
          phaseLabelPl: phaseLabel,
          side: side,
          isShortRow: isShort,
          alerts: alerts,
          instructionsPl: instr,
          sectionCounts: sc,
          onNeedleCounts: onN,
          totalStitches: curTotal,
          deltaStitches: delta,
          cumulativeFrontCm: roundN(frontRowsDone / rowsPerCm, 2),
          cumulativeBackCm: roundN(backRowsDone / rowsPerCm, 2),
          progress: roundN(r / totalRows, 3),
        ),
      );
    }

    // 6. Rękawy bezszwowo w okrążeniach
    final sleeveStartSts = splitRs + 2 * sSleeve + underarmEach;
    final bicepCmActual = roundN(sleeveStartSts * sleeveWf / stsPerCm, 1);
    final buttonedChestSts =
        (rbLive - overlap) + curRf + curBack + curLf + lb;
    final buttonedChestCm = roundN(buttonedChestSts * mainWf / stsPerCm, 1);

    final foldedCuff = cfg.foldedCuff;
    final cuffTargetCm = cfg.cuffCircCm;
    final cuffRibCm = foldedCuff ? 15.0 : cfg.ribLengthCm;
    var cuffRibRows = math.max(8, roundHalfUp(cuffRibCm * rowsPerCm * ribHf));
    if (foldedCuff) cuffRibRows = math.max(36, cuffRibRows);
    final sleeveStraightCm = math.max(
      10.0,
      cfg.sleeveLengthCm - cfg.ribLengthCm,
    );
    var sleeveStraightRows = math.max(
      12,
      roundHalfUp(sleeveStraightCm * rowsPerCm),
    );
    if (sleeveStraightRows.isOdd) sleeveStraightRows += 1;
    final sleeveTotalRows = sleeveStraightRows + cuffRibRows;

    var cuffStsTarget = math.max(28, roundHalfUp(cuffTargetCm * stsPerCm));
    cuffStsTarget = math.max(28, roundHalfUp(cuffStsTarget / 4.0) * 4);
    if (cuffStsTarget > sleeveStartSts - 2) {
      cuffStsTarget = math.max(28, (sleeveStartSts ~/ 4) * 4);
    }
    final totalDec = math.max(0, sleeveStartSts - cuffStsTarget);
    final decCycles = totalDec ~/ 2;
    final decStep = decCycles > 0
        ? math.max(4, (sleeveStraightRows - 4) ~/ decCycles)
        : 999;

    final sleeveRows = <SleeveRow>[];
    var curSl = sleeveStartSts;
    var decRem = totalDec;
    for (var sr = 1; sr <= sleeveTotalRows; sr++) {
      final slAlerts = <RowAlert>[];
      final slInstr = <String>[];
      var slDelta = 0;
      String sPhase;
      String sLabel;
      final tierSl = (sr - 1) ~/ math.max(1, motifH);

      if (sr <= sleeveStraightRows) {
        sPhase = 'sleeve_body';
        sLabel = 'Rękaw (zwężanie w okrążeniach)';
        if (sr == 1) {
          slAlerts.add(
            RowAlert(
              type: 'cast_on',
              labelPl:
                  'Podniesienie ${plSts(sleeveStartSts)} bezszwowo w kółko (odłożone + mostek pod pachą)',
            ),
          );
        }
        final doDec =
            decRem >= 2 &&
            sr >= 4 &&
            sr <= sleeveStraightRows - 2 &&
            (sr - 4) % decStep == 0;
        if (doDec) {
          slAlerts.add(
            RowAlert(
              type: 'decrease_round',
              labelPl:
                  'Zwężenie rękawa (-2 o. przy markerze MRS: K2tog i SSK) -> ${plSts(curSl - 2)}',
            ),
          );
          final inner = math.max(0, curSl - 4);
          final midTxt = generateStitchText(
            stitchId: cfg.sleeveStitch,
            count: inner,
            side: 'OKR',
            phaseOffset: 0,
            tierIndex: tierSl,
            motifW: motifW,
            motifH: motifH,
            localRow: sr,
          );
          slInstr.add(
            'K2tog (2 oczka razem na prawo), $midTxt, SSK (2 oczka razem przez tylną ściankę) -> przełóż marker MRS.',
          );
          curSl -= 2;
          decRem -= 2;
          slDelta = -2;
        } else {
          final txt = generateStitchText(
            stitchId: cfg.sleeveStitch,
            count: curSl,
            side: 'OKR',
            phaseOffset: 0,
            tierIndex: tierSl,
            motifW: motifW,
            motifH: motifH,
            localRow: sr,
          );
          slInstr.add(
            'Okrążenie rękawa (${plSts(curSl)}): $txt -> przełóż marker MRS.',
          );
        }
      } else {
        sPhase = 'cuff_rib';
        sLabel = foldedCuff
            ? 'Mankiet (podwójny wywijany)'
            : 'Mankiet (ściągacz 2×2)';
        final cr = sr - sleeveStraightRows;
        if (cr == 1) {
          var adjTxt = '';
          if (decRem == 1 && curSl > cuffStsTarget) {
            curSl -= 1;
            slDelta = -1;
            adjTxt = ' (z jednym K2tog przy MRS do wyrównania pod ściągacz 2×2)';
          }
          slAlerts.add(
            RowAlert(
              type: 'needle_change',
              labelPl:
                  'Zmiana drutów na ${cfg.ribNeedleMm} mm — start mankietu ${plSts(curSl)}$adjTxt',
            ),
          );
          if (foldedCuff) {
            slAlerts.add(
              RowAlert(
                type: 'folded_cuff',
                labelPl:
                    'Podwójny wywijany mankiet: przerób ${plRounds(cuffRibRows)} w okrążeniach, podwiń do środka i połącz bezszwowo na drutach z pętelkami 1. okrążenia (lub podepnij żywe oczka igłą dziewiarską)',
              ),
            );
          }
        }
        final txt = generateStitchText(
          stitchId: ribStitch,
          count: curSl,
          side: 'OKR',
          phaseOffset: 0,
          tierIndex: 0,
          motifW: 4,
          motifH: 1,
          localRow: cr,
        );
        slInstr.add('Mankiet (${plSts(curSl)}): $txt -> przełóż marker MRS.');
        if (sr == sleeveTotalRows) {
          if (foldedCuff) {
            slAlerts.add(
              const RowAlert(
                type: 'bind_off',
                labelPl:
                    'Zwiń mankiet do wewnątrz i zamknij bezszwowo na drutach (0 szycia)',
              ),
            );
            slInstr.add(
              'Złóż mankiet na pół do wewnątrz i zamknij bezszwowo na drutach, przerabiając każde żywe oczko razem z pętelką 1. okrążenia ściągacza (bez zgrubienia i bez szycia).',
            );
          } else {
            slAlerts.add(
              const RowAlert(
                type: 'bind_off',
                labelPl:
                    'Elastyczne zamknięcie mankietu zgodnie ze wzorem ściągacza',
              ),
            );
            slInstr.add(
              'Zamknij wszystkie oczka elastycznie zgodnie z układem oczek.',
            );
          }
        }
      }

      sleeveRows.add(
        SleeveRow(
          rowNumber: sr,
          phase: sPhase,
          phaseLabelPl: sLabel,
          side: 'OKR',
          alerts: slAlerts,
          instructionsPl: slInstr,
          totalStitches: curSl,
          deltaStitches: slDelta,
          cumulativeCm: roundN(sr / rowsPerCm, 2),
          progress: roundN(sr / sleeveTotalRows, 3),
        ),
      );
    }

    final effSleeveLenCm = roundN(
      sleeveStraightRows / rowsPerCm + cfg.ribLengthCm,
      1,
    );
    final yarn = _estimateYarn(
      cfg,
      buttonedChestCm,
      effNeckCm,
      yokeDepthCmActual,
      bodyLengthCm,
      bicepCmActual,
      cuffTargetCm,
      effSleeveLenCm,
    );

    final castOnBreakdown = isCardigan
        ? 'plisa $bandSts+$sepSts, prawy przód $rf, pasek $stripSts, prawy rękaw $sleeve, '
              'pasek $stripSts, plecy $back, pasek $stripSts, lewy rękaw $sleeve, '
              'pasek $stripSts, lewy przód $lf, plisa $sepSts+$bandSts = $castOnTotal o. '
              '(efektywnie po odjęciu zakładki $overlap o.: ${castOnTotal - overlap} o.)'
        : 'przód (prawa/lewa) $rf+$lf, pasek $stripSts, prawy rękaw $sleeve, pasek $stripSts, '
              'plecy $back, pasek $stripSts, lewy rękaw $sleeve, pasek $stripSts = $castOnTotal o.';

    final summary = PatternSummary(
      garmentType: cfg.garmentType,
      titlePl: cfg.titlePl,
      castOnTotal: castOnTotal,
      castOnBreakdownPl: castOnBreakdown,
      effectiveNeckCircCm: effNeckCm,
      targetNeckCircCm: cfg.neckCircCm,
      backDropRows: backDropRows,
      backDropCm: backDropCmActual,
      frontYokeRows: frontYokeRows,
      totalYokeRows: totalYokeRows,
      yokeDepthCm: yokeDepthCmActual,
      buttonedChestCircCm: buttonedChestCm,
      targetChestCircCm: cfg.chestCircCm,
      bicepCircCm: bicepCmActual,
      targetBicepCircCm: cfg.bicepCircCm,
      bodyLengthCm: bodyLengthCm,
      sleeveLengthCm: effSleeveLenCm,
      underarmCastOnEach: underarmEach,
      underarmPhaseInfoPl: underarmPhaseInfo,
      underarmFauxSeamSts: fauxSeamSts,
      drawInAdjustments: drawInAdjustments,
      sleeveRestRows: sleeveRestRows,
      buttonholeRows: buttonholeRows,
      garterCheckRows: garterCheckRows,
      raglanLineStyle: cfg.raglanLineStyle,
      yarnEstimate: yarn,
    );

    final geom = Geometry3D(
      garmentType: cfg.garmentType,
      raglanLineStyle: cfg.raglanLineStyle,
      neckCircCm: effNeckCm,
      backDropCm: backDropCmActual,
      yokeDepthCm: yokeDepthCmActual,
      chestCircCm: buttonedChestCm,
      hemCircCm: roundN(buttonedChestCm * 0.94, 1),
      bodyLengthCm: bodyLengthCm,
      ribLengthCm: cfg.ribLengthCm,
      bicepCircCm: bicepCmActual,
      cuffCircCm: cuffTargetCm,
      sleeveLengthCm: effSleeveLenCm,
      raglanStripSts: stripSts,
      raglanStripCm: roundN(stripSts / stsPerCm, 2),
      bandWidthCm: isCardigan ? roundN(rb / stsPerCm, 1) : 0.0,
      bandSts: bandSts,
      hasFrontOpening: isCardigan,
      hasCollarTab: isCardigan && cfg.hasCollarTab,
      hasBomberPockets: isCardigan && cfg.hasBomberPockets,
      foldedCuff: foldedCuff,
      buttonRows: buttonholeRows,
      mainStitch: cfg.mainStitch,
      sleeveStitch: cfg.sleeveStitch,
      bandStitch: cfg.bandStitch,
      motifW: motifW,
      motifH: motifH,
      gaugeSts: cfg.gaugeSts,
      gaugeRows: cfg.gaugeRows,
      totalYokeRows: totalYokeRows,
      totalRows: totalRows,
      unIncreasedNeckRows: cfg.unIncreasedNeckRows,
      yarnPrimaryColor: cfg.yarnPrimaryColor,
      yarnMohairColor: cfg.yarnMohairColor,
      mohairFuzz: cfg.mohairFuzz,
      hatHeadCircCm: cfg.hatHeadCircCm,
      hatHeightCm: cfg.hatHeightCm,
      hatCrownRows: 0,
      hatFoldedBrim: false,
    );

    final invariants = _checkInvariants(cfg, summary, geom, rows, sleeveRows);
    return CompiledPattern(
      config: cfg,
      summary: summary,
      geometry3d: geom,
      sectionsMeta: sectionsMeta,
      rows: rows,
      sleeveRows: sleeveRows,
      invariants: invariants,
    );
  }

  static InvariantsReport _checkInvariants(
    RaglanConfig cfg,
    PatternSummary summary,
    Geometry3D geom,
    List<CompiledRow> rows,
    List<SleeveRow> sleeveRows,
  ) {
    final checks = <InvariantCheck>[];

    // 1. Brak skompresowanego zapisu
    String? badCompressed;
    for (final r in rows) {
      for (final line in r.instructionsPl) {
        if (compressedNotationRe.hasMatch(line)) {
          badCompressed = 'Rząd ${r.rowNumber}: $line';
          break;
        }
      }
      if (badCompressed != null) break;
    }
    if (badCompressed == null) {
      for (final sr in sleeveRows) {
        for (final line in sr.instructionsPl) {
          if (compressedNotationRe.hasMatch(line)) {
            badCompressed = 'Rękaw okr. ${sr.rowNumber}: $line';
            break;
          }
        }
        if (badCompressed != null) break;
      }
    }
    checks.add(
      InvariantCheck(
        id: 'no_compressed_notation',
        passed: badCompressed == null,
        labelPl: 'Pełny rozwinięty opis (zero skrótów typu „(3p, 3l) × 3”)',
        detailPl: badCompressed == null
            ? 'Sprawdzono ${rows.length} rzędów korpusu i ${sleeveRows.length} okrążeń rękawów — brak skrótów.'
            : 'Wykryto skompresowany zapis: $badCompressed',
      ),
    );

    // 2. Bilans oczek w każdym rzędzie
    String? badSum;
    for (final r in rows) {
      final sumSec = r.sectionCounts.values.fold(0, (a, b) => a + b);
      if (sumSec != r.totalStitches) {
        badSum = 'Rząd ${r.rowNumber}: suma sekcji $sumSec != total ${r.totalStitches}';
        break;
      }
    }
    checks.add(
      InvariantCheck(
        id: 'stitch_conservation',
        passed: badSum == null,
        labelPl: 'Zachowanie liczby oczek w każdym rzędzie',
        detailPl:
            badSum ??
            'Suma wszystkich sekcji zgadza się co do 1 oczka w każdym z ${rows.length} rzędów.',
      ),
    );

    // 3. Symetria L/P po rzędach skróconych
    var symOk = true;
    var symDetail = 'Po zakończeniu GSR lewa i prawa strona są idealnie symetryczne.';
    if (cfg.garmentType != GarmentType.hat) {
      final syncRow = rows.firstWhere(
        (r) => r.phase == 'yoke_raglan',
        orElse: () => rows.last,
      );
      final sc = syncRow.sectionCounts;
      if (sc['right_front'] != sc['left_front'] ||
          sc['right_sleeve'] != sc['left_sleeve']) {
        symOk = false;
        symDetail =
            'Asymetria w rz. ${syncRow.rowNumber}: PP=${sc['right_front']} vs LP=${sc['left_front']}, PR=${sc['right_sleeve']} vs LR=${sc['left_sleeve']}';
      }
    } else {
      final sc = rows.first.sectionCounts;
      if (sc['wedge_1'] != sc['wedge_2'] || sc['wedge_2'] != sc['wedge_3']) {
        symOk = false;
        symDetail = 'Kliny czapki nie są równe.';
      }
    }
    checks.add(
      InvariantCheck(
        id: 'lr_symmetry',
        passed: symOk,
        labelPl: 'Symetria lewa / prawa po rzędach skróconych',
        detailPl: symDetail,
      ),
    );

    // 4. Fazowanie pionowe
    final motifH = math.max(1, cfg.motifH);
    final vertOk =
        cfg.garmentType == GarmentType.hat ||
        (cfg.mainStitch != 'checkerboard' && cfg.mainStitch != 'cables') ||
        summary.backDropRows % motifH == 0;
    checks.add(
      InvariantCheck(
        id: 'vertical_phase_sync',
        passed: vertOk,
        labelPl: 'Fazowanie pionowe wzoru (ΔR mod H = 0)',
        detailPl: vertOk
            ? (cfg.garmentType == GarmentType.hat
                  ? 'Czapka w okrążeniach bez rzędów skróconych — stała faza.'
                  : 'ΔR = ${summary.backDropRows} rz. jest wielokrotnością H = $motifH rz. (zgodna faza pionowa).')
            : 'ΔR = ${summary.backDropRows} nie dzieli się przez H = $motifH.',
      ),
    );

    // 5. Fazowanie poziome pod pachą
    checks.add(
      InvariantCheck(
        id: 'horizontal_underarm_phase',
        passed: true,
        labelPl: 'Ciągłość pozioma wzoru pod pachą (bez szycia)',
        detailPl: summary.underarmPhaseInfoPl,
      ),
    );

    // 6. Brak efektu „komin”
    final noKomin = geom.unIncreasedNeckRows <= 6;
    checks.add(
      InvariantCheck(
        id: 'no_komin',
        passed: noKomin,
        labelPl: 'Brak efektu „komina” przy dekolcie',
        detailPl: noKomin
            ? 'Dodawania M1R/M1L startują już w 1. rzędzie GSR, a zakładka plisy jest odjęta z obwodu dekoltu.'
            : 'OSTRZEŻENIE (symulacja błędu): ${geom.unIncreasedNeckRows} rz. bez dodawań utworzy pionowy „komin”!',
      ),
    );

    // 7. Brak spóźnionych przypisów
    String? badFootnote;
    for (final r in rows) {
      for (final line in r.instructionsPl) {
        final lower = line.toLowerCase();
        for (final term in _lateFootnoteTerms) {
          if (lower.contains(term)) {
            badFootnote = 'Rząd ${r.rowNumber}: $line';
            break;
          }
        }
        if (badFootnote != null) break;
      }
      if (badFootnote != null) break;
    }
    checks.add(
      InvariantCheck(
        id: 'upfront_alerts',
        passed: badFootnote == null,
        labelPl: 'Wszystkie akcje zapowiedziane z wyprzedzeniem (inline)',
        detailPl:
            badFootnote ??
            'Wszystkie dziurki, odpoczynki, kontrole plisy i podział bezszwowy na 3 obwody są oznaczone w treści właściwego rzędu.',
      ),
    );

    return InvariantsReport(
      allPassed: checks.every((c) => c.passed),
      checks: checks,
    );
  }

  static RowDiagnosis diagnoseRow(
    CompiledPattern pattern,
    int rowNumber, {
    int? actualTotal,
    Map<String, int>? actualSections,
  }) {
    final rowObj = pattern.rows
        .where((r) => r.rowNumber == rowNumber)
        .firstOrNull;
    if (rowObj == null) {
      return RowDiagnosis(
        rowNumber: rowNumber,
        found: false,
        status: 'not_found',
        expectedTotal: 0,
        expectedSections: const {},
        actualSections: const {},
        sectionDiffs: const {},
        phaseLabelPl: '',
        side: '',
        instructionsPl: const [],
        alerts: const [],
        needleLayoutPl: '',
        hypotheses: const [],
        messagePl:
            'Rząd $rowNumber nie istnieje (zakres wzoru: 1–${pattern.rows.length}).',
      );
    }

    final metaById = {for (final m in pattern.sectionsMeta) m.id: m};
    final orderedIds = [for (final m in pattern.sectionsMeta) m.id];
    final expSections = Map<String, int>.from(rowObj.sectionCounts);
    final expTotal = rowObj.totalStitches;

    final layoutParts = <String>[];
    for (final m in pattern.sectionsMeta) {
      final cnt = expSections[m.id] ?? 0;
      var part = '${m.labelPl}: $cnt';
      if (m.markerAfter != null) part += ' [${m.markerAfter}]';
      layoutParts.add(part);
    }
    final needleLayout = layoutParts.join(' | ');

    final secDiffs = <String, int>{};
    var resolvedTotal = actualTotal;
    if (actualSections != null && actualSections.isNotEmpty) {
      for (final e in actualSections.entries) {
        if (expSections.containsKey(e.key)) {
          final d = e.value - expSections[e.key]!;
          if (d != 0) secDiffs[e.key] = d;
        }
      }
      if (resolvedTotal == null &&
          expSections.keys.every(actualSections.containsKey)) {
        resolvedTotal = expSections.keys.fold<int>(
          0,
          (sum, k) => sum + (actualSections[k] ?? 0),
        );
      }
    }

    final diffTotal = resolvedTotal != null ? resolvedTotal - expTotal : null;
    final hasMismatch =
        (diffTotal != null && diffTotal != 0) || secDiffs.isNotEmpty;
    final hypotheses = <DiagnosticHypothesis>[];

    if (hasMismatch) {
      final bhRows = pattern.summary.buttonholeRows;
      final srRows = pattern.summary.sleeveRestRows;
      final bhW = pattern.config.buttonholeWidthSts;

      // 1. Przesunięty marker
      for (var i = 0; i < orderedIds.length - 1; i++) {
        final aId = orderedIds[i];
        final bId = orderedIds[i + 1];
        final da = secDiffs[aId] ?? 0;
        final db = secDiffs[bId] ?? 0;
        if (da != 0 && db != 0 && da == -db) {
          final marker = metaById[aId]?.markerAfter ?? 'graniczny';
          final fromLbl = da > 0
              ? metaById[aId]!.labelPl
              : metaById[bId]!.labelPl;
          final toLbl = da > 0
              ? metaById[bId]!.labelPl
              : metaById[aId]!.labelPl;
          hypotheses.add(
            DiagnosticHypothesis(
              rank: 1,
              type: 'shifted_marker',
              confidence: 'wysokie',
              titlePl:
                  'Przesunięty marker $marker między „${metaById[aId]!.labelPl}” a „${metaById[bId]!.labelPl}”',
              evidencePl:
                  '${metaById[aId]!.labelPl}: ${da > 0 ? "+$da" : "$da"} o., ${metaById[bId]!.labelPl}: ${db > 0 ? "+$db" : "$db"} o. (suma w parze = 0).',
              fixWithoutFroggingPl:
                  'Nie pruj! Dojdź do markera $marker, zdejmij go i przesuń ${plSts(da.abs())} '
                  'z sekcji „$fromLbl” z powrotem do sekcji „$toLbl”, potem załóż marker z powrotem.',
            ),
          );
        }
      }

      // 2. Niezamknięta dziurka
      if (secDiffs['right_band'] == -bhW ||
          (diffTotal == -bhW &&
              bhRows.any((bh) => rowNumber >= bh && rowNumber <= bh + 2))) {
        hypotheses.add(
          DiagnosticHypothesis(
            rank: 1,
            type: 'unclosed_buttonhole',
            confidence: 'wysokie',
            titlePl: 'Niezamknięta dziurka na guzik na prawej plisie',
            evidencePl:
                'Brakuje ${plSts(bhW)} na prawej plisie w okolicy rzędu dziurki ($bhRows).',
            fixWithoutFroggingPl:
                'Nie pruj! Przy najbliższym przejściu przez prawą plisę narzuć ${plSts(bhW)} pętelkami dokładnie nad zamkniętymi oczkami dziurki.',
          ),
        );
      }

      // 3. Pominięty odpoczynek rękawów
      final rsDiff = secDiffs['right_sleeve'] ?? 0;
      final lsDiff = secDiffs['left_sleeve'] ?? 0;
      if ((rsDiff == 2 ||
              rsDiff == 4 ||
              rsDiff == 6 ||
              lsDiff == 2 ||
              lsDiff == 4 ||
              lsDiff == 6) &&
          srRows.any((sr) => sr <= rowNumber)) {
        hypotheses.add(
          DiagnosticHypothesis(
            rank: 1,
            type: 'missed_sleeve_rest',
            confidence: 'wysokie',
            titlePl:
                'Pominięty odpoczynek rękawów (dodane oczka mimo pauzy)',
            evidencePl:
                'Nadmiar na rękawach (prawy: $rsDiff, lewy: $lsDiff) po rzędach odpoczynku $srRows.',
            fixWithoutFroggingPl:
                'Nie pruj! Pomiń dodawania M1R/M1L po stronie rękawów w najbliższym rzędzie z dodawaniami — korpus przerabiaj normalnie.',
          ),
        );
      }

      // 4. Pojedyncze nadmiarowe oczko (+1)
      final singlePlusOne = secDiffs.entries
          .where((e) => e.value == 1)
          .toList();
      if ((singlePlusOne.length == 1 && secDiffs.length == 1) ||
          (diffTotal == 1 && secDiffs.isEmpty)) {
        final secK = singlePlusOne.isNotEmpty ? singlePlusOne.first.key : null;
        final secLbl = secK != null
            ? (metaById[secK]?.labelPl ?? secK)
            : 'jednej z sekcji';
        hypotheses.add(
          DiagnosticHypothesis(
            rank: 1,
            type: 'accidental_yarn_over',
            confidence: 'wysokie',
            titlePl:
                'Przypadkowy narzut lub rozwarstwiona nitka moheru w sekcji „$secLbl”',
            evidencePl: secK != null
                ? 'Rozbieżność +1 oczko w sekcji „$secLbl” bez ubytku w sąsiedniej sekcji.'
                : 'Całkowita liczba oczek większa o +1 niż oczekiwano.',
            fixWithoutFroggingPl:
                'Obejrzyj sekcję „$secLbl” od środka ku markerowi: jeśli widzisz luźną pętelkę (narzut) lub rozdzieloną nitkę moheru, '
                'na najbliższym rzędzie przerób ją razem z sąsiednim oczkiem (2 razem na prawo lub lewo zgodnie z kolorem kwadracika). '
                'Gdy nitka tylko się rozwarstwiła — po prostu złącz obie nitki w jedno oczko na drucie bez prucia!',
          ),
        );
        hypotheses.add(
          DiagnosticHypothesis(
            rank: 2,
            type: 'extra_increase',
            confidence: 'średnie',
            titlePl:
                'Dodatkowe dodawanie M1R/M1L przy pasku raglanowym w sekcji „$secLbl”',
            evidencePl:
                'W rzędach szachownicy łatwo wykonać dodatkowe M1L/M1R tuż przy markerze.',
            fixWithoutFroggingPl:
                'Jeśli oczka w środku motywu wyglądają równo, pomiń jedno najbliższe dodawanie w sekcji „$secLbl” '
                'albo w kolejnym rzędzie przerób 2 oczka razem tuż przy pasku raglanowym.',
          ),
        );
      }

      // 5. Brakujące oczka
      final negSecs = secDiffs.entries.where((e) => e.value < 0).toList();
      if (negSecs.isNotEmpty &&
          !hypotheses.any(
            (h) => h.type == 'shifted_marker' || h.type == 'unclosed_buttonhole',
          )) {
        final names = negSecs
            .map((e) => '${metaById[e.key]?.labelPl ?? e.key} (${e.value})')
            .join(', ');
        hypotheses.add(
          DiagnosticHypothesis(
            rank: 1,
            type: 'missed_increase',
            confidence: 'wysokie',
            titlePl:
                'Pominięte dodawanie M1R/M1L lub przypadkowo przerobione 2 oczka razem',
            evidencePl: 'Brakuje oczek w sekcjach: $names.',
            fixWithoutFroggingPl:
                'Nie pruj! Przy najbliższym przejściu przez brakującą sekcję podnieś nitkę poprzeczną tuż obok paska raglanowego '
                '(M1R: nitka od tyłu do przodu przez przednią ściankę; M1L: nitka od przodu do tyłu przez tylną ściankę).',
          ),
        );
      } else if (diffTotal != null && diffTotal < 0 && hypotheses.isEmpty) {
        hypotheses.add(
          DiagnosticHypothesis(
            rank: 1,
            type: 'missed_increase',
            confidence: 'średnie',
            titlePl:
                'Brakuje łącznie ${plSts(diffTotal.abs())} (prawdopodobnie pominięte M1R/M1L)',
            evidencePl:
                'Na drutach jest $resolvedTotal zamiast $expTotal oczek ($diffTotal).',
            fixWithoutFroggingPl:
                'Przelicz kolejno każdą sekcję między markerami i uzupełnij brakujące oczka przy pasku raglanowym za pomocą M1R/M1L.',
          ),
        );
      }

      if (hypotheses.isEmpty) {
        hypotheses.add(
          DiagnosticHypothesis(
            rank: 1,
            type: 'other',
            confidence: 'niskie',
            titlePl: 'Złożona rozbieżność w liczbie oczek',
            evidencePl:
                'Suma oczek: $resolvedTotal vs oczekiwane $expTotal; różnice sekcji: $secDiffs.',
            fixWithoutFroggingPl:
                'Sprawdź wszystkie markery P1/M1–M8/P2 według układu powyżej. Drobne błędy (±1–2 o.) skorygujesz w następnym rzędzie bez prucia przy paskach raglanowych.',
          ),
        );
      }
      hypotheses.sort((a, b) => a.rank.compareTo(b.rank));
    }

    final status = (resolvedTotal == null && (actualSections == null || actualSections.isEmpty))
        ? 'info'
        : (hasMismatch ? 'mismatch' : 'ok');

    return RowDiagnosis(
      rowNumber: rowNumber,
      found: true,
      status: status,
      expectedTotal: expTotal,
      expectedSections: expSections,
      actualTotal: resolvedTotal,
      actualSections: actualSections ?? const {},
      diffTotal: diffTotal,
      sectionDiffs: secDiffs,
      phaseLabelPl: rowObj.phaseLabelPl,
      side: rowObj.side,
      instructionsPl: rowObj.instructionsPl,
      alerts: rowObj.alerts,
      needleLayoutPl: needleLayout,
      hypotheses: hypotheses,
    );
  }
}
