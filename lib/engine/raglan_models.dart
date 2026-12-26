const int kMaxPatternTitleLength = 120;

enum GarmentType {
  cardigan('cardigan', 'Kardigan rozpinany'),
  pullover('pullover', 'Sweter w okrążeniach'),
  hat('hat', 'Czapka raglanowa');

  const GarmentType(this.id, this.labelPl);
  final String id;
  final String labelPl;

  static GarmentType fromId(String? value) {
    return GarmentType.values.firstWhere(
      (e) => e.id == value,
      orElse: () => GarmentType.cardigan,
    );
  }
}

enum SizingMode {
  dimensions('dimensions', 'Wymiary docelowe (cm)'),
  normalize('normalize', 'Normalizacja wzoru z książki');

  const SizingMode(this.id, this.labelPl);
  final String id;
  final String labelPl;

  static SizingMode fromId(String? value) {
    return SizingMode.values.firstWhere(
      (e) => e.id == value,
      orElse: () => SizingMode.dimensions,
    );
  }
}

enum RaglanLineStyle {
  straightCyclic(
    'straight_cyclic',
    'Prosta (rozkład cykliczny)',
    'Odpoczynki rękawów rozłożone równomiernie na całym karczku — linia raglanu zostaje prosta.',
  ),
  curvedCompound(
    'curved_compound',
    'Łuk S-curve (2 fazy)',
    'Najpierw szybsze dodawania, potem wolniejsze w dolnej części — celowo zakrzywiona linia jak pacha wszywana.',
  );

  const RaglanLineStyle(this.id, this.labelPl, this.descriptionPl);
  final String id;
  final String labelPl;
  final String descriptionPl;

  static RaglanLineStyle fromId(String? value) {
    return RaglanLineStyle.values.firstWhere(
      (e) => e.id == value,
      orElse: () => RaglanLineStyle.straightCyclic,
    );
  }
}

class StitchSpec {
  const StitchSpec({
    required this.id,
    required this.namePl,
    required this.widthFactor,
    required this.heightFactor,
    required this.motifW,
    required this.motifH,
    required this.isReversible,
    required this.descriptionPl,
  });

  final String id;
  final String namePl;
  final double widthFactor;
  final double heightFactor;
  final int motifW;
  final int motifH;
  final bool isReversible;
  final String descriptionPl;
}

class RaglanConfig {
  const RaglanConfig({
    this.id = 'wife_turquoise_cardigan',
    this.titlePl = 'Turkusowy kardigan w szachownicę 3×4 (wg beżowego swetra)',
    this.garmentType = GarmentType.cardigan,
    this.sizingMode = SizingMode.dimensions,
    this.raglanLineStyle = RaglanLineStyle.straightCyclic,
    this.gaugeSts = 18.0,
    this.gaugeRows = 24.0,
    this.needleMm = 5.0,
    this.ribNeedleMm = 4.0,
    this.mainStitch = 'checkerboard',
    this.motifW = 3,
    this.motifH = 4,
    this.sleeveStitch = 'checkerboard',
    this.bandStitch = 'garter',
    this.neckCircCm = 50.0,
    this.backDropCm = 2.0,
    this.yokeDepthCm = 20.0,
    this.chestCircCm = 94.0,
    this.bicepCircCm = 35.0,
    this.cuffCircCm = 22.0,
    this.totalLengthCm = 43.0,
    this.ribLengthCm = 7.0,
    this.sleeveLengthCm = 45.0,
    this.raglanStripSts = 3,
    this.raglanStyle = 'twisted',
    this.bandSts = 7,
    this.bandSeparatorSts = 1,
    this.buttonholeStartRow = 11,
    this.buttonholeSpacingRows = 20,
    this.buttonholeWidthSts = 2,
    this.hasCollarTab = true,
    this.hasBomberPockets = false,
    this.foldedCuff = false,
    this.unIncreasedNeckRows = 0,
    this.yarnPrimaryColor = '#1d8a8a',
    this.yarnMohairColor = '#dfe6e9',
    this.mohairFuzz = 0.65,
    this.primaryYarnName = 'Pro Lana Italy Wool 150 (turkus)',
    this.secondaryYarnName = 'Mohair by Canard Brushed Lace (jasnoszary)',
    this.primarySkeinsAvailable = 10,
    this.primaryMetersPerSkein = 150,
    this.secondarySkeinsAvailable = 5,
    this.secondaryMetersPerSkein = 210,
    this.origGaugeSts = 13.0,
    this.origGaugeRows = 20.0,
    this.origChestSts = 122,
    this.origNeckSts = 65,
    this.origSleeveSts = 46,
    this.origYokeRows = 40,
    this.hatHeadCircCm = 56.0,
    this.hatNegativeEasePct = 9.0,
    this.hatHeightCm = 21.0,
    this.hatFoldedBrim = true,
  });

