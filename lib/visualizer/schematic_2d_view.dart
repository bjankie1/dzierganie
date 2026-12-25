import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../engine/raglan_models.dart';
import '../engine/stitch_catalog.dart';
import 'garment_3d_view.dart';

class Schematic2DView extends StatelessWidget {
  const Schematic2DView({
    super.key,
    required this.pattern,
  });

  final CompiledPattern pattern;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131A24) : const Color(0xFFFDFBF7),
          border: Border.all(
            color: isDark ? const Color(0xFF2B3647) : const Color(0xFFE2DAD0),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: CustomPaint(
          painter: _Schematic2DPainter(pattern: pattern, isDark: isDark),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _Schematic2DPainter extends CustomPainter {
  const _Schematic2DPainter({
    required this.pattern,
    required this.isDark,
  });

  final CompiledPattern pattern;
  final bool isDark;

  String _cm(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')} cm';
  String _sts(double cmVal) => '${(cmVal * pattern.geometry3d.gaugeSts / 10).round()} o.';

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    double fontSize = 10.5,
    FontWeight weight = FontWeight.w500,
    Color? color,
    bool pillBg = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: weight,
          color: color ?? (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B)),
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();

    final rect = Rect.fromCenter(
      center: center,
      width: tp.width + 10,
      height: tp.height + 4,
    );
    if (pillBg) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()
          ..color = (isDark ? const Color(0xFF0F172A) : const Color(0xFFFDFBF7))
              .withValues(alpha: 0.92),
      );
    }
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  void _drawDimLine(
    Canvas canvas,
    Offset a,
    Offset b,
    String label,
    Color color, {
    Offset labelOffset = Offset.zero,
  }) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke;

    final vec = b - a;
    final len = vec.distance;
    if (len < 6) return;
    final dir = vec / len;

    // Dashed line
    const dash = 4.0;
    const gap = 3.0;
    var d = 0.0;
    while (d < len) {
      final dEnd = math.min(len, d + dash);
      canvas.drawLine(a + dir * d, a + dir * dEnd, p);
      d += dash + gap;
    }

    // Small end ticks
    final perp = Offset(-dir.dy, dir.dx) * 3.5;
    canvas.drawLine(a - perp, a + perp, p);
    canvas.drawLine(b - perp, b + perp, p);

    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2) + labelOffset;
    _drawText(canvas, label, mid, fontSize: 9.8, weight: FontWeight.w700, color: color, pillBg: true);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final g = pattern.geometry3d;
    final sum = pattern.summary;
    final primary = parseHexColor(g.yarnPrimaryColor, const Color(0xFF1D8A8A));
    const ragCol = Color(0xFFE76F51);
    const amber = Color(0xFFD97706);
    const ribCol = Color(0xFFC49A6C);
    const bandCol = Color(0xFF2A9D8F);
    final txtCol = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B);
    final mutCol = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final sx = size.width / 880.0;
    final sy = size.height / (g.garmentType == GarmentType.hat ? 350.0 : 390.0);
    final scale = math.min(sx, sy);
    final dx = (size.width - 880.0 * scale) * 0.5;
    final dy = (size.height - (g.garmentType == GarmentType.hat ? 350.0 : 390.0) * scale) * 0.5;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    if (g.garmentType == GarmentType.hat) {
      final hatC = g.hatHeadCircCm * 0.91;
      final h = g.hatHeightCm;
      final brimH = g.hatFoldedBrim ? h * 0.34 : h * 0.22;
      const x0 = 66.0;
      const yBot = 286.0;
      const w = 478.0;
      const hPx = 215.0;
      final brimPx = hPx * (brimH / math.max(1.0, h));
      final yBrim = yBot - brimPx;
      final yTop = yBot - hPx;
      const seg = w / 4.0;

      _drawText(canvas, 'Rozłożony wykrój czapki raglanowej (4 kliny denka)', const Offset(305, 32), fontSize: 13, weight: FontWeight.w700, color: txtCol);
      _drawText(canvas, 'Rzut denka (z góry)', const Offset(716, 32), fontSize: 13, weight: FontWeight.w700, color: txtCol);

      final fillP = Paint()..color = primary.withValues(alpha: 0.16);
      final strokeP = Paint()
        ..color = primary
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      final ragP = Paint()
        ..color = ragCol
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;

      for (var i = 0; i < 4; i++) {
        final lx = x0 + i * seg;
        final cx = lx + seg * 0.5;
        final rx = lx + seg;
        final path = Path()
          ..moveTo(lx, yBrim)
          ..lineTo(lx, yBrim - 58)
          ..quadraticBezierTo(lx + seg * 0.08, yTop + 26, cx - 8, yTop)
          ..lineTo(cx + 8, yTop)
          ..quadraticBezierTo(rx - seg * 0.08, yTop + 26, rx, yBrim - 58)
          ..lineTo(rx, yBrim)
          ..close();
        canvas.drawPath(path, fillP);
        canvas.drawPath(path, strokeP);
        if (i < 3) {
          canvas.drawLine(Offset(rx, yBrim), Offset(rx, yBrim - 64), ragP);
        }
        _drawText(canvas, 'Klin ${i + 1}', Offset(cx, yBrim - 26), fontSize: 10, color: txtCol);
        _drawText(canvas, '${(sum.castOnTotal / 4).round()} o.', Offset(cx, yTop + 42), fontSize: 9.5, color: mutCol);
      }

      final brimRect = Rect.fromLTWH(x0, yBrim, w, brimPx);
      canvas.drawRect(brimRect, Paint()..color = ribCol.withValues(alpha: 0.30));
      canvas.drawRect(brimRect, Paint()..color = ribCol..strokeWidth = 1.6..style = PaintingStyle.stroke);
      if (g.hatFoldedBrim) {
        canvas.drawLine(
          Offset(x0, yBrim + brimPx * 0.5),
          Offset(x0 + w, yBrim + brimPx * 0.5),
          Paint()..color = ribCol..strokeWidth = 1.2,
        );
        _drawText(canvas, 'Podwójnie wywijany ściągacz (${_cm(brimH * 2)})', Offset(x0 + w * 0.5, yBrim + brimPx * 0.76), fontSize: 10.5, color: txtCol);
      } else {
        _drawText(canvas, 'Pojedynczy ściągacz (${_cm(brimH)})', Offset(x0 + w * 0.5, yBrim + brimPx * 0.54), fontSize: 10.5, color: txtCol);
      }

      _drawDimLine(canvas, const Offset(x0, yBot + 22), const Offset(x0 + w, yBot + 22), '${_cm(hatC)} (${sum.castOnTotal} o.)', txtCol);
      _drawDimLine(canvas, Offset(x0 - 28, yTop), const Offset(x0 - 28, yBot), _cm(h), mutCol, labelOffset: const Offset(-8, 0));
      _drawDimLine(canvas, Offset(x0 + w + 26, yTop), Offset(x0 + w + 26, yBrim - 58), '${g.hatCrownRows} rz.', ragCol, labelOffset: const Offset(10, 0));

      const cc = Offset(716, 178);
      canvas.drawCircle(cc, 96, Paint()..color = primary.withValues(alpha: 0.14));
      canvas.drawCircle(cc, 96, Paint()..color = primary..strokeWidth = 2.0..style = PaintingStyle.stroke);
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi * 0.5 + math.pi * 0.25;
        canvas.drawLine(
          Offset(cc.dx + math.cos(a) * 24, cc.dy + math.sin(a) * 24),
          Offset(cc.dx + math.cos(a) * 96, cc.dy + math.sin(a) * 96),
          ragP,
        );
      }
      canvas.drawCircle(cc, 24, Paint()..color = ribCol.withValues(alpha: 0.44));
      canvas.drawCircle(cc, 24, Paint()..color = txtCol..strokeWidth = 1.3..style = PaintingStyle.stroke);
      _drawText(canvas, '8–12 o.', cc, fontSize: 9.2, weight: FontWeight.w700, color: txtCol);
      _drawText(
        canvas,
        'Obwód głowy: ${_cm(g.hatHeadCircCm)} · negative ease ~9% → ${_cm(hatC)} · Reglan: ${g.raglanStripSts} o. · ${getStitch(g.mainStitch).namePl}',
        const Offset(440, 330),
        fontSize: 10.5,
        color: mutCol,
      );
      canvas.restore();
      return;
    }

    // Cardigan / Pullover schematic
    final chestHalf = g.chestCircCm * 0.5;
    final neckW = math.min(chestHalf * 0.58, g.neckCircCm * 0.38);
    final yokeD = g.yokeDepthCm;
    final bodyL = g.bodyLengthCm;
    final ribL = g.ribLengthCm;
    final sc = math.min(2.7, 222.0 / math.max(40.0, yokeD + bodyL));
    const y0 = 66.0;
    final yYoke = y0 + yokeD * sc;
    final yHem = yYoke + bodyL * sc;
    final yRib = yHem - ribL * sc;
    const fX = 188.0;
    const bX = 456.0;
    const sX = 724.0;
    final wHalf = chestHalf * sc * 0.9;
    final nwHalf = neckW * sc * 0.9;
    final bDropPx = math.max(0.0, g.backDropCm * sc * 2.2);
    final underSts = sum.underarmCastOnEach;
    final isKomin = g.unIncreasedNeckRows > 6;
    final bHalf = g.bicepCircCm * 0.5 * sc * 0.95;
    final cHalf = g.cuffCircCm * 0.5 * sc * 0.95;
    const sTop = y0 + 24.0;
    final sLen = math.min(200.0, g.sleeveLengthCm * sc * 1.15);
    final sBot = sTop + sLen;
    final cuffPx = math.min(sLen * 0.28, ribL * sc * (g.foldedCuff ? 1.55 : 1.0));
    final isCurved = g.raglanLineStyle == RaglanLineStyle.curvedCompound;

    final bodyFill = Paint()..color = primary.withValues(alpha: 0.14);
    final bodyStroke = Paint()..color = primary..strokeWidth = 1.8..style = PaintingStyle.stroke;
    final ragP = Paint()..color = ragCol..strokeWidth = 3.2..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final ribFill = Paint()..color = ribCol.withValues(alpha: 0.28);
    final ribStroke = Paint()..color = ribCol..strokeWidth = 1.3..style = PaintingStyle.stroke;

    _drawText(canvas, g.hasFrontOpening ? 'Przód (kardigan z plisami)' : 'Przód (sweter w okrążeniach)', const Offset(fX, 26), fontSize: 12.2, weight: FontWeight.w700, color: txtCol);
    _drawText(canvas, 'Tył i podniesienie karku', const Offset(bX, 26), fontSize: 12.2, weight: FontWeight.w700, color: txtCol);
    _drawText(canvas, 'Rękaw (przekrój na płasko)', const Offset(sX, 26), fontSize: 12.2, weight: FontWeight.w700, color: txtCol);

    // Front silhouette
    final fPath = Path()
      ..moveTo(fX - nwHalf, y0)
      ..quadraticBezierTo(fX, y0 + 18, fX + nwHalf, y0)
      ..lineTo(fX + wHalf, yYoke)
      ..lineTo(fX + wHalf * 0.97, yHem)
      ..lineTo(fX - wHalf * 0.97, yHem)
      ..lineTo(fX - wHalf, yYoke)
      ..close();
    canvas.drawPath(fPath, bodyFill);
    canvas.drawPath(fPath, bodyStroke);

    void drawRaglanLine(double x1, double y1, double x2, double y2, double sign) {
      final path = Path()..moveTo(x1, y1);
      if (isCurved) {
        path.cubicTo(
          _lerp(x1, x2, 0.35) + sign * 9, _lerp(y1, y2, 0.28),
          _lerp(x1, x2, 0.65) - sign * 5, _lerp(y1, y2, 0.72),
          x2, y2,
        );
      } else {
        path.lineTo(x2, y2);
      }
      canvas.drawPath(path, ragP);
    }

    drawRaglanLine(fX - nwHalf, y0, fX - wHalf, yYoke, -1);
    drawRaglanLine(fX + nwHalf, y0, fX + wHalf, yYoke, 1);

    final fRib = Rect.fromLTRB(fX - wHalf * 0.97, yRib, fX + wHalf * 0.97, yHem);
    canvas.drawRect(fRib, ribFill);
    canvas.drawRect(fRib, ribStroke);

    if (g.hasFrontOpening) {
      final pRect = Rect.fromLTWH(fX - 9, y0 + 7, 18, yHem - y0 - 7);
      canvas.drawRect(pRect, Paint()..color = bandCol.withValues(alpha: 0.30));
      canvas.drawRect(pRect, Paint()..color = bandCol..strokeWidth = 1.2..style = PaintingStyle.stroke);
      for (final rn in g.buttonRows.take(8)) {
        final by = _lerp(y0 + 18, yHem - 12, (rn / math.max(1, g.totalRows)).clamp(0.05, 0.95));
        canvas.drawCircle(Offset(fX, by), 3.4, Paint()..color = const Color(0xFF5C4030));
      }
      if (g.hasCollarTab) {
        final cRect = Rect.fromLTWH(fX - nwHalf, y0 - 12, nwHalf * 2 + 12, 12);
        canvas.drawRect(cRect, Paint()..color = bandCol.withValues(alpha: 0.35));
        canvas.drawRect(cRect, Paint()..color = bandCol..strokeWidth = 1.2..style = PaintingStyle.stroke);
        canvas.drawCircle(Offset(fX + nwHalf + 3, y0 - 6), 3.2, Paint()..color = const Color(0xFF5C4030));
      }
    }

    if (g.hasBomberPockets) {
      final pW = wHalf * 0.56;
      final pH = (yRib - yYoke) * 0.44;
      final pr1 = RRect.fromRectAndRadius(Rect.fromLTWH(fX - 11 - pW, yRib - pH - 2, pW, pH), const Radius.circular(4));
      final pr2 = RRect.fromRectAndRadius(Rect.fromLTWH(fX + 11, yRib - pH - 2, pW, pH), const Radius.circular(4));
      canvas.drawRRect(pr1, Paint()..color = primary.withValues(alpha: 0.24));
      canvas.drawRRect(pr1, Paint()..color = bandCol..strokeWidth = 1.3..style = PaintingStyle.stroke);
      canvas.drawRRect(pr2, Paint()..color = primary.withValues(alpha: 0.24));
      canvas.drawRRect(pr2, Paint()..color = bandCol..strokeWidth = 1.3..style = PaintingStyle.stroke);
    }

    if (isKomin) {
      final kRect = Rect.fromLTWH(fX - nwHalf, y0 - 20, nwHalf * 2, 20);
      canvas.drawRect(kRect, Paint()..color = const Color(0xFFE63946).withValues(alpha: 0.28));
      canvas.drawRect(kRect, Paint()..color = const Color(0xFFE63946)..strokeWidth = 1.5..style = PaintingStyle.stroke);
      _drawText(canvas, 'KOMIN (+${g.unIncreasedNeckRows} rz.)', Offset(fX, y0 - 29), fontSize: 9.5, weight: FontWeight.w700, color: const Color(0xFFE63946));
    }

    _drawDimLine(canvas, Offset(fX - wHalf, yHem + 18), Offset(fX + wHalf, yHem + 18), '${_cm(chestHalf)} (${_sts(chestHalf)})', txtCol);
    _drawDimLine(canvas, Offset(fX - wHalf - 28, y0), Offset(fX - wHalf - 28, yYoke), _cm(yokeD), ragCol, labelOffset: const Offset(-6, 0));
    _drawDimLine(canvas, Offset(fX - wHalf - 28, yYoke), Offset(fX - wHalf - 28, yHem), _cm(bodyL), mutCol, labelOffset: const Offset(-6, 0));
    _drawText(canvas, 'mostek: $underSts o.', Offset(fX - wHalf + 42, yYoke - 10), fontSize: 8.8, weight: FontWeight.w700, color: ragCol, pillBg: true);

    // Back silhouette + GSR back drop wedge
    final bPath = Path()
      ..moveTo(bX - nwHalf, y0 - bDropPx)
      ..quadraticBezierTo(bX, y0 - bDropPx - 6, bX + nwHalf, y0 - bDropPx)
      ..lineTo(bX + wHalf, yYoke)
      ..lineTo(bX + wHalf * 0.97, yHem)
      ..lineTo(bX - wHalf * 0.97, yHem)
      ..lineTo(bX - wHalf, yYoke)
      ..close();
    canvas.drawPath(bPath, bodyFill);
    canvas.drawPath(bPath, bodyStroke);

    if (g.backDropCm > 0.2) {
      final dropPath = Path()
        ..moveTo(bX - nwHalf, y0 - bDropPx)
        ..quadraticBezierTo(bX, y0 - bDropPx - 6, bX + nwHalf, y0 - bDropPx)
        ..lineTo(bX + nwHalf + 18, y0 + 18)
        ..lineTo(bX - nwHalf - 18, y0 + 18)
        ..close();
      canvas.drawPath(dropPath, Paint()..color = amber.withValues(alpha: 0.30));
      canvas.drawPath(dropPath, Paint()..color = amber..strokeWidth = 1.3..style = PaintingStyle.stroke);
    }

    drawRaglanLine(bX - nwHalf, y0 - bDropPx, bX - wHalf, yYoke, -1);
    drawRaglanLine(bX + nwHalf, y0 - bDropPx, bX + wHalf, yYoke, 1);
    final bRib = Rect.fromLTRB(bX - wHalf * 0.97, yRib, bX + wHalf * 0.97, yHem);
    canvas.drawRect(bRib, ribFill);
    canvas.drawRect(bRib, ribStroke);

    _drawDimLine(canvas, Offset(bX + nwHalf + 30, y0 - bDropPx), Offset(bX + nwHalf + 30, y0 + 18), '+${_cm(g.backDropCm)}', amber, labelOffset: const Offset(16, 0));
    _drawText(canvas, 'Rzędy skrócone (${sum.backDropRows} rz.)', Offset(bX, y0 + 36), fontSize: 9.5, color: mutCol);
    _drawText(canvas, 'Plecy · ściągacz ${_cm(ribL)}', Offset(bX, yHem + 20), fontSize: 10, color: txtCol);

    // Sleeve flat section (seamless circuit)
    final sPath = Path()
      ..moveTo(sX - bHalf, sTop)
      ..lineTo(sX + bHalf, sTop)
      ..lineTo(sX + cHalf, sBot)
      ..lineTo(sX - cHalf, sBot)
      ..close();
    canvas.drawPath(sPath, bodyFill);
    canvas.drawPath(sPath, bodyStroke);
    final cRect = Rect.fromLTWH(
      sX - cHalf - (g.foldedCuff ? 2 : 0),
      sBot - cuffPx,
      (cHalf + (g.foldedCuff ? 2 : 0)) * 2,
      cuffPx,
    );
    canvas.drawRect(cRect, Paint()..color = ribCol.withValues(alpha: g.foldedCuff ? 0.44 : 0.28));
    canvas.drawRect(cRect, Paint()..color = ribCol..strokeWidth = g.foldedCuff ? 2.0 : 1.3..style = PaintingStyle.stroke);
    if (g.foldedCuff) {
      canvas.drawLine(Offset(sX - cHalf, sBot - cuffPx * 0.5), Offset(sX + cHalf, sBot - cuffPx * 0.5), Paint()..color = ribCol..strokeWidth = 1.2);
      _drawText(canvas, 'Podwójny', Offset(sX, sBot - cuffPx * 0.2), fontSize: 8.6, color: txtCol);
    }

    _drawDimLine(canvas, Offset(sX - bHalf, sTop - 16), Offset(sX + bHalf, sTop - 16), '${_cm(g.bicepCircCm)} (${_sts(g.bicepCircCm)})', txtCol);
    _drawDimLine(canvas, Offset(sX - cHalf, sBot + 18), Offset(sX + cHalf, sBot + 18), '${_cm(g.cuffCircCm)} (${_sts(g.cuffCircCm)})', txtCol);
    _drawDimLine(canvas, Offset(sX + bHalf + 26, sTop), Offset(sX + bHalf + 26, sBot), _cm(g.sleeveLengthCm), mutCol, labelOffset: const Offset(10, 0));
    _drawText(canvas, '+ mostek $underSts o. (bezszwowo)', Offset(sX, sTop + 17), fontSize: 8.6, color: ragCol);

    // Summary bar at bottom
    final bar = RRect.fromRectAndRadius(const Rect.fromLTWH(38, 344, 804, 34), const Radius.circular(8));
    canvas.drawRRect(bar, Paint()..color = primary.withValues(alpha: 0.08));
    canvas.drawRRect(bar, Paint()..color = mutCol.withValues(alpha: 0.25)..strokeWidth = 1.0..style = PaintingStyle.stroke);
    final lineLbl = g.raglanLineStyle == RaglanLineStyle.straightCyclic ? 'prosta' : 'S-curve';
    _drawText(
      canvas,
      'Start: ${sum.castOnTotal} o. · Próbka: ${g.gaugeSts}×${g.gaugeRows} / 10 cm · Dekolt: ${_cm(g.neckCircCm)} · Klatka: ${_cm(g.chestCircCm)} · Linia: $lineLbl · ${getStitch(g.mainStitch).namePl}',
      const Offset(440, 361),
      fontSize: 10.2,
      color: mutCol,
    );

    canvas.restore();
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(covariant _Schematic2DPainter old) {
    return old.pattern != pattern || old.isDark != isDark;
  }
}
