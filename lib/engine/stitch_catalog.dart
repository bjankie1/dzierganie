import 'dart:math' as math;

import 'raglan_models.dart';

int roundHalfUp(double x) {
  if (x >= 0) return (x + 0.5 + 1e-9).floor();
  return -( -x + 0.5 + 1e-9).floor();
}

double roundN(double x, int decimals) {
  final p = math.pow(10, decimals).toDouble();
  return roundHalfUp(x * p) / p;
}

int posMod(int a, int m) {
  if (m <= 0) return 0;
  return ((a % m) + m) % m;
}

int ceilInt(double x) => (x - 1e-9).ceil();

String _plForm(int n, String form1, String form24, String form5) {
  final an = n.abs();
  if (an == 1) return '$n $form1';
  final mod10 = an % 10;
  final mod100 = an % 100;
  if (mod10 >= 2 && mod10 <= 4 && !(mod100 >= 12 && mod100 <= 14)) {
    return '$n $form24';
  }
  return '$n $form5';
}

String plKnit(int n) => _plForm(n, 'prawe', 'prawe', 'prawych');
String plPurl(int n) => _plForm(n, 'lewe', 'lewe', 'lewych');
String plSts(int n) => _plForm(n, 'oczko', 'oczka', 'oczek');
String plRows(int n) => _plForm(n, 'rząd', 'rzędy', 'rzędów');
String plRounds(int n) => _plForm(n, 'okrążenie', 'okrążenia', 'okrążeń');

String m1rText(String side) {
  final verb = (side == 'PS' || side == 'OKR') ? 'prawo' : 'lewo';
  return 'M1R (nitka od tyłu do przodu, przerób przez przednią na $verb)';
}

String m1lText(String side) {
  final verb = (side == 'PS' || side == 'OKR') ? 'prawo' : 'lewo';
  return 'M1L (nitka od przodu do tyłu, przerób przez tylną na $verb)';
}

String _fmtRun(String kind, int count) =>
    kind == 'P' ? plKnit(count) : plPurl(count);

String _joinRuns(List<(String, int)> runs) {
  return runs.where((r) => r.$2 > 0).map((r) => _fmtRun(r.$1, r.$2)).join(', ');
}

const Map<String, StitchSpec> stitchCatalog = {
  'checkerboard': StitchSpec(
    id: 'checkerboard',
    namePl: 'Szachownica (W×H)',
    widthFactor: 1.0,
    heightFactor: 1.0,
    motifW: 3,
    motifH: 4,
    isReversible: true,
    descriptionPl:
        'Naprzemienne kwadraty oczek prawych i lewych o szerokości W i wysokości H. '
        'Na rzędach parzystych (LS) oczka przerabiamy zgodnie ze wzorem z prawej strony.',
  ),
  'stockinette': StitchSpec(
    id: 'stockinette',
    namePl: 'Dżersej gładki',
    widthFactor: 1.0,
    heightFactor: 1.0,
    motifW: 1,
    motifH: 1,
    isReversible: false,
    descriptionPl:
        'Na prawej stronie i w okrążeniach wszystkie oczka prawe, na lewej stronie wszystkie lewe.',
  ),
  'double_moss': StitchSpec(
    id: 'double_moss',
    namePl: 'Podwójny ryż',
    widthFactor: 0.96,
    heightFactor: 1.08,
    motifW: 2,
    motifH: 4,
    isReversible: true,
    descriptionPl:
        'Rytm 1 prawe, 1 lewe powtarzany przez 2 rzędy, potem zmiana faz co 2 rzędy.',
  ),
  'single_moss': StitchSpec(
    id: 'single_moss',
    namePl: 'Pojedynczy ryż',
    widthFactor: 0.98,
    heightFactor: 1.05,
    motifW: 2,
    motifH: 2,
    isReversible: true,
    descriptionPl:
        'Rytm 1 prawe, 1 lewe ze zmianą fazy po każdym rzędzie na prawej stronie.',
  ),
  'cables': StitchSpec(
    id: 'cables',
    namePl: 'Warkocze 8-o. na tle lewych oczek',
    widthFactor: 0.78,
    heightFactor: 1.06,
    motifW: 8,
    motifH: 8,
    isReversible: false,
    descriptionPl:
        'Warkocze 8-oczkowe krzyżowane co 8 rzędów na tle lewych oczek. '
        'Ścieg mocno ściąga poziomo (α_w = 0,78), więc wymaga około +28% więcej oczek niż dżersej.',
  ),
  'garter': StitchSpec(
    id: 'garter',
    namePl: 'Ścieg francuski',
    widthFactor: 0.95,
    heightFactor: 1.18,
    motifW: 1,
    motifH: 2,
    isReversible: true,
    descriptionPl:
        'W rzędach tam i z powrotem same oczka prawe. '
        'Silnie zbity pionowo (α_h = 1,18) — wymaga rzędów wyrównujących na plisie co ok. 10 cm.',
  ),
  'rib_1x1': StitchSpec(
    id: 'rib_1x1',
    namePl: 'Ściągacz 1×1',
    widthFactor: 0.80,
    heightFactor: 1.04,
    motifW: 2,
    motifH: 1,
    isReversible: true,
    descriptionPl: 'Naprzemiennie 1 prawe, 1 lewe.',
  ),
  'rib_2x2': StitchSpec(
    id: 'rib_2x2',
    namePl: 'Ściągacz 2×2',
    widthFactor: 0.76,
    heightFactor: 1.04,
    motifW: 4,
    motifH: 1,
    isReversible: true,
    descriptionPl: 'Naprzemiennie 2 prawe, 2 lewe.',
  ),
  'rib_3x2': StitchSpec(
    id: 'rib_3x2',
    namePl: 'Ściągacz 3×2',
    widthFactor: 0.78,
    heightFactor: 1.03,
    motifW: 5,
    motifH: 1,
    isReversible: true,
    descriptionPl: 'Naprzemiennie 3 prawe, 2 lewe.',
  ),
};