  final String id;
  final String titlePl;
  final GarmentType garmentType;
  final SizingMode sizingMode;
  final RaglanLineStyle raglanLineStyle;
  final double gaugeSts;
  final double gaugeRows;
  final double needleMm;
  final double ribNeedleMm;
  final String mainStitch;
  final int motifW;
  final int motifH;
  final String sleeveStitch;
  final String bandStitch;
  final double neckCircCm;
  final double backDropCm;
  final double yokeDepthCm;
  final double chestCircCm;
  final double bicepCircCm;
  final double cuffCircCm;
  final double totalLengthCm;
  final double ribLengthCm;
  final double sleeveLengthCm;
  final int raglanStripSts;
  final String raglanStyle;
  final int bandSts;
  final int bandSeparatorSts;
  final int buttonholeStartRow;
  final int buttonholeSpacingRows;
  final int buttonholeWidthSts;
  final bool hasCollarTab;
  final bool hasBomberPockets;
  final bool foldedCuff;
  final int unIncreasedNeckRows;
  final String yarnPrimaryColor;
  final String yarnMohairColor;
  final double mohairFuzz;
  final String primaryYarnName;
  final String secondaryYarnName;
  final int primarySkeinsAvailable;
  final int primaryMetersPerSkein;
  final int secondarySkeinsAvailable;
  final int secondaryMetersPerSkein;
  final double origGaugeSts;
  final double origGaugeRows;
  final int origChestSts;
  final int origNeckSts;
  final int origSleeveSts;
  final int origYokeRows;
  final double hatHeadCircCm;
  final double hatNegativeEasePct;
  final double hatHeightCm;
  final bool hatFoldedBrim;

