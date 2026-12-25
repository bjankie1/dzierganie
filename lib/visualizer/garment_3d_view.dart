import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../engine/raglan_models.dart';

enum CameraPreset3D {
  front('Przód', 0.16, 0.12, 3.55),
  back('Tył / Kark', math.pi + 0.16, 0.14, 3.55),
  side('Bok / Raglan', math.pi * 0.5, 0.10, 3.65),
  top('Góra / Dekolt', 0.0, 1.18, 3.35);

  const CameraPreset3D(this.labelPl, this.yaw, this.pitch, this.dist);
  final String labelPl;
  final double yaw;
  final double pitch;
  final double dist;
}

Color parseHexColor(String hex, Color fallback) {
  final clean = hex.trim().replaceAll('#', '');
  if (clean.length == 3) {
    final expanded =
        '${clean[0]}${clean[0]}${clean[1]}${clean[1]}${clean[2]}${clean[2]}';
    final val = int.tryParse(expanded, radix: 16);
    if (val != null) return Color(0xFF000000 | val);
  } else if (clean.length == 6) {
    final val = int.tryParse(clean, radix: 16);
    if (val != null) return Color(0xFF000000 | val);
  }
  return fallback;
}

class Garment3DView extends StatefulWidget {
  const Garment3DView({
    super.key,
    required this.geometry,
    this.xRay = false,
    this.showButtons = true,
    this.showSleeves = true,
    this.autoRotate = true,
    this.activeRowProgress = -1.0,
    this.cameraPreset,
    this.cameraRevision = 0,
    this.onUserInteract,
  });

  final Geometry3D geometry;
  final bool xRay;
  final bool showButtons;
  final bool showSleeves;
  final bool autoRotate;
  final double activeRowProgress;
  final CameraPreset3D? cameraPreset;
  final int cameraRevision;
  final VoidCallback? onUserInteract;

  @override
  State<Garment3DView> createState() => _Garment3DViewState();
}