StitchSpec getStitch(String id) =>
    stitchCatalog[id] ?? stitchCatalog['checkerboard']!;

/// Generuje w 100% rozwinięty polski opis oczek bez skrótów z mnożnikami.
String generateStitchText({
  required String stitchId,
  required int count,
  required String side,
  required int phaseOffset,
  required int tierIndex,
  required int motifW,
  required int motifH,
  int localRow = 1,
}) {
  if (count <= 0) return '0 oczek';
  final isRs = side == 'PS' || side == 'OKR';

  if (stitchId == 'stockinette') {
    return isRs ? plKnit(count) : plPurl(count);
  }

  if (stitchId == 'garter') {
    if (side == 'OKR') {
      return localRow % 2 == 1 ? plKnit(count) : plPurl(count);
    }
    return plKnit(count);
  }

  if (stitchId == 'checkerboard') {
    final w = math.max(1, motifW);
    final period = 2 * w;
    final baseFlip = tierIndex % 2 == 1;
    final runs = <(String, int)>[];
    for (var i = 0; i < count; i++) {
      final pos = posMod(phaseOffset + i, period);
      var isKnitRs = pos < w;
      if (baseFlip) isKnitRs = !isKnitRs;
      final st = isRs ? (isKnitRs ? 'P' : 'L') : (isKnitRs ? 'L' : 'P');
      if (runs.isNotEmpty && runs.last.$1 == st) {
        runs[runs.length - 1] = (st, runs.last.$2 + 1);
      } else {
        runs.add((st, 1));
      }
    }
    return _joinRuns(runs);
  }

  if (stitchId == 'double_moss') {
    final flip = ((localRow - 1) ~/ 2) % 2 == 1;
    final runs = <(String, int)>[];
    for (var i = 0; i < count; i++) {
      var isKnitRs = posMod(phaseOffset + i, 2) == 0;
      if (flip) isKnitRs = !isKnitRs;
      final st = isRs ? (isKnitRs ? 'P' : 'L') : (isKnitRs ? 'L' : 'P');
      if (runs.isNotEmpty && runs.last.$1 == st) {
        runs[runs.length - 1] = (st, runs.last.$2 + 1);
      } else {
        runs.add((st, 1));
      }
    }
    return _joinRuns(runs);
  }

  if (stitchId == 'single_moss') {
    final flip = (localRow - 1) % 2 == 1;
    final runs = <(String, int)>[];
    for (var i = 0; i < count; i++) {
      var isKnitRs = posMod(phaseOffset + i, 2) == 0;
      if (flip) isKnitRs = !isKnitRs;
      final st = isRs ? (isKnitRs ? 'P' : 'L') : (isKnitRs ? 'L' : 'P');
      if (runs.isNotEmpty && runs.last.$1 == st) {
        runs[runs.length - 1] = (st, runs.last.$2 + 1);
      } else {
        runs.add((st, 1));
      }
    }
    return _joinRuns(runs);
  }

  if (stitchId == 'rib_1x1' || stitchId == 'rib_2x2' || stitchId == 'rib_3x2') {
    final kp = stitchId == 'rib_1x1'
        ? 1
        : (stitchId == 'rib_2x2' ? 2 : 3);
    final lp = stitchId == 'rib_1x1' ? 1 : 2;
    final period = kp + lp;
    final runs = <(String, int)>[];
    for (var i = 0; i < count; i++) {
      final isKnitRs = posMod(phaseOffset + i, period) < kp;
      final st = isRs ? (isKnitRs ? 'P' : 'L') : (isKnitRs ? 'L' : 'P');
      if (runs.isNotEmpty && runs.last.$1 == st) {
        runs[runs.length - 1] = (st, runs.last.$2 + 1);
      } else {
        runs.add((st, 1));
      }
    }
    return _joinRuns(runs);
  }

  if (stitchId == 'cables') {
    if (count < 8) return isRs ? plPurl(count) : plKnit(count);
    const unit = 10;
    final isCrossRow = isRs && ((localRow - 1) % math.max(1, motifH) == 4);
    var numCables = math.max(1, (count + 2) ~/ unit);
    while (numCables > 1 && numCables * 8 + (numCables - 1) * 2 > count) {
      numCables -= 1;
    }
    final panelWidth = numCables * 8 + (numCables - 1) * 2;
    final rem = count - panelWidth;
    final leftPad = rem ~/ 2;
    final rightPad = rem - leftPad;

    final bg = isRs ? 'L' : 'P';
    final fg = isRs ? 'P' : 'L';
    final parts = <String>[];
    if (leftPad > 0) parts.add(_fmtRun(bg, leftPad));
    for (var c = 0; c < numCables; c++) {
      if (isCrossRow) {
        final direction = c % 2 == 0 ? 'w prawo' : 'w lewo';
        final posDp = c % 2 == 0 ? 'z tyłu' : 'z przodu';
        parts.add(
          'warkocz 8-o. $direction — 4 oczka na drut pomocniczy $posDp, '
          '4 prawe, 4 prawe z drutu pomocniczego',
        );
      } else {
        parts.add(_fmtRun(fg, 8));
      }
      if (c < numCables - 1) parts.add(_fmtRun(bg, 2));
    }
    if (rightPad > 0) parts.add(_fmtRun(bg, rightPad));
    return parts.join(', ');
  }

  return isRs ? plKnit(count) : plPurl(count);
}