  RaglanConfig copyWith({
    String? id,
    String? titlePl,
    GarmentType? garmentType,
    SizingMode? sizingMode,
    RaglanLineStyle? raglanLineStyle,
    double? gaugeSts,
    double? gaugeRows,
    double? needleMm,
    double? ribNeedleMm,
    String? mainStitch,
    int? motifW,
    int? motifH,
    String? sleeveStitch,
    String? bandStitch,
    double? neckCircCm,
    double? backDropCm,
    double? yokeDepthCm,
    double? chestCircCm,
    double? bicepCircCm,
    double? cuffCircCm,
    double? totalLengthCm,
    double? ribLengthCm,
    double? sleeveLengthCm,
    int? raglanStripSts,
    String? raglanStyle,
    int? bandSts,
    int? bandSeparatorSts,
    int? buttonholeStartRow,
    int? buttonholeSpacingRows,
    int? buttonholeWidthSts,
    bool? hasCollarTab,
    bool? hasBomberPockets,
    bool? foldedCuff,
    int? unIncreasedNeckRows,
    String? yarnPrimaryColor,
    String? yarnMohairColor,
    double? mohairFuzz,
    String? primaryYarnName,
    String? secondaryYarnName,
    int? primarySkeinsAvailable,
    int? primaryMetersPerSkein,
    int? secondarySkeinsAvailable,
    int? secondaryMetersPerSkein,
    double? origGaugeSts,
    double? origGaugeRows,
    int? origChestSts,
    int? origNeckSts,
    int? origSleeveSts,
    int? origYokeRows,
    double? hatHeadCircCm,
    double? hatNegativeEasePct,
    double? hatHeightCm,
    bool? hatFoldedBrim,
  }) {
    return RaglanConfig(
      id: id ?? this.id,
      titlePl: titlePl ?? this.titlePl,
      garmentType: garmentType ?? this.garmentType,
      sizingMode: sizingMode ?? this.sizingMode,
      raglanLineStyle: raglanLineStyle ?? this.raglanLineStyle,
      gaugeSts: gaugeSts ?? this.gaugeSts,
      gaugeRows: gaugeRows ?? this.gaugeRows,
      needleMm: needleMm ?? this.needleMm,
      ribNeedleMm: ribNeedleMm ?? this.ribNeedleMm,
      mainStitch: mainStitch ?? this.mainStitch,
      motifW: motifW ?? this.motifW,
      motifH: motifH ?? this.motifH,
      sleeveStitch: sleeveStitch ?? this.sleeveStitch,
      bandStitch: bandStitch ?? this.bandStitch,
      neckCircCm: neckCircCm ?? this.neckCircCm,
      backDropCm: backDropCm ?? this.backDropCm,
      yokeDepthCm: yokeDepthCm ?? this.yokeDepthCm,
      chestCircCm: chestCircCm ?? this.chestCircCm,
      bicepCircCm: bicepCircCm ?? this.bicepCircCm,
      cuffCircCm: cuffCircCm ?? this.cuffCircCm,
      totalLengthCm: totalLengthCm ?? this.totalLengthCm,
      ribLengthCm: ribLengthCm ?? this.ribLengthCm,
      sleeveLengthCm: sleeveLengthCm ?? this.sleeveLengthCm,
      raglanStripSts: raglanStripSts ?? this.raglanStripSts,
      raglanStyle: raglanStyle ?? this.raglanStyle,
      bandSts: bandSts ?? this.bandSts,
      bandSeparatorSts: bandSeparatorSts ?? this.bandSeparatorSts,
      buttonholeStartRow: buttonholeStartRow ?? this.buttonholeStartRow,
      buttonholeSpacingRows:
          buttonholeSpacingRows ?? this.buttonholeSpacingRows,
      buttonholeWidthSts: buttonholeWidthSts ?? this.buttonholeWidthSts,
      hasCollarTab: hasCollarTab ?? this.hasCollarTab,
      hasBomberPockets: hasBomberPockets ?? this.hasBomberPockets,
      foldedCuff: foldedCuff ?? this.foldedCuff,
      unIncreasedNeckRows: unIncreasedNeckRows ?? this.unIncreasedNeckRows,
      yarnPrimaryColor: yarnPrimaryColor ?? this.yarnPrimaryColor,
      yarnMohairColor: yarnMohairColor ?? this.yarnMohairColor,
      mohairFuzz: mohairFuzz ?? this.mohairFuzz,
      primaryYarnName: primaryYarnName ?? this.primaryYarnName,
      secondaryYarnName: secondaryYarnName ?? this.secondaryYarnName,
      primarySkeinsAvailable:
          primarySkeinsAvailable ?? this.primarySkeinsAvailable,
      primaryMetersPerSkein:
          primaryMetersPerSkein ?? this.primaryMetersPerSkein,
      secondarySkeinsAvailable:
          secondarySkeinsAvailable ?? this.secondarySkeinsAvailable,
      secondaryMetersPerSkein:
          secondaryMetersPerSkein ?? this.secondaryMetersPerSkein,
      origGaugeSts: origGaugeSts ?? this.origGaugeSts,
      origGaugeRows: origGaugeRows ?? this.origGaugeRows,
      origChestSts: origChestSts ?? this.origChestSts,
      origNeckSts: origNeckSts ?? this.origNeckSts,
      origSleeveSts: origSleeveSts ?? this.origSleeveSts,
      origYokeRows: origYokeRows ?? this.origYokeRows,
      hatHeadCircCm: hatHeadCircCm ?? this.hatHeadCircCm,
      hatNegativeEasePct: hatNegativeEasePct ?? this.hatNegativeEasePct,
      hatHeightCm: hatHeightCm ?? this.hatHeightCm,
      hatFoldedBrim: hatFoldedBrim ?? this.hatFoldedBrim,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titlePl': titlePl,
    'garmentType': garmentType.id,
    'sizingMode': sizingMode.id,
    'raglanLineStyle': raglanLineStyle.id,
    'gaugeSts': gaugeSts,
    'gaugeRows': gaugeRows,
    'needleMm': needleMm,
    'ribNeedleMm': ribNeedleMm,
    'mainStitch': mainStitch,
    'motifW': motifW,
    'motifH': motifH,
    'sleeveStitch': sleeveStitch,
    'bandStitch': bandStitch,
    'neckCircCm': neckCircCm,
    'backDropCm': backDropCm,
    'yokeDepthCm': yokeDepthCm,
    'chestCircCm': chestCircCm,
    'bicepCircCm': bicepCircCm,
    'cuffCircCm': cuffCircCm,
    'totalLengthCm': totalLengthCm,
    'ribLengthCm': ribLengthCm,
    'sleeveLengthCm': sleeveLengthCm,
    'raglanStripSts': raglanStripSts,
    'raglanStyle': raglanStyle,
    'bandSts': bandSts,
    'bandSeparatorSts': bandSeparatorSts,
    'buttonholeStartRow': buttonholeStartRow,
    'buttonholeSpacingRows': buttonholeSpacingRows,
    'buttonholeWidthSts': buttonholeWidthSts,
    'hasCollarTab': hasCollarTab,
    'hasBomberPockets': hasBomberPockets,
    'foldedCuff': foldedCuff,
    'unIncreasedNeckRows': unIncreasedNeckRows,
    'yarnPrimaryColor': yarnPrimaryColor,
    'yarnMohairColor': yarnMohairColor,
    'mohairFuzz': mohairFuzz,
    'primaryYarnName': primaryYarnName,
    'secondaryYarnName': secondaryYarnName,
    'primarySkeinsAvailable': primarySkeinsAvailable,
    'primaryMetersPerSkein': primaryMetersPerSkein,
    'secondarySkeinsAvailable': secondarySkeinsAvailable,
    'secondaryMetersPerSkein': secondaryMetersPerSkein,
    'origGaugeSts': origGaugeSts,
    'origGaugeRows': origGaugeRows,
    'origChestSts': origChestSts,
    'origNeckSts': origNeckSts,
    'origSleeveSts': origSleeveSts,
    'origYokeRows': origYokeRows,
    'hatHeadCircCm': hatHeadCircCm,
    'hatNegativeEasePct': hatNegativeEasePct,
    'hatHeightCm': hatHeightCm,
    'hatFoldedBrim': hatFoldedBrim,
  };

  factory RaglanConfig.fromJson(Map<String, dynamic> j) {
    double toD(dynamic v, double fallback) {
      final parsed = v is num ? v.toDouble() : double.tryParse('$v');
      return (parsed != null && parsed.isFinite) ? parsed : fallback;
    }

    int toI(dynamic v, int fallback) {
      if (v is int) return v;
      if (v is num && v.isFinite) return v.round();
      return int.tryParse('$v') ?? fallback;
    }

    bool toB(dynamic v, bool fallback) => v is bool ? v : fallback;
    String toS(dynamic v, String fallback) =>
        v is String && v.isNotEmpty ? v : fallback;

    return RaglanConfig(
      id: toS(j['id'], 'custom'),
      titlePl: toS(j['titlePl'], 'Własny projekt raglanowy'),
      garmentType: GarmentType.fromId(j['garmentType'] as String?),
      sizingMode: SizingMode.fromId(j['sizingMode'] as String?),
      raglanLineStyle: RaglanLineStyle.fromId(j['raglanLineStyle'] as String?),
      gaugeSts: toD(j['gaugeSts'], 18.0).clamp(6.0, 50.0),
      gaugeRows: toD(j['gaugeRows'], 24.0).clamp(8.0, 70.0),
      needleMm: toD(j['needleMm'], 5.0).clamp(2.0, 15.0),
      ribNeedleMm: toD(j['ribNeedleMm'], 4.0).clamp(2.0, 12.0),
      mainStitch: toS(j['mainStitch'], 'checkerboard'),
      motifW: toI(j['motifW'], 3).clamp(1, 16),
      motifH: toI(j['motifH'], 4).clamp(1, 20),
      sleeveStitch: toS(j['sleeveStitch'], 'checkerboard'),
      bandStitch: toS(j['bandStitch'], 'garter'),
      neckCircCm: toD(j['neckCircCm'], 50.0).clamp(30.0, 75.0),
      backDropCm: toD(j['backDropCm'], 2.0).clamp(0.0, 8.0),
      yokeDepthCm: toD(j['yokeDepthCm'], 20.0).clamp(10.0, 36.0),
      chestCircCm: toD(j['chestCircCm'], 94.0).clamp(50.0, 160.0),
      bicepCircCm: toD(j['bicepCircCm'], 35.0).clamp(20.0, 65.0),
      cuffCircCm: toD(j['cuffCircCm'], 22.0).clamp(14.0, 40.0),
      totalLengthCm: toD(j['totalLengthCm'], 43.0).clamp(18.0, 95.0),
      ribLengthCm: toD(j['ribLengthCm'], 7.0).clamp(2.0, 18.0),
      sleeveLengthCm: toD(j['sleeveLengthCm'], 45.0).clamp(10.0, 75.0),
      raglanStripSts: toI(j['raglanStripSts'], 3).clamp(1, 6),
      raglanStyle: toS(j['raglanStyle'], 'twisted'),
      bandSts: toI(j['bandSts'], 7).clamp(0, 16),
      bandSeparatorSts: toI(j['bandSeparatorSts'], 1).clamp(0, 3),
      buttonholeStartRow: toI(j['buttonholeStartRow'], 11).clamp(0, 40),
      buttonholeSpacingRows: toI(j['buttonholeSpacingRows'], 20).clamp(0, 40),
      buttonholeWidthSts: toI(j['buttonholeWidthSts'], 2).clamp(1, 5),
      hasCollarTab: toB(j['hasCollarTab'], true),
      hasBomberPockets: toB(j['hasBomberPockets'], false),
      foldedCuff: toB(j['foldedCuff'], false),
      unIncreasedNeckRows: toI(j['unIncreasedNeckRows'], 0).clamp(0, 24),
      yarnPrimaryColor: toS(j['yarnPrimaryColor'], '#1d8a8a'),
      yarnMohairColor: toS(j['yarnMohairColor'], '#dfe6e9'),
      mohairFuzz: toD(j['mohairFuzz'], 0.65).clamp(0.0, 1.0),
      primaryYarnName: toS(j['primaryYarnName'], 'Wełna główna'),
      secondaryYarnName: toS(j['secondaryYarnName'], 'Moher towarzyszący'),
      primarySkeinsAvailable: toI(j['primarySkeinsAvailable'], 10).clamp(0, 60),
      primaryMetersPerSkein: toI(j['primaryMetersPerSkein'], 150).clamp(20, 1000),
      secondarySkeinsAvailable:
          toI(j['secondarySkeinsAvailable'], 5).clamp(0, 60),
      secondaryMetersPerSkein:
          toI(j['secondaryMetersPerSkein'], 210).clamp(20, 1000),
      origGaugeSts: toD(j['origGaugeSts'], 13.0).clamp(4.0, 40.0),
      origGaugeRows: toD(j['origGaugeRows'], 20.0).clamp(6.0, 60.0),
      origChestSts: toI(j['origChestSts'], 122).clamp(40, 500),
      origNeckSts: toI(j['origNeckSts'], 65).clamp(24, 250),
      origSleeveSts: toI(j['origSleeveSts'], 46).clamp(16, 200),
      origYokeRows: toI(j['origYokeRows'], 40).clamp(10, 140),
      hatHeadCircCm: toD(j['hatHeadCircCm'], 56.0).clamp(38.0, 68.0),
      hatNegativeEasePct: toD(j['hatNegativeEasePct'], 9.0).clamp(0.0, 20.0),
      hatHeightCm: toD(j['hatHeightCm'], 21.0).clamp(14.0, 32.0),
      hatFoldedBrim: toB(j['hatFoldedBrim'], true),
    );
  }

  static const Set<String> _validStitches = {
    'checkerboard',
    'stockinette',
    'double_moss',
    'single_moss',
    'cables',
    'garter',
    'rib_1x1',
    'rib_2x2',
    'rib_3x2',
  };

  static const Set<String> _validRaglanStyles = {
    'twisted',
    'purl_framed',
    'plain',
  };

  /// Apply a partial JSON patch (e.g. from Gemini image extraction).
  /// Rejects `id`, unknown keys, invalid enums/types, and non-finite numbers
  /// so existing user configuration is never overwritten with defaults.
  RaglanConfig mergePatch(Map<String, dynamic> patch) {
    final current = toJson();
    for (final entry in patch.entries) {
      final key = entry.key;
      final val = entry.value;
      if (val == null || key == 'id' || !current.containsKey(key)) continue;

      final existing = current[key];
      final valid = switch (key) {
        'garmentType' =>
          val is String && GarmentType.values.any((e) => e.id == val),
        'sizingMode' =>
          val is String && SizingMode.values.any((e) => e.id == val),
        'raglanLineStyle' =>
          val is String && RaglanLineStyle.values.any((e) => e.id == val),
        'mainStitch' || 'sleeveStitch' || 'bandStitch' =>
          val is String && _validStitches.contains(val),
        'raglanStyle' => val is String && _validRaglanStyles.contains(val),
        _ when existing is double =>
          (val is num && val.toDouble().isFinite) ||
              (val is String && (double.tryParse(val)?.isFinite ?? false)),
        _ when existing is int =>
          val is int ||
              (val is num && val.isFinite) ||
              (val is String && int.tryParse(val) != null),
        _ when existing is bool => val is bool,
        _ when existing is String => val is String && val.trim().isNotEmpty,
        _ => false,
      };
      if (valid) {
        current[key] = val;
      }
    }
    return RaglanConfig.fromJson(current);
  }

  // Pola pozakonstrukcyjne, których zmiana nie wyzwala dialogu ochrony
  // postępu (D-06). Uwaga (Open Question #1 z 05-RESEARCH.md): `needleMm` i
  // `ribNeedleMm` celowo pozostają polami strukturalnymi, ponieważ pojawiają
  // się w tekstach instrukcji i zmiana rozmiaru drutów oznacza inną próbkę.
  static const Set<String> _nonStructuralKeys = {
    'id',
    'titlePl',
    'yarnPrimaryColor',
    'yarnMohairColor',
    'mohairFuzz',
    'primaryYarnName',
    'secondaryYarnName',
    'primarySkeinsAvailable',
    'primaryMetersPerSkein',
    'secondarySkeinsAvailable',
    'secondaryMetersPerSkein',
  };

  /// Zwraca `true`, gdy między konfiguracjami różni się dowolne pole
  /// konstrukcyjne (z tolerancją zmiennoprzecinkową `1e-6` dla liczb).
  bool hasStructuralDifferenceFrom(RaglanConfig other) {
    final a = toJson();
    final b = other.toJson();
    for (final key in a.keys) {
      if (_nonStructuralKeys.contains(key)) continue;
      final va = a[key];
      final vb = b[key];
      if (va is num && vb is num) {
        if ((va - vb).abs() > 1e-6) return true;
      } else if (va != vb) {
        return true;
      }
    }
    return false;
  }
}

/// Przycina tekst do maksymalnie [maxCodeUnits] jednostek UTF-16 bez rozbijania
/// par surogatów Unicode (np. emoji 🧶).
String truncateUtf16Safe(String input, int maxCodeUnits) {
  if (maxCodeUnits <= 0 || input.isEmpty) return '';
  if (input.length <= maxCodeUnits) return input;
  final sb = StringBuffer();
  var used = 0;
  for (final rune in input.runes) {
    final units = rune > 0xFFFF ? 2 : 1;
    if (used + units > maxCodeUnits) break;
    sb.writeCharCode(rune);
    used += units;
  }
  return sb.toString();
}

/// Buduje nazwę kopii mieszczącą się w limicie [kMaxPatternTitleLength] znaków,
/// zawsze zachowując sufiks ` (kopia)` przez przycięcie części bazowej (D-10).
String buildBoundedCopyTitle(String original) {
  const suffix = ' (kopia)';
  const maxLen = kMaxPatternTitleLength;
  final trimmed = original.trim();
  final base = trimmed.isEmpty ? 'Wzór raglanowy' : trimmed;
  final trimmedBase = base.length + suffix.length <= maxLen
      ? base
      : truncateUtf16Safe(base, maxLen - suffix.length).trimRight();
  return '$trimmedBase$suffix';
}

/// Zwraca numer pierwszego rzędu podziału pod pachą (`phase == 'underarm_split'`)
/// lub `null` dla czapki albo wzorów bez sekcji rękawów.
int? underarmSplitRowNumber(CompiledPattern pattern) {
  if (pattern.config.garmentType == GarmentType.hat ||
      pattern.sleeveRows.isEmpty) {
    return null;
  }
  for (final r in pattern.rows) {
    if (r.phase == 'underarm_split') return r.rowNumber;
  }
  return null;
}

/// Normalizuje ciągłe kursory postępu do zakresu wzoru i wymusza blokadę
/// rękawów przed ukończeniem podziału pod pachą (`underarm_split`).
({int body, int sleeve}) clampContiguousProgress(
  CompiledPattern pattern, {
  required int lastBodyRow,
  required int lastSleeveRow,
}) {
  final maxBody = pattern.rows.isNotEmpty ? pattern.rows.last.rowNumber : 0;
  final clampedBody = lastBodyRow.clamp(0, maxBody);
  final hasSleeves = pattern.config.garmentType != GarmentType.hat &&
      pattern.sleeveRows.isNotEmpty;
  final splitRow = underarmSplitRowNumber(pattern);
  if (!hasSleeves || splitRow == null || clampedBody < splitRow) {
    return (body: clampedBody, sleeve: 0);
  }
  final maxSleeve = pattern.sleeveRows.last.rowNumber;
  return (body: clampedBody, sleeve: lastSleeveRow.clamp(0, maxSleeve));
}

/// Przełącza ciągły kursor korpusu: zaznaczenie `tappedRow > cursor` oznacza
/// prefiks `1..tappedRow`, a kliknięcie `tappedRow <= cursor` cofa do
/// `tappedRow - 1`. Cofnięcie poniżej `underarm_split` zeruje kursor rękawów.
({int body, int sleeve}) toggleContiguousBodyRow(
  CompiledPattern pattern, {
  required int currentBody,
  required int currentSleeve,
  required int tappedRow,
}) {
  final clamped = clampContiguousProgress(
    pattern,
    lastBodyRow: currentBody,
    lastSleeveRow: currentSleeve,
  );
  final maxBody = pattern.rows.isNotEmpty ? pattern.rows.last.rowNumber : 0;
  final splitRow = underarmSplitRowNumber(pattern);
  if (tappedRow <= clamped.body) {
    final nextBody = (tappedRow - 1).clamp(0, maxBody);
    final nextSleeve =
        (splitRow != null && nextBody < splitRow) ? 0 : clamped.sleeve;
    return (body: nextBody, sleeve: nextSleeve);
  }
  final nextBody = tappedRow.clamp(0, maxBody);
  return (body: nextBody, sleeve: clamped.sleeve);
}

/// Przełącza ciągły kursor rękawów. Przed ukończeniem `underarm_split`
/// (lub dla czapki / braku rękawów) zawsze zwraca `0`.
int toggleContiguousSleeveRow(
  CompiledPattern pattern, {
  required int currentBody,
  required int currentSleeve,
  required int tappedRow,
}) {
  final hasSleeves = pattern.config.garmentType != GarmentType.hat &&
      pattern.sleeveRows.isNotEmpty;
  final splitRow = underarmSplitRowNumber(pattern);
  if (!hasSleeves || splitRow == null || currentBody < splitRow) {
    return 0;
  }
  final maxSleeve = pattern.sleeveRows.last.rowNumber;
  final clampedSleeve = currentSleeve.clamp(0, maxSleeve);
  if (tappedRow <= clampedSleeve) {
    return (tappedRow - 1).clamp(0, maxSleeve);
  }
  return tappedRow.clamp(0, maxSleeve);
}

/// Wyznacza sekcję (`'body'` lub `'sleeves'`), numer i indeks pierwszego
/// nieukończonego rzędu. Jeśli ukończono wszystkie rzędy, zwraca `allDone: true`
/// i `rowNumber: null` (D-11).
({String section, int? rowNumber, int index, bool allDone})
    findFirstIncompleteTarget(
  CompiledPattern pattern,
  int lastCompletedBodyRow,
  int lastCompletedSleeveRow,
) {
  final clamped = clampContiguousProgress(
    pattern,
    lastBodyRow: lastCompletedBodyRow,
    lastSleeveRow: lastCompletedSleeveRow,
  );
  for (var i = 0; i < pattern.rows.length; i++) {
    final r = pattern.rows[i];
    if (r.rowNumber > clamped.body) {
      return (
        section: 'body',
        rowNumber: r.rowNumber,
        index: i,
        allDone: false,
      );
    }
  }
  final hasSleeves = pattern.config.garmentType != GarmentType.hat &&
      pattern.sleeveRows.isNotEmpty;
  if (hasSleeves) {
    for (var i = 0; i < pattern.sleeveRows.length; i++) {
      final r = pattern.sleeveRows[i];
      if (r.rowNumber > clamped.sleeve) {
        return (
          section: 'sleeves',
          rowNumber: r.rowNumber,
          index: i,
          allDone: false,
        );
      }
    }
  }
  return (section: 'body', rowNumber: null, index: 0, allDone: true);
}

class SectionMeta {
  const SectionMeta({
    required this.id,
    required this.labelPl,
    this.markerAfter,
  });