class _Garment3DViewState extends State<Garment3DView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  late _GarmentMesh _mesh;

  double _yaw = 0.22;
  double _pitch = 0.14;
  double _dist = 3.55;
  double _targetYaw = 0.22;
  double _targetPitch = 0.14;
  double _targetDist = 3.55;

  bool _dragging = false;
  double _scaleBaseDist = 3.55;
  Offset _lastFocal = Offset.zero;
  double _elapsed = 0.0;
  DateTime _lastTick = DateTime.now();

  @override
  void initState() {
    super.initState();
    _mesh = _buildGarmentMesh(widget.geometry);
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(_onTick);
    _ticker.repeat();
  }

  void _onTick() {
    final now = DateTime.now();
    final dt = (now.difference(_lastTick).inMicroseconds / 1e6).clamp(
      0.0,
      0.05,
    );
    _lastTick = now;
    _elapsed += dt;

    var changed = false;
    if (!_dragging && widget.autoRotate) {
      _targetYaw += dt * 0.26;
      changed = true;
    }
    final dy = _targetYaw - _yaw;
    final dp = _targetPitch - _pitch;
    final dd = _targetDist - _dist;
    if (dy.abs() > 0.0005 || dp.abs() > 0.0005 || dd.abs() > 0.0005) {
      final k = (dt * 9.0).clamp(0.05, 0.35);
      _yaw += dy * k;
      _pitch += dp * k;
      _dist += dd * k;
      changed = true;
    }
    if (widget.activeRowProgress >= 0 || _mesh.isKomin) {
      changed = true;
    }
    if (changed && mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant Garment3DView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_meshKey(oldWidget.geometry) != _meshKey(widget.geometry)) {
      _mesh = _buildGarmentMesh(widget.geometry);
    }
    if (widget.cameraPreset != null &&
        (oldWidget.cameraRevision != widget.cameraRevision ||
            oldWidget.cameraPreset != widget.cameraPreset)) {
      final p = widget.cameraPreset!;
      _targetYaw = p.yaw;
      _targetPitch = p.pitch;
      _targetDist = p.dist;
    }
  }

  String _meshKey(Geometry3D g) {
    return '${g.garmentType.id}|${g.raglanLineStyle.id}|${g.neckCircCm}|${g.backDropCm}|'
        '${g.yokeDepthCm}|${g.chestCircCm}|${g.hemCircCm}|${g.bodyLengthCm}|${g.ribLengthCm}|'
        '${g.bicepCircCm}|${g.cuffCircCm}|${g.sleeveLengthCm}|${g.raglanStripSts}|${g.bandSts}|'
        '${g.hasFrontOpening}|${g.hasCollarTab}|${g.hasBomberPockets}|${g.foldedCuff}|'
        '${g.buttonRows.join(",")}|${g.unIncreasedNeckRows}|${g.hatHeadCircCm}|${g.hatHeightCm}|'
        '${g.hatFoldedBrim}|${g.gaugeSts}|${g.gaugeRows}';
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Listener(
        onPointerSignal: (event) {
          if (event is PointerScrollEvent) {
            setState(() {
              _targetDist = (_targetDist * (event.scrollDelta.dy > 0 ? 1.09 : 0.92))
                  .clamp(2.0, 6.2);
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: (details) {
            _dragging = true;
            _scaleBaseDist = _targetDist;
            _lastFocal = details.localFocalPoint;
            widget.onUserInteract?.call();
          },
          onScaleUpdate: (details) {
            setState(() {
              if ((details.scale - 1.0).abs() > 0.01) {
                _targetDist = (_scaleBaseDist / details.scale).clamp(2.0, 6.2);
              }
              final delta = details.localFocalPoint - _lastFocal;
              _lastFocal = details.localFocalPoint;
              _targetYaw -= delta.dx * 0.011;
              _targetPitch = (_targetPitch + delta.dy * 0.009).clamp(-1.05, 1.32);
            });
          },
          onScaleEnd: (_) {
            _dragging = false;
          },
          child: CustomPaint(
            painter: _Garment3DPainter(
              mesh: _mesh,
              geometry: widget.geometry,
              yaw: _yaw,
              pitch: _pitch,
              dist: _dist,
              xRay: widget.xRay,
              showButtons: widget.showButtons,
              showSleeves: widget.showSleeves,
              activeRowProgress: widget.activeRowProgress,
              isDark: isDark,
              time: _elapsed,
            ),
            child: Stack(
              children: [
                if (_mesh.isKomin)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD64545).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Symulacja błędu: „komin” (+${widget.geometry.unIncreasedNeckRows} rz. bez M1)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 10,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (isDark ? Colors.black : Colors.white).withValues(
                        alpha: 0.58,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      widget.geometry.garmentType == GarmentType.hat
                          ? 'Przeciągnij, aby obrócić · kółko/szczypnięcie: zoom'
                          : (widget.geometry.raglanLineStyle ==
                                    RaglanLineStyle.straightCyclic
                                ? 'Linia prosta (cykliczna) · przeciągnij, aby obrócić'
                                : 'Linia S-curve (2 fazy) · przeciągnij, aby obrócić'),
                      style: TextStyle(
                        fontSize: 10.5,
                        color: isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF334155),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ==================== 3D Vector & Mesh Structures ==================== */

class _V3 {
  const _V3(this.x, this.y, this.z);
  final double x, y, z;

  _V3 operator +(_V3 o) => _V3(x + o.x, y + o.y, z + o.z);
  _V3 operator -(_V3 o) => _V3(x - o.x, y - o.y, z - o.z);
  _V3 operator *(double s) => _V3(x * s, y * s, z * s);

  double dot(_V3 o) => x * o.x + y * o.y + z * o.z;
  _V3 cross(_V3 o) => _V3(
    y * o.z - z * o.y,
    z * o.x - x * o.z,
    x * o.y - y * o.x,
  );
  double get len => math.sqrt(x * x + y * y + z * z);
  _V3 norm() {
    final l = len;
    return l > 1e-6 ? _V3(x / l, y / l, z / l) : const _V3(0, 1, 0);
  }
}

class _Vertex {
  _Vertex({
    required this.p,
    required this.n,
    required this.u,
    required this.v,
    required this.zone,
    required this.prog,
    required this.ao,
    required this.hint,
  });

  _V3 p;
  _V3 n;
  final double u;
  final double v;
  final int zone; // 0=body, 1=sleeve, 2=raglan, 3=band/flap, 4=rib, 5=backDrop/komin, 6=button
  final double prog;
  final double ao;
  final _V3 hint;
}

class _Tri {
  const _Tri({
    required this.a,
    required this.b,
    required this.c,
    required this.group,
  });
  final int a, b, c;
  final String group; // body | sleeves | buttons
}

class _GarmentMesh {
  const _GarmentMesh({
    required this.vertices,
    required this.tris,
    required this.isKomin,
  });
  final List<_Vertex> vertices;
  final List<_Tri> tris;
  final bool isKomin;
}

double _lerp(double a, double b, double t) => a + (b - a) * t;
double _sign(double x) => x < 0 ? -1.0 : (x > 0 ? 1.0 : 0.0);

List<double> _seUnit(double th, double asp, double p) {
  final c = math.cos(th);
  final s = math.sin(th);
  final e = 2.0 / p;
  return [_sign(c) * math.pow(c.abs(), e) * asp, _sign(s) * math.pow(s.abs(), e)];
}

List<double> _seRadii(double circ, double asp, double p) {
  double per = 0;
  var prev = _seUnit(0, asp, p);
  for (var i = 1; i <= 28; i++) {
    final cur = _seUnit((i / 28.0) * math.pi * 2, asp, p);
    per += math.sqrt(
      math.pow(cur[0] - prev[0], 2) + math.pow(cur[1] - prev[1], 2),
    );
    prev = cur;
  }
  final sc = circ / (per > 1e-6 ? per : 1.0);
  return [asp * sc, sc];
}

List<double> _sePos(double th, double rx, double rz, double p) {
  final c = math.cos(th);
  final s = math.sin(th);
  final e = 2.0 / p;
  return [_sign(c) * math.pow(c.abs(), e) * rx, _sign(s) * math.pow(s.abs(), e) * rz];
}

class _MeshBuilder {
  final List<_Vertex> verts = [];
  final List<_Tri> tris = [];
  String curGroup = 'body';

  void begin(String group) => curGroup = group;

  void grid(
    int rows,
    int cols,
    _Vertex Function(double rv, double cv, int ri, int ci) sample, {
    bool closeU = false,
    bool flip = false,
  }) {
    final base = verts.length;
    final stride = cols + 1;
    for (var r = 0; r <= rows; r++) {
      for (var c = 0; c <= cols; c++) {
        verts.add(sample(r / rows, c / cols, r, c));
      }
    }

    var votes = 0.0;
    for (var r = 0; r <= rows; r++) {
      for (var c = 0; c <= cols; c++) {
        final cl = c > 0 ? c - 1 : (closeU ? cols - 1 : 0);
        final cr = c < cols ? c + 1 : (closeU ? 1 : cols);
        final r0 = math.max(0, r - 1);
        final r1 = math.min(rows, r + 1);
        final pL = verts[base + r * stride + cl].p;
        final pR = verts[base + r * stride + cr].p;
        final pD = verts[base + r0 * stride + c].p;
        final pU = verts[base + r1 * stride + c].p;
        final tu = pR - pL;
        final tv = pU - pD;
        var n = flip ? tu.cross(tv) : tv.cross(tu);
        final idx = base + r * stride + c;
        n = n.len < 1e-6 ? verts[idx].hint.norm() : n.norm();
        votes += n.dot(verts[idx].hint);
        verts[idx].n = n;
      }
    }

    var flipAuto = flip;
    if (votes < 0) {
      flipAuto = !flipAuto;
      for (var i = base; i < base + (rows + 1) * stride; i++) {
        verts[i].n = verts[i].n * -1;
      }
    }

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final a = base + r * stride + c;
        final b = a + 1;
        final d = a + stride;
        final e = d + 1;
        if (flipAuto) {
          tris.add(_Tri(a: a, b: b, c: d, group: curGroup));
          tris.add(_Tri(a: b, b: e, c: d, group: curGroup));
        } else {
          tris.add(_Tri(a: a, b: d, c: b, group: curGroup));
          tris.add(_Tri(a: b, b: d, c: e, group: curGroup));
        }
      }
    }
  }

  void ribbon(
    ({ _V3 p, _V3 n, _V3 side }) Function(double s) ptsFn,
    double Function(double s) widthFn,
    double Function(double s) thickFn,
    int rows,
    int cols,
    double uvU,
    double uvV,
    int zone,
    double Function(double s) progFn, {
    double aoEdge = 0.74,
  }) {
    grid(rows, cols, (s, c, _, _) {
      final inf = ptsFn(s);
      final w = widthFn(s);
      final a = (c - 0.5) * 2.0;
      final prof = math.pow(
        math.max(0.0, 1.0 - math.pow(a.abs(), 3.6).toDouble()),
        0.45,
      ).toDouble();
      return _Vertex(
        p: inf.p + inf.side * (a * w * 0.5) + inf.n * (prof * thickFn(s)),
        n: inf.n,
        hint: inf.n,
        u: c * w * uvU,
        v: s * uvV,
        zone: zone,
        prog: progFn(s),
        ao: _lerp(aoEdge, 1.0, prof),
      );
    });
  }

  void disc(
    _V3 center,
    _V3 normal,
    double radius,
    double thickness,
    double uvScale,
    int zone,
    double prog,
  ) {
    final n = normal.norm();
    final ref = n.y.abs() < 0.9 ? const _V3(0, 1, 0) : const _V3(1, 0, 0);
    final t = ref.cross(n).norm();
    final b = n.cross(t);
    grid(
      3,
      10,
      (vr, vc, _, _) {
        final th = vc * math.pi * 2;
        final r = vr < 0.4
            ? radius * _lerp(0.92, 1.0, vr / 0.4)
            : radius * _lerp(1.0, 0.02, (vr - 0.4) / 0.6);
        final h = vr < 0.4
            ? thickness * _lerp(0.15, 0.92, vr / 0.4)
            : thickness * _lerp(0.92, 0.82, (vr - 0.4) / 0.6);
        return _Vertex(
          p: center + t * (math.cos(th) * r) + b * (math.sin(th) * r) + n * h,
          n: n,
          hint: n,
          u: math.cos(th) * r * uvScale,
          v: math.sin(th) * r * uvScale,
          zone: zone,
          prog: prog,
          ao: vr < 0.25 ? 0.78 : 1.0,
        );
      },
      closeU: true,
    );
  }

  _GarmentMesh finalize(bool isKomin) {
    var mnX = 1e9, mnY = 1e9, mnZ = 1e9;
    var mxX = -1e9, mxY = -1e9, mxZ = -1e9;
    for (final v in verts) {
      if (v.p.x < mnX) mnX = v.p.x;
      if (v.p.x > mxX) mxX = v.p.x;
      if (v.p.y < mnY) mnY = v.p.y;
      if (v.p.y > mxY) mxY = v.p.y;
      if (v.p.z < mnZ) mnZ = v.p.z;
      if (v.p.z > mxZ) mxZ = v.p.z;
    }
    final cx = (mnX + mxX) * 0.5;
    final cy = (mnY + mxY) * 0.5;
    final cz = (mnZ + mxZ) * 0.5;
    final span = math.max(mxX - mnX, math.max(mxY - mnY, mxZ - mnZ));
    final sc = 1.92 / (span > 1e-4 ? span : 1.0);
    for (final v in verts) {
      v.p = _V3((v.p.x - cx) * sc, (v.p.y - cy) * sc, (v.p.z - cz) * sc);
    }
    return _GarmentMesh(vertices: verts, tris: tris, isKomin: isKomin);
  }
}

class _RingSpec {
  _RingSpec({
    required this.y,
    required this.rx,
    required this.rz,
    required this.p,
    required this.zone,
    required this.scoopW,
    required this.ao,
    required this.circ,
    required this.vCm,
    this.isYoke = false,
    this.sYoke = 0,
  });
  final double y, rx, rz, p, scoopW, ao, circ, vCm, sYoke;
  final int zone;
  final bool isYoke;
}

_GarmentMesh _buildGarmentMesh(Geometry3D g) {
  final mb = _MeshBuilder();
  final stsCm = math.max(0.5, g.gaugeSts / 10.0);
  final rowsCm = math.max(0.5, g.gaugeRows / 10.0);
  final isKomin = g.unIncreasedNeckRows > 6;

  if (g.garmentType == GarmentType.hat) {
    final hatC = g.hatHeadCircCm * 0.91;
    final h = math.max(15.0, g.hatHeightCm);
    final brimH = g.hatFoldedBrim ? h * 0.36 : h * 0.22;
    final crownH = h * 0.36;
    final bodyTop = h - crownH;
    final baseR = hatC / (math.pi * 2);

    double radAt(double y) {
      if (y < brimH) return baseR * (g.hatFoldedBrim ? 1.015 : 0.96);
      if (y <= bodyTop) {
        return _lerp(baseR * 0.99, baseR * 0.97, (y - brimH) / math.max(1.0, bodyTop - brimH));
      }
      final t = ((y - bodyTop) / math.max(1.0, crownH)).clamp(0.0, 1.0);
      return math.max(0.55, baseR * 0.97 * math.pow(math.cos(t * math.pi * 0.49), 0.72).toDouble());
    }

    mb.begin('body');
    mb.grid(
      18,
      28,
      (v, u, _, _) {
        final y = _lerp(brimH - 0.5, h, v);
        final th = u * math.pi * 2;
        final r = radAt(y) * (1.0 + 0.012 * math.sin(th * 4));
        final c = math.cos(th);
        final sn = math.sin(th);
        return _Vertex(
          p: _V3(c * r, y, sn * r),
          n: _V3(c, y > bodyTop ? 0.55 : 0, sn).norm(),
          hint: _V3(c, y > bodyTop ? 0.55 : 0, sn),
          u: u * hatC * stsCm,
          v: y * rowsCm,
          zone: 0,
          prog: (y / h).clamp(0.0, 1.0),
          ao: v > 0.92 ? _lerp(1.0, 0.74, (v - 0.92) / 0.08) : (y < brimH + 0.6 ? 0.82 : 1.0),
        );
      },
      closeU: true,
    );

    mb.grid(
      g.hatFoldedBrim ? 7 : 4,
      28,
      (v, u, _, _) {
        final th = u * math.pi * 2;
        final c = math.cos(th);
        final sn = math.sin(th);
        double y, r, ao = 1.0;
        if (g.hatFoldedBrim) {
          if (v < 0.22) {
            final k = v / 0.22;
            y = _lerp(brimH * 0.08, 0, k);
            r = baseR * _lerp(0.95, 1.05, k);
            ao = _lerp(0.64, 0.9, k);
          } else if (v < 0.82) {
            final k = (v - 0.22) / 0.6;
            y = k * brimH;
            r = baseR * (1.09 + 0.04 * math.sin(k * math.pi));
            ao = _lerp(0.9, 1.0, math.sin(k * math.pi));
          } else {
            final k = (v - 0.82) / 0.18;
            y = _lerp(brimH, brimH - 0.55, k);
            r = baseR * _lerp(1.06, 0.97, k);
            ao = _lerp(0.96, 0.74, k);
          }
        } else {
          y = v * brimH;
          r = baseR * (0.985 + 0.015 * math.sin(v * math.pi));
          ao = (v < 0.15 || v > 0.88) ? 0.82 : 1.0;
        }
        return _Vertex(
          p: _V3(c * r, y, sn * r),
          n: _V3(c, 0, sn),
          hint: _V3(c, 0, sn),
          u: u * hatC * stsCm,
          v: y * rowsCm * 1.04,
          zone: 4,
          prog: (y / h).clamp(0.0, 1.0),
          ao: ao,
        );
      },
      closeU: true,
    );

    final stripW = math.max(1.2, g.raglanStripCm);
    for (var i = 0; i < 4; i++) {
      final th = i * math.pi * 0.5 + math.pi * 0.25;
      final c = math.cos(th);
      final sn = math.sin(th);
      mb.ribbon(
        (s) {
          final y = _lerp(brimH - 0.1, h - 0.1, s);
          final r = radAt(y);
          final dr = radAt(_lerp(brimH - 0.1, h - 0.1, math.min(1.0, s + 0.02))) - r;
          return (
            p: _V3(c * r, y, sn * r),
            n: _V3(c * (h - brimH) * 0.02, -dr, sn * (h - brimH) * 0.02).norm(),
            side: _V3(-sn, 0, c),
          );
        },
        (s) => _lerp(stripW, stripW * 0.45, math.pow(s, 2.2).toDouble()),
        (_) => 0.45,
        14,
        2,
        stsCm,
        (h - brimH) * rowsCm,
        2,
        (s) => (_lerp(brimH, h, s) / h).clamp(0.0, 1.0),
      );
    }
    mb.disc(_V3(0, h - 0.12, 0), const _V3(0, 1, 0), 0.9, 0.34, stsCm, 2, 1.0);
    return mb.finalize(false);
  }

  final open = g.hasFrontOpening;
  final neckC = math.max(34.0, g.neckCircCm);
  final chestC = math.max(neckC + 18.0, g.chestCircCm);
  final hemC = math.max(55.0, g.hemCircCm);
  final yokeD = math.max(12.0, g.yokeDepthCm);
  final bodyL = math.max(18.0, g.bodyLengthCm);
  final ribL = g.ribLengthCm.clamp(2.5, bodyL * 0.45);
  final straightL = bodyL - ribL;
  final backDrop = math.max(0.0, g.backDropCm);
  final kominH = isKomin ? ((g.unIncreasedNeckRows - 6) * 0.42 + 3.0).clamp(3.0, 10.5) : 0.0;
  final bicepC = math.max(20.0, g.bicepCircCm);
  final cuffC = math.max(14.0, g.cuffCircCm);
  final sleeveL = math.max(22.0, g.sleeveLengthCm);
  final bandW = open ? math.max(2.8, g.bandWidthCm) : 0.0;
  final stripW = math.max(1.2, g.raglanStripCm);
  final isCurved = g.raglanLineStyle == RaglanLineStyle.curvedCompound;

  final yTopRef = yokeD + backDrop * 0.58 + kominH;
  final yBotRef = -bodyL;
  double progAtY(double y) => ((yTopRef - y) / math.max(1.0, yTopRef - yBotRef)).clamp(0.0, 1.0);

  double neckScoop(double th) {
    final f = math.sin(th);
    return backDrop * 0.58 * math.pow(math.max(0.0, -f), 1.05).toDouble() -
        (math.max(backDrop, 1.4) * 0.65 + 0.8) *
            math.pow(math.max(0.0, f), 1.45).toDouble();
  }

  ({ double yBase, double circ, double aspect, double p }) yokeProf(double s) {
    final curveMod = isCurved ? (1.0 + 0.075 * math.sin(s * math.pi)) : (1.0 + 0.032 * math.sin(s * math.pi));
    return (
      yBase: yokeD * (1.0 - s),
      circ: _lerp(neckC, chestC, math.pow(s, isCurved ? 0.56 : 0.66).toDouble()) * curveMod,
      aspect: _lerp(1.36, 1.92, math.pow(s, 0.72).toDouble()),
      p: _lerp(2.25, 2.9, s),
    );
  }

  final openGapRad = open ? math.min(0.08, (bandW * 0.18) / math.max(8.0, chestC / (math.pi * 2))) : 0.0;
  final thStart = open ? math.pi * 0.5 + openGapRad : math.pi * 0.5;
  final thSpan = math.pi * 2 - (open ? openGapRad * 2 : 0.0);

  final rings = <_RingSpec>[];
  if (isKomin) {
    final kr = _seRadii(neckC * 0.94, 1.32, 2.2);
    for (var i = 0; i < 3; i++) {
      rings.add(_RingSpec(
        y: yokeD + kominH * (1 - i / 2.0),
        rx: kr[0],
        rz: kr[1],
        p: 2.2,
        zone: 5,
        scoopW: 1.0,
        ao: i == 0 ? 0.78 : 1.0,
        circ: neckC * 0.94,
        vCm: (i / 2.0) * kominH,
      ));
    }
  }
  for (var i = 0; i <= 11; i++) {
    final s = i / 11.0;
    final pr = yokeProf(s);
    final rr = _seRadii(pr.circ, pr.aspect, pr.p);
    rings.add(_RingSpec(
      y: pr.yBase,
      rx: rr[0],
      rz: rr[1],
      p: pr.p,
      zone: 0,
      scoopW: 1.0 - math.pow(s, 1.25).toDouble(),
      ao: i == 0 ? 0.86 : 1.0,
      circ: pr.circ,
      vCm: kominH + s * yokeD,
      isYoke: true,
      sYoke: s,
    ));
  }
  for (var i = 1; i <= 6; i++) {
    final s = i / 6.0;
    final circ = _lerp(chestC, chestC * 0.98, s);
    final rr = _seRadii(circ, 1.92, 2.92);
    rings.add(_RingSpec(
      y: -s * straightL,
      rx: rr[0],
      rz: rr[1],
      p: 2.92,
      zone: 0,
      scoopW: 0,
      ao: 1.0,
      circ: circ,
      vCm: kominH + yokeD + s * straightL,
    ));
  }
  for (var i = 1; i <= 4; i++) {
    final s = i / 4.0;
    final circ = _lerp(chestC * 0.98, hemC, math.pow(s, 0.78).toDouble()) * (i == 4 ? 0.965 : 1.0);
    final rr = _seRadii(circ, 1.88, 2.86);
    rings.add(_RingSpec(
      y: -straightL - s * ribL,
      rx: rr[0],
      rz: rr[1],
      p: 2.86,
      zone: 4,
      scoopW: 0,
      ao: i == 4 ? 0.74 : 1.0,
      circ: circ,
      vCm: kominH + yokeD + straightL + s * ribL,
    ));
  }

  _V3 bodyPt(_RingSpec rg, double th) {
    final xz = _sePos(th, rg.rx, rg.rz, rg.p);
    return _V3(xz[0], rg.y + neckScoop(th) * rg.scoopW, xz[1]);
  }

  mb.begin('body');
  mb.grid(
    rings.length - 1,
    30,
    (rv, cv, ri, _) {
      final rg = rings[ri];
      final th = thStart + cv * thSpan;
      final p = bodyPt(rg, th);
      var zone = rg.zone;
      if (zone == 0 &&
          rg.isYoke &&
          backDrop > 0.25 &&
          rg.sYoke < 0.28 &&
          rg.sYoke < 0.09 + 0.17 * ((-math.sin(th) + 0.35) * 1.15).clamp(0.0, 1.0)) {
        zone = 5;
      }
      return _Vertex(
        p: p,
        n: _V3(p.x, 0, p.z).norm(),
        hint: _V3(p.x, 0, p.z),
        u: cv * rg.circ * stsCm,
        v: rg.vCm * rowsCm * (zone == 4 ? 1.04 : 1.0),
        zone: zone,
        prog: progAtY(p.y),
        ao: rg.ao * (open && math.min(cv, 1 - cv) < 0.05 ? 0.8 : 1.0),
      );
    },
    closeU: !open,
    flip: true,
  );

  // Inner neck depth rim
  final nr0 = rings.first;
  mb.grid(
    1,
    24,
    (rv, cv, _, _) {
      final th = thStart + cv * thSpan;
      final po = bodyPt(nr0, th);
      return _Vertex(
        p: _V3(po.x * _lerp(1, 0.88, rv), po.y - rv * 2.4, po.z * _lerp(1, 0.88, rv)),
        n: _V3(-po.x, 0.1, -po.z).norm(),
        hint: _V3(-po.x, 0.1, -po.z),
        u: cv * neckC * stsCm,
        v: rv * 2.4 * rowsCm,
        zone: open ? 3 : 4,
        prog: progAtY(po.y),
        ao: _lerp(0.84, 0.34, rv),
      );
    },
    closeU: !open,
  );

  // 4 raised symmetrical raglan strips (straight vs gently S-curved compound!)
  const strips = [
    (math.pi * 0.5 - 0.88, -0.26),
    (-math.pi * 0.5 + 0.88, 0.26),
    (-math.pi * 0.5 - 0.88, -0.26),
    (math.pi * 0.5 + 0.88, 0.26),
  ];
  for (final (th0, shift) in strips) {
    mb.ribbon(
      (s) {
        final pr = yokeProf(s);
        final rr = _seRadii(pr.circ, pr.aspect, pr.p);
        final sCurveOffset = isCurved ? (math.sin(s * math.pi * 2) * 0.11 * shift.sign) : 0.0;
        final th = th0 + shift * s + sCurveOffset;
        final rg = _RingSpec(
          y: pr.yBase,
          rx: rr[0],
          rz: rr[1],
          p: pr.p,
          zone: 2,
          scoopW: 1.0 - math.pow(s, 1.25).toDouble(),
          ao: 1.0,
          circ: pr.circ,
          vCm: s * yokeD,
        );
        final p = bodyPt(rg, th);
        final side = (bodyPt(rg, th + 0.03) - p).norm();
        return (
          p: p,
          n: _V3(p.x / (rr[0] * rr[0]), 0.2 * (1 - s), p.z / (rr[1] * rr[1])).norm(),
          side: side,
        );
      },
      (_) => stripW,
      (_) => 0.48,
      12,
      2,
      stsCm,
      yokeD * rowsCm,
      2,
      (s) => progAtY(yokeProf(s).yBase),
    );
  }

  double zAtY(double y) {
    if (y >= 0) {
      final pr = yokeProf((1.0 - y / yokeD).clamp(0.0, 1.0));
      return _seRadii(pr.circ, pr.aspect, pr.p)[1];
    }
    final sb = (-y / bodyL).clamp(0.0, 1.0);
    return _seRadii(
      _lerp(chestC * 0.99, hemC, sb > 0.8 ? (sb - 0.8) / 0.2 : 0.0),
      sb > 0.8 ? 1.88 : 1.92,
      2.89,
    )[1];
  }

  if (open) {
    void makePlacket(double xOff, double zLift, double aoE) {
      mb.ribbon(
        (s) {
          final y = _lerp(yokeD + neckScoop(math.pi * 0.5 + openGapRad), -bodyL, s);
          return (p: _V3(xOff, y, zAtY(y) + zLift), n: const _V3(0, 0, 1), side: const _V3(1, 0, 0));
        },
        (_) => bandW,
        (_) => 0.54,
        14,
        2,
        stsCm,
        (yokeD + bodyL) * rowsCm * 1.18,
        3,
        (s) => progAtY(_lerp(yokeD + neckScoop(math.pi * 0.5), -bodyL, s)),
        aoEdge: aoE,
      );
    }

    makePlacket(bandW * 0.16, 0.02, 0.65);
    makePlacket(-bandW * 0.06, 0.52, 0.86);

    if (g.hasCollarTab) {
      final rr = _seRadii(neckC * 0.99, 1.36, 2.25);
      const colH = 3.9;
      mb.ribbon(
        (s) {
          final th = _lerp(math.pi * 0.5 - 0.06, -math.pi * 1.5 - 0.28, s);
          final pb = bodyPt(
            _RingSpec(
              y: yokeD + (isKomin ? kominH : 0),
              rx: rr[0],
              rz: rr[1],
              p: 2.25,
              zone: 3,
              scoopW: 0.95,
              ao: 1.0,
              circ: neckC,
              vCm: 0,
            ),
            th,
          );
          final out = _V3(math.cos(th), 0, math.sin(th)).norm();
          return (
            p: _V3(pb.x, pb.y + colH * 0.48, pb.z) + out * (s > 0.9 ? 0.72 : 0.24),
            n: out,
            side: const _V3(0, 1, 0),
          );
        },
        (_) => colH,
        (_) => 0.58,
        20,
        2,
        stsCm,
        neckC * 0.5 * rowsCm,
        3,
        (_) => progAtY(yokeD + kominH),
      );
    }

    mb.begin('buttons');
    final bRows = g.buttonRows.isNotEmpty ? g.buttonRows : const [11, 31, 51, 71, 91];
    final totR = math.max(bRows.last + 10, g.totalRows);
    final bR = (bandW * 0.25).clamp(0.78, 1.15);
    for (final rn in bRows) {
      final y = _lerp(yokeD + neckScoop(math.pi * 0.5), -bodyL, (rn / totR).clamp(0.04, 0.94));
      mb.disc(_V3(-bandW * 0.04, y, zAtY(y) + 1.05), const _V3(0, 0, 1), bR, 0.36, stsCm, 6, progAtY(y));
    }
    if (g.hasCollarTab) {
      final rr = _seRadii(neckC * 0.99, 1.36, 2.25);
      const thB = math.pi * 0.5 - 0.18;
      final pc = bodyPt(
        _RingSpec(
          y: yokeD + (isKomin ? kominH : 0),
          rx: rr[0],
          rz: rr[1],
          p: 2.25,
          zone: 3,
          scoopW: 0.95,
          ao: 1.0,
          circ: neckC,
          vCm: 0,
        ),
        thB,
      );
      final nc = _V3(math.cos(thB), 0, math.sin(thB)).norm();
      mb.disc(_V3(pc.x, pc.y + 1.9, pc.z) + nc * 1.25, nc, bR * 1.08, 0.38, stsCm, 6, progAtY(yokeD + kominH));
    }
  } else {
    final colH = isKomin ? kominH * 0.5 + 4.2 : 3.6;
    final rr = _seRadii(neckC * 0.95, 1.34, 2.22);
    mb.begin('body');
    mb.grid(
      4,
      26,
      (v, u, _, _) {
        final th = u * math.pi * 2;
        final pb = bodyPt(
          _RingSpec(
            y: yokeD + kominH,
            rx: rr[0],
            rz: rr[1],
            p: 2.22,
            zone: 4,
            scoopW: 0.95,
            ao: 1.0,
            circ: neckC,
            vCm: 0,
          ),
          th,
        );
        final b = 1.0 + 0.035 * math.sin(v * math.pi);
        return _Vertex(
          p: _V3(pb.x * b, pb.y + v * colH, pb.z * b),
          n: _V3(pb.x, 0.15, pb.z).norm(),
          hint: _V3(pb.x, 0.15, pb.z),
          u: u * neckC * stsCm,
          v: v * colH * rowsCm,
          zone: isKomin ? 5 : 4,
          prog: progAtY(pb.y + v * colH),
          ao: (v < 0.15 || v > 0.88) ? 0.82 : 1.0,
        );
      },
      closeU: true,
      flip: true,
    );
  }

  if (g.hasBomberPockets) {
    mb.begin('body');
    final br = _seRadii(chestC * 0.985, 1.92, 2.92);
    final pktH = math.min(bodyL * 0.4, 15.5);
    final pktW = math.min(br[0] * 0.68, 13.5);
    final yBot = -straightL + 0.2;
    for (final sgn in [-1.0, 1.0]) {
      final xIn = open ? sgn * (bandW * 0.48) : sgn * 1.8;
      final xOut = xIn + sgn * pktW;
      mb.grid(6, 7, (v, u, _, _) {
        final x = _lerp(xIn, xOut, u);
        final y = _lerp(yBot + pktH, yBot, v);
        final nx = (x / br[0]).clamp(-0.95, 0.95);
        final zS = math.pow(
          math.max(0.0, 1.0 - math.pow(nx.abs(), 2.92).toDouble()),
          1.0 / 2.92,
        ).toDouble() * br[1];
        final n = _V3(nx * 0.45, 0, 1).norm();
        final isFlap = v < 0.26;
        final h = 0.72 + 0.48 * math.pow(math.sin(u * math.pi) * math.sin(v * math.pi), 0.35).toDouble() + (isFlap ? 0.36 : 0.0);
        return _Vertex(
          p: _V3(x, y, zS) + n * h,
          n: n,
          hint: n,
          u: (x - xIn).abs() * stsCm,
          v: (y - yBot) * rowsCm,
          zone: isFlap ? 3 : 0,
          prog: progAtY(y),
          ao: (v > 0.88 || (isFlap && v > 0.18)) ? 0.64 : 1.0,
        );
      });
    }
  }

  // Seamless raglan sleeves conforming flush to curved yoke shoulder
  mb.begin('sleeves');
  final chR = _seRadii(chestC, 1.92, 2.92);
  final cuffH = math.min(ribL * 0.95, g.foldedCuff ? 7.6 : 6.2);
  const armSlope = 0.56;
  final yShTop = yokeD * 0.54;
  const yShBot = -0.8;

  _V3 shoulderPt(double sgn, double th) {
    final up = math.cos(th);
    final fb = math.sin(th);
    final y = _lerp(yShBot, yShTop, (up + 1.0) * 0.5);
    final sY = (1.0 - y / yokeD).clamp(0.0, 1.0);
    final pr = yokeProf(sY);
    final rr = _seRadii(pr.circ, pr.aspect, pr.p);
    return _V3(
      sgn * (rr[0] * 0.90 - (up > 0 ? 0.6 * up : 0.0)),
      y,
      fb * math.min(rr[1] * 0.85, bicepC / (math.pi * 2) * 0.96),
    );
  }

  for (final sgn in [-1.0, 1.0]) {
    final shMid = _V3(sgn * chR[0] * 0.87, yokeD * 0.22, 0);
    _V3 axis(double s) => _V3(
      shMid.x + sgn * s * sleeveL * math.sin(armSlope) * (1.06 - 0.14 * s),
      shMid.y - s * sleeveL * math.cos(armSlope) * (1.0 + 0.06 * s) - s * 1.2,
      shMid.z + math.sin(s * math.pi) * 1.0 + s * 0.8,
    );

    ({ _V3 p, _V3 hint, double circ }) sleevePt(double s, double th, bool isCuff, double k) {
      final c0 = axis(s);
      final t = (axis(math.min(1.01, s + 0.02)) - c0).norm();
      final u = _V3(0, 0, sgn).cross(t).norm();
      final v = t.cross(u).norm();
      final circ = _lerp(bicepC, cuffC, math.pow(s.clamp(0.0, 1.0), 0.9).toDouble());
      var r = circ / (math.pi * 2);
      if (isCuff && g.foldedCuff) {
        r *= (1.14 + 0.055 * math.sin(k * math.pi) - (k < 0.12 ? 0.06 * (1 - k / 0.12) : 0.0));
      }
      final off = u * (math.cos(th) * r * 1.03) + v * (math.sin(th) * r * 0.96);
      final pCyl = c0 + off;
      if (s < 0.32) {
        final w = (s / 0.32).clamp(0.0, 1.0);
        final sm = w * w * (3 - 2 * w);
        final pRoot = shoulderPt(sgn, th);
        final pArm = pRoot + _V3(sgn * s * sleeveL * 0.42, -s * sleeveL * 0.45, 0);
        final p = _V3(
          _lerp(pArm.x, pCyl.x, sm),
          _lerp(pArm.y, pCyl.y, sm),
          _lerp(pArm.z, pCyl.z, sm),
        );
        return (p: p, hint: p - c0, circ: circ);
      }
      return (p: pCyl, hint: off, circ: circ);
    }

    void tube(double s0, double s1, int nr, bool isCuff) {
      mb.grid(
        nr,
        16,
        (vr, vc, _, _) {
          final s = _lerp(s0, s1, vr);
          final k = (s - s0) / math.max(1e-4, s1 - s0);
          final th = vc * math.pi * 2;
          final res = sleevePt(s, th, isCuff, k);
          final aoFold = isCuff && g.foldedCuff && k < 0.14 ? _lerp(0.62, 1.0, k / 0.14) : 1.0;
          return _Vertex(
            p: res.p,
            n: res.hint.norm(),
            hint: res.hint,
            u: vc * res.circ * stsCm,
            v: s * sleeveL * rowsCm * (isCuff ? 1.05 : 1.0),
            zone: isCuff ? 4 : 1,
            prog: progAtY(res.p.y),
            ao: aoFold * (s < 0.1 ? _lerp(0.68, 1.0, s / 0.1) : (isCuff && vr > 0.9 ? 0.74 : 1.0)),
          );
        },
        closeU: true,
      );
    }

    final cs = 1.0 - cuffH / sleeveL;
    tube(0, cs, 10, false);
    tube(cs, 1, g.foldedCuff ? 5 : 4, true);
  }

  return mb.finalize(isKomin);
}

/* ==================== Software-lit Vertices Painter ==================== */

double _knitV(double u, double v) {
  final fx = (u - u.floorToDouble()) - 0.5;
  final fy = (v - v.floorToDouble()) - 0.5;
  return (math.cos((fx.abs() * 1.85 - fy * 0.68) * 9.0) * 0.5 + 0.5) *
      (1.0 - (fx.abs() / 0.42).clamp(0.0, 1.0) * 0.28);
}

double _purlB(double u, double v) {
  final fx = (u - u.floorToDouble()) - 0.5;
  final fy = (v - v.floorToDouble()) - 0.5;
  return 0.35 + 0.38 * math.cos(fy * 12.566) * (0.65 + 0.35 * math.cos(fx * 6.283));
}

double _stitchHeight(String stitch, double u, double v, int motifW, int motifH) {
  switch (stitch) {
    case 'checkerboard':
      final w = math.max(1, motifW).toDouble();
      final h = math.max(1, motifH).toDouble();
      final chk = ((u / w).floor() % 2 - (v / h).floor() % 2).abs();
      return chk == 0 ? 0.88 : 0.34;
    case 'double_moss':
      final chk = ((u).floor() + (v * 0.5).floor()) % 2;
      return chk == 0 ? 0.86 : 0.42;
    case 'single_moss':
      final chk = ((u).floor() + (v).floor()) % 2;
      return chk == 0 ? 0.86 : 0.44;
    case 'cables':
      final cx = u % 10.0;
      if (cx > 8.0) return 0.22;
      final t = v * 0.7854;
      final s1 = 4.0 + 2.2 * math.sin(t);
      final s2 = 4.0 - 2.2 * math.sin(t);
      final d1 = math.exp(-math.pow((cx - s1) / 1.25, 2));
      final d2 = math.exp(-math.pow((cx - s2) / 1.25, 2));
      return math.max(d1, d2).clamp(0.18, 1.0);
    case 'garter':
      return 0.36 + 0.56 * (0.5 + 0.5 * math.cos(v * 6.283));
    case 'rib_1x1':
      return 0.32 + 0.62 * (0.5 + 0.5 * math.cos(u * 3.1416));
    case 'rib_2x2':
      return 0.30 + 0.64 * (0.5 + 0.5 * math.cos(u * 1.5708));
    case 'rib_3x2':
      return (u % 5.0) < 3.0 ? 0.82 : 0.36;
    default:
      return 0.55 + 0.35 * _knitV(u, v) + 0.08 * _purlB(u, v);
  }
}

Color _xrayZoneColor(int zone, bool isKomin) {
  return switch (zone) {
    6 => const Color(0xFFF5F0E6),
    5 => isKomin ? const Color(0xFFE63946) : const Color(0xFFFF9F1C),
    4 => const Color(0xFFF4B942),
    3 => const Color(0xFF6BD14B),
    2 => const Color(0xFFFF6B57),
    1 => const Color(0xFF365985),
    _ => const Color(0xFF17A0B5),
  };
}

class _ProjectedTri {
  _ProjectedTri(this.z, this.x1, this.y1, this.x2, this.y2, this.x3, this.y3, this.c1, this.c2, this.c3);
  final double z, x1, y1, x2, y2, x3, y3;
  final int c1, c2, c3;
}

class _Garment3DPainter extends CustomPainter {
  _Garment3DPainter({
    required this.mesh,
    required this.geometry,
    required this.yaw,
    required this.pitch,
    required this.dist,
    required this.xRay,
    required this.showButtons,
    required this.showSleeves,
    required this.activeRowProgress,
    required this.isDark,
    required this.time,
  });

  final _GarmentMesh mesh;
  final Geometry3D geometry;
  final double yaw, pitch, dist, activeRowProgress, time;
  final bool xRay, showButtons, showSleeves, isDark;

  int _shadeVertex(_Vertex v, Color baseCol, Color mohairCol, _V3 camDir) {
    final l1 = const _V3(0.55, 0.72, 0.68).norm();
    final l2 = const _V3(-0.7, 0.3, -0.45).norm();
    var n = v.n;
    if (n.dot(camDir) < 0) n = n * -1;

    final stName = v.zone == 5
        ? (mesh.isKomin ? 'rib_1x1' : geometry.mainStitch)
        : v.zone == 4
        ? 'rib_2x2'
        : v.zone == 3
        ? geometry.bandStitch
        : v.zone == 2
        ? 'stockinette'
        : v.zone == 1
        ? geometry.sleeveStitch
        : geometry.mainStitch;

    final h0 = v.zone == 6
        ? 0.85
        : _stitchHeight(stName, v.u, v.v, geometry.motifW, geometry.motifH);
    final fres = math.pow((1.0 - math.max(0.0, n.dot(camDir))).clamp(0.0, 1.0), 2.3).toDouble();
    final fuzz = geometry.mohairFuzz.clamp(0.0, 1.0);

    double r, g, b;
    if (v.zone == 6) {
      if (xRay) {
        r = 0.96; g = 0.94; b = 0.90;
      } else {
        r = 0.36; g = 0.24; b = 0.16;
      }
    } else if (xRay) {
      final zc = _xrayZoneColor(v.zone, mesh.isKomin);
      final k = 0.78 + 0.30 * h0;
      r = zc.r * k; g = zc.g * k; b = zc.b * k;
    } else {
      r = baseCol.r; g = baseCol.g; b = baseCol.b;
      if (v.zone == 2) {
        r = _lerp(r, mohairCol.r, 0.18) * 1.08;
        g = _lerp(g, mohairCol.g, 0.18) * 1.08;
        b = _lerp(b, mohairCol.b, 0.18) * 1.08;
      } else if (v.zone == 3) {
        r *= 0.94; g *= 0.94; b *= 0.94;
      } else if (v.zone == 5 && mesh.isKomin) {
        final pulse = 0.45 + 0.2 * math.sin(time * 3.5);
        r = _lerp(r, 0.88, pulse);
        g = _lerp(g, 0.22, pulse);
        b = _lerp(b, 0.26, pulse);
      }
      final tex = _lerp(0.76, 1.08, h0);
      final mBlend = fuzz * 0.22;
      r = _lerp(r * tex, mohairCol.r, mBlend);
      g = _lerp(g * tex, mohairCol.g, mBlend);
      b = _lerp(b * tex, mohairCol.b, mBlend);
    }

    final amb = isDark ? 0.29 : 0.38;
    final d1 = ((n.dot(l1) + 0.42) / 1.42).clamp(0.0, 1.0) * 0.66;
    final d2 = ((n.dot(l2) + 0.35) / 1.35).clamp(0.0, 1.0) * 0.26;
    final light = (amb + d1 + d2) * v.ao;

    r *= light;
    g *= light;
    b *= light;

    if (v.zone == 6 && !xRay) {
      final half = (l1 + camDir).norm();
      final spec = math.pow(math.max(0.0, n.dot(half)), 22).toDouble() * 0.42;
      r += 0.96 * spec; g += 0.92 * spec; b += 0.86 * spec;
    } else if (!xRay) {
      final rim = fres * fuzz * 0.48;
      r += mohairCol.r * rim;
      g += mohairCol.g * rim;
      b += mohairCol.b * rim;
    } else {
      r += fres * 0.14;
      g += fres * 0.14;
      b += fres * 0.14;
    }

    if (activeRowProgress >= 0 && activeRowProgress <= 1.0 && v.zone < 6) {
      final d = (v.prog - activeRowProgress).abs();
      if (d < 0.045) {
        final glow = math.exp(-math.pow(d / 0.022, 2)) * (0.72 + 0.14 * math.sin(time * 4.5));
        final hr = xRay ? 1.0 : (isDark ? 0.40 : 0.98);
        final hg = xRay ? 0.95 : (isDark ? 0.95 : 0.48);
        final hb = xRay ? 0.45 : (isDark ? 0.94 : 0.08);
        r = _lerp(r, hr, glow);
        g = _lerp(g, hg, glow);
        b = _lerp(b, hb, glow);
      }
    }

    final ri = (r.clamp(0.0, 1.0) * 255).round();
    final gi = (g.clamp(0.0, 1.0) * 255).round();
    final bi = (b.clamp(0.0, 1.0) * 255).round();
    return 0xFF000000 | (ri << 16) | (gi << 8) | bi;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bgTop = isDark ? const Color(0xFF16202E) : const Color(0xFFF6F1E9);
    final bgBot = isDark ? const Color(0xFF0F151F) : const Color(0xFFE7EFF2);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [bgTop, bgBot],
        ),
    );

    // Subtle soft floor shadow ellipse
    final shadowPaint = Paint()
      ..color = (isDark ? Colors.black : const Color(0xFF1E3A3F)).withValues(
        alpha: isDark ? 0.36 : 0.12,
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.84),
        width: size.width * 0.42,
        height: size.height * 0.075,
      ),
      shadowPaint,
    );

    final baseCol = parseHexColor(geometry.yarnPrimaryColor, const Color(0xFF1D8A8A));
    final mohairCol = parseHexColor(geometry.yarnMohairColor, const Color(0xFFDFE6E9));

    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);
    final camDir = _V3(math.sin(yaw) * cp, sp, math.cos(yaw) * cp).norm();
    final sc = math.min(size.width, size.height) * 0.43 / math.max(1.15, dist * 0.36);

    final verts = mesh.vertices;
    final px = Float64List(verts.length);
    final py = Float64List(verts.length);
    final pz = Float64List(verts.length);
    final cols = Int32List(verts.length);

    for (var i = 0; i < verts.length; i++) {
      final p = verts[i].p;
      final x1 = p.x * cy - p.z * sy;
      final z1 = p.x * sy + p.z * cy;
      final y2 = p.y * cp - z1 * sp;
      final z2 = p.y * sp + z1 * cp;
      final k = dist / math.max(0.8, dist - z2);
      px[i] = size.width * 0.5 + x1 * sc * k;
      py[i] = size.height * 0.49 - y2 * sc * k;
      pz[i] = z2;
      cols[i] = _shadeVertex(verts[i], baseCol, mohairCol, camDir);
    }

    final projected = <_ProjectedTri>[];
    for (final t in mesh.tris) {
      if ((t.group == 'sleeves' && !showSleeves) ||
          (t.group == 'buttons' && !showButtons)) {
        continue;
      }
      final zAvg = (pz[t.a] + pz[t.b] + pz[t.c]) / 3.0;
      projected.add(_ProjectedTri(
        zAvg,
        px[t.a], py[t.a],
        px[t.b], py[t.b],
        px[t.c], py[t.c],
        cols[t.a], cols[t.b], cols[t.c],
      ));
    }
    projected.sort((u, v) => u.z.compareTo(v.z));

    final posList = Float32List(projected.length * 6);
    final colList = Int32List(projected.length * 3);
    for (var i = 0; i < projected.length; i++) {
      final t = projected[i];
      final pi = i * 6;
      final ci = i * 3;
      posList[pi] = t.x1;
      posList[pi + 1] = t.y1;
      posList[pi + 2] = t.x2;
      posList[pi + 3] = t.y2;
      posList[pi + 4] = t.x3;
      posList[pi + 5] = t.y3;
      colList[ci] = t.c1;
      colList[ci + 1] = t.c2;
      colList[ci + 2] = t.c3;
    }

    final vertices = ui.Vertices.raw(
      VertexMode.triangles,
      posList,
      colors: colList,
    );
    canvas.drawVertices(vertices, BlendMode.src, Paint());
    vertices.dispose();
  }

  @override
  bool shouldRepaint(covariant _Garment3DPainter old) {
    return old.mesh != mesh ||
        old.yaw != yaw ||
        old.pitch != pitch ||
        old.dist != dist ||
        old.xRay != xRay ||
        old.showButtons != showButtons ||
        old.showSleeves != showSleeves ||
        old.activeRowProgress != activeRowProgress ||
        old.isDark != isDark ||
        (old.mesh.isKomin && old.time != time) ||
        (old.activeRowProgress >= 0 && old.time != time);
  }
}