String raglanStripText(int stripSts, String side, String style) {
  final isRs = side == 'PS' || side == 'OKR';
  if (style == 'twisted') {
    if (isRs) {
      if (stripSts == 1) return '1 prawe przekręcone';
      return stripSts >= 5
          ? '${plKnit(stripSts)} przekręconych'
          : '${plKnit(stripSts)} przekręcone';
    }
    if (stripSts == 1) return '1 lewe przekręcone';
    return stripSts >= 5
        ? '${plPurl(stripSts)} przekręconych'
        : '${plPurl(stripSts)} przekręcone';
  }
  if (style == 'purl_framed' && stripSts >= 3) {
    final inner = stripSts - 2;
    return isRs
        ? '1 lewe, ${plKnit(inner)}, 1 lewe'
        : '1 prawe, ${plPurl(inner)}, 1 prawe';
  }
  return isRs ? plKnit(stripSts) : plPurl(stripSts);
}

String bandText({
  required int bandSts,
  required int sepSts,
  required String bandStitch,
  required String side,
  required bool isRightBand,
  String? markerLabel,
}) {
  if (side == 'PS') {
    final mainTxt = generateStitchText(
      stitchId: bandStitch,
      count: bandSts,
      side: side,
      phaseOffset: 0,
      tierIndex: 0,
      motifW: 1,
      motifH: 2,
      localRow: 1,
    );
    final sepTxt = sepSts > 0
        ? (sepSts == 1 ? '1 prawe przekręcone' : '${plKnit(sepSts)} przekręcone')
        : '';
    if (isRightBand) {
      var txt = sepSts > 0 ? '$mainTxt, $sepTxt (oddzielające)' : mainTxt;
      if (markerLabel != null) txt += ' -> przełóż marker $markerLabel';
      return txt;
    }
    return sepSts > 0 ? '$sepTxt (oddzielające), $mainTxt' : mainTxt;
  }

  final mainTxt = generateStitchText(
    stitchId: bandStitch,
    count: bandSts,
    side: side,
    phaseOffset: 0,
    tierIndex: 0,
    motifW: 1,
    motifH: 2,
    localRow: 2,
  );
  final sepTxt = sepSts > 0
      ? (sepSts == 1 ? '1 lewe przekręcone' : '${plPurl(sepSts)} przekręcone')
      : '';
  if (!isRightBand) {
    var txt = sepSts > 0 ? '$mainTxt, $sepTxt (oddzielające)' : mainTxt;
    if (markerLabel != null) txt += ' -> przełóż marker $markerLabel';
    return txt;
  }
  return sepSts > 0 ? '$sepTxt (oddzielające), $mainTxt' : mainTxt;
}