  final String id;
  final String labelPl;
  final String? markerAfter;
}

class RowAlert {
  const RowAlert({required this.type, required this.labelPl});
  final String type;
  final String labelPl;
}

class CompiledRow {
  const CompiledRow({
    required this.rowNumber,
    required this.phase,
    required this.phaseLabelPl,
    required this.side,
    required this.isShortRow,
    required this.alerts,
    required this.instructionsPl,
    required this.sectionCounts,
    required this.onNeedleCounts,
    required this.totalStitches,
    required this.deltaStitches,
    required this.cumulativeFrontCm,
    required this.cumulativeBackCm,
    required this.progress,
  });

  final int rowNumber;
  final String phase;
  final String phaseLabelPl;
  final String side;
  final bool isShortRow;
  final List<RowAlert> alerts;
  final List<String> instructionsPl;
  final Map<String, int> sectionCounts;
  final Map<String, int> onNeedleCounts;
  final int totalStitches;
  final int deltaStitches;
  final double cumulativeFrontCm;
  final double cumulativeBackCm;
  final double progress;
}

class SleeveRow {
  const SleeveRow({
    required this.rowNumber,
    required this.phase,
    required this.phaseLabelPl,
    required this.side,
    required this.alerts,
    required this.instructionsPl,
    required this.totalStitches,
    required this.deltaStitches,
    required this.cumulativeCm,
    required this.progress,
  });

  final int rowNumber;
  final String phase;
  final String phaseLabelPl;
  final String side;
  final List<RowAlert> alerts;
  final List<String> instructionsPl;
  final int totalStitches;
  final int deltaStitches;
  final double cumulativeCm;
  final double progress;
}

class DrawInAdjustment {
  const DrawInAdjustment({
    required this.sectionId,
    required this.stitchId,
    required this.baseSts,
    required this.compensatedSts,
    required this.deltaSts,
    required this.pctIncrease,
    required this.cableFlareSts,
    required this.notePl,
  });

  final String sectionId;
  final String stitchId;
  final int baseSts;
  final int compensatedSts;
  final int deltaSts;
  final double pctIncrease;
  final int cableFlareSts;
  final String notePl;
}

class YarnEstimate {
  const YarnEstimate({
    required this.totalMeters,
    required this.primaryNeededSkeins,
    required this.primaryAvailable,
    required this.primaryOk,
    required this.secondaryNeededSkeins,
    required this.secondaryAvailable,
    required this.secondaryOk,
    required this.notePl,
  });

  final int totalMeters;
  final int primaryNeededSkeins;
  final int primaryAvailable;
  final bool primaryOk;
  final int secondaryNeededSkeins;
  final int secondaryAvailable;
  final bool secondaryOk;
  final String notePl;
}

class PatternSummary {
  const PatternSummary({
    required this.garmentType,
    required this.titlePl,
    required this.castOnTotal,
    required this.castOnBreakdownPl,
    required this.effectiveNeckCircCm,
    required this.targetNeckCircCm,
    required this.backDropRows,
    required this.backDropCm,
    required this.frontYokeRows,
    required this.totalYokeRows,
    required this.yokeDepthCm,
    required this.buttonedChestCircCm,
    required this.targetChestCircCm,
    required this.bicepCircCm,
    required this.targetBicepCircCm,
    required this.bodyLengthCm,
    required this.sleeveLengthCm,
    required this.underarmCastOnEach,
    required this.underarmPhaseInfoPl,
    required this.underarmFauxSeamSts,
    required this.drawInAdjustments,
    required this.sleeveRestRows,
    required this.buttonholeRows,
    required this.garterCheckRows,
    required this.raglanLineStyle,
    required this.yarnEstimate,
    this.hatFinalStitches,
    this.hatNegativeEasePct,
    this.hatCrownRows,
  });

  final GarmentType garmentType;
  final String titlePl;
  final int castOnTotal;
  final String castOnBreakdownPl;
  final double effectiveNeckCircCm;
  final double targetNeckCircCm;
  final int backDropRows;
  final double backDropCm;
  final int frontYokeRows;
  final int totalYokeRows;
  final double yokeDepthCm;
  final double buttonedChestCircCm;
  final double targetChestCircCm;
  final double bicepCircCm;
  final double targetBicepCircCm;
  final double bodyLengthCm;
  final double sleeveLengthCm;
  final int underarmCastOnEach;
  final String underarmPhaseInfoPl;
  final int underarmFauxSeamSts;
  final List<DrawInAdjustment> drawInAdjustments;
  final List<int> sleeveRestRows;
  final List<int> buttonholeRows;
  final List<int> garterCheckRows;
  final RaglanLineStyle raglanLineStyle;
  final YarnEstimate yarnEstimate;
  final int? hatFinalStitches;
  final double? hatNegativeEasePct;
  final int? hatCrownRows;
}

class Geometry3D {
  const Geometry3D({
    required this.garmentType,
    required this.raglanLineStyle,
    required this.neckCircCm,
    required this.backDropCm,
    required this.yokeDepthCm,
    required this.chestCircCm,
    required this.hemCircCm,
    required this.bodyLengthCm,
    required this.ribLengthCm,
    required this.bicepCircCm,
    required this.cuffCircCm,
    required this.sleeveLengthCm,
    required this.raglanStripSts,
    required this.raglanStripCm,
    required this.bandWidthCm,
    required this.bandSts,
    required this.hasFrontOpening,
    required this.hasCollarTab,
    required this.hasBomberPockets,
    required this.foldedCuff,
    required this.buttonRows,
    required this.mainStitch,
    required this.sleeveStitch,
    required this.bandStitch,
    required this.motifW,
    required this.motifH,
    required this.gaugeSts,
    required this.gaugeRows,
    required this.totalYokeRows,
    required this.totalRows,
    required this.unIncreasedNeckRows,
    required this.yarnPrimaryColor,
    required this.yarnMohairColor,
    required this.mohairFuzz,
    required this.hatHeadCircCm,
    required this.hatHeightCm,
    required this.hatCrownRows,
    required this.hatFoldedBrim,
  });

  final GarmentType garmentType;
  final RaglanLineStyle raglanLineStyle;
  final double neckCircCm;
  final double backDropCm;
  final double yokeDepthCm;
  final double chestCircCm;
  final double hemCircCm;
  final double bodyLengthCm;
  final double ribLengthCm;
  final double bicepCircCm;
  final double cuffCircCm;
  final double sleeveLengthCm;
  final int raglanStripSts;
  final double raglanStripCm;
  final double bandWidthCm;
  final int bandSts;
  final bool hasFrontOpening;
  final bool hasCollarTab;
  final bool hasBomberPockets;
  final bool foldedCuff;
  final List<int> buttonRows;
  final String mainStitch;
  final String sleeveStitch;
  final String bandStitch;
  final int motifW;
  final int motifH;
  final double gaugeSts;
  final double gaugeRows;
  final int totalYokeRows;
  final int totalRows;
  final int unIncreasedNeckRows;
  final String yarnPrimaryColor;
  final String yarnMohairColor;
  final double mohairFuzz;
  final double hatHeadCircCm;
  final double hatHeightCm;
  final int hatCrownRows;
  final bool hatFoldedBrim;
}

class InvariantCheck {
  const InvariantCheck({
    required this.id,
    required this.passed,
    required this.labelPl,
    required this.detailPl,
  });

  final String id;
  final bool passed;
  final String labelPl;
  final String detailPl;
}

class InvariantsReport {
  const InvariantsReport({required this.allPassed, required this.checks});
  final bool allPassed;
  final List<InvariantCheck> checks;
}

class CompiledPattern {
  const CompiledPattern({
    required this.config,
    required this.summary,
    required this.geometry3d,
    required this.sectionsMeta,
    required this.rows,
    required this.sleeveRows,
    required this.invariants,
  });

  final RaglanConfig config;
  final PatternSummary summary;
  final Geometry3D geometry3d;
  final List<SectionMeta> sectionsMeta;
  final List<CompiledRow> rows;
  final List<SleeveRow> sleeveRows;
  final InvariantsReport invariants;
}

class DiagnosticHypothesis {
  const DiagnosticHypothesis({
    required this.rank,
    required this.type,
    required this.confidence,
    required this.titlePl,
    required this.evidencePl,
    required this.fixWithoutFroggingPl,
  });

  final int rank;
  final String type;
  final String confidence;
  final String titlePl;
  final String evidencePl;
  final String fixWithoutFroggingPl;
}

class RowDiagnosis {
  const RowDiagnosis({
    required this.rowNumber,
    required this.found,
    required this.status,
    required this.expectedTotal,
    required this.expectedSections,
    this.actualTotal,
    required this.actualSections,
    this.diffTotal,
    required this.sectionDiffs,
    required this.phaseLabelPl,
    required this.side,
    required this.instructionsPl,
    required this.alerts,
    required this.needleLayoutPl,
    required this.hypotheses,
    this.messagePl,
  });

  final int rowNumber;
  final bool found;
  final String status; // info | ok | mismatch | not_found
  final int expectedTotal;
  final Map<String, int> expectedSections;
  final int? actualTotal;
  final Map<String, int> actualSections;
  final int? diffTotal;
  final Map<String, int> sectionDiffs;
  final String phaseLabelPl;
  final String side;
  final List<String> instructionsPl;
  final List<RowAlert> alerts;
  final String needleLayoutPl;
  final List<DiagnosticHypothesis> hypotheses;
  final String? messagePl;
}
