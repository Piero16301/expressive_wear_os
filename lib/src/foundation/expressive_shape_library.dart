import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The 35 Material 3 Expressive geometric shapes defined in the official
/// Wear OS Design Kit (`Shapes` page).
enum ExpressiveShapeType {
  circle,
  square,
  slanted,
  arch,
  fan,
  arrow,
  semicircle,
  oval,
  pill,
  triangle,
  diamond,
  hexagon,
  pentagon,
  gem,
  verySunny,
  sunny,
  cookie4,
  cookie6,
  cookie7,
  cookie9,
  cookie12,
  ghostish,
  clover4,
  clover8,
  burst,
  softBurst,
  boom,
  softBoom,
  flower,
  puffy,
  puffyDiamond,
  pixelCircle,
  pixelTriangle,
  bun,
  heart,
}

/// An [OutlinedBorder] that renders any of the 35 [ExpressiveShapeType]
/// geometric shapes with smooth organic curves and supports shape morphing via
/// [lerpFrom] / [lerpTo].
class ExpressivePolygonBorder extends OutlinedBorder {
  /// Creates an expressive geometric border for [type].
  const new({required this.type, super.side, this.rotation = 0});

  /// Which Material 3 Expressive shape to draw.
  final ExpressiveShapeType type;

  /// Optional clockwise rotation in radians.
  final double rotation;

  @override
  ExpressivePolygonBorder copyWith({
    BorderSide? side,
    ExpressiveShapeType? type,
    double? rotation,
  }) {
    return ExpressivePolygonBorder(
      type: type ?? this.type,
      side: side ?? this.side,
      rotation: rotation ?? this.rotation,
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return _buildShapePath(rect.deflate(side.strokeInset));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return _buildShapePath(rect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final path = _buildShapePath(rect.deflate(side.strokeInset / 2));
    canvas.drawPath(path, side.toPaint());
  }

  @override
  ShapeBorder scale(double t) {
    return ExpressivePolygonBorder(
      type: type,
      side: side.scale(t),
      rotation: rotation,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ExpressivePolygonBorder) {
      return _LerpedPolygonBorder(
        a: a,
        b: this,
        t: t,
        side: BorderSide.lerp(a.side, side, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ExpressivePolygonBorder) {
      return _LerpedPolygonBorder(
        a: this,
        b: b,
        t: t,
        side: BorderSide.lerp(side, b.side, t),
      );
    }
    return super.lerpTo(b, t);
  }

  Path _buildShapePath(Rect rect) {
    final path = _pathForType(type, rect);
    if (rotation == 0) return path;
    final cx = rect.center.dx;
    final cy = rect.center.dy;
    final matrix = Matrix4.identity()
      ..translateByDouble(cx, cy, 0, 1)
      ..rotateZ(rotation)
      ..translateByDouble(-cx, -cy, 0, 1);
    return path.transform(matrix.storage);
  }

  static List<Offset> _samplePath(Path path, int count) {
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return const [];
    final metric = metrics.first;
    final len = metric.length;
    if (len <= 0) return const [];
    return List<Offset>.generate(count, (i) {
      final pos = metric.getTangentForOffset(len * (i / count))?.position;
      return pos ?? Offset.zero;
    });
  }

  static Path _pathForType(ExpressiveShapeType type, Rect rect) {
    final cx = rect.center.dx;
    final rx = rect.width / 2;
    final ry = rect.height / 2;
    final r = math.min(rx, ry);

    return switch (type) {
      ExpressiveShapeType.circle => Path()..addOval(rect),
      ExpressiveShapeType.square =>
        Path()
          ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(r * 0.24))),
      ExpressiveShapeType.slanted => _roundedPolygon([
        Offset(rect.left + rect.width * 0.14, rect.top),
        Offset(rect.right, rect.top + rect.height * 0.08),
        Offset(rect.right - rect.width * 0.14, rect.bottom),
        Offset(rect.left, rect.bottom - rect.height * 0.08),
      ], r * 0.22),
      ExpressiveShapeType.arch => _archPath(rect),
      ExpressiveShapeType.fan => _fanPath(rect),
      ExpressiveShapeType.arrow => _roundedPolygon([
        Offset(cx, rect.top),
        Offset(rect.right, rect.bottom - rect.height * 0.15),
        Offset(cx, rect.bottom - rect.height * 0.34),
        Offset(rect.left, rect.bottom - rect.height * 0.15),
      ], r * 0.18),
      ExpressiveShapeType.semicircle => _semicirclePath(rect),
      ExpressiveShapeType.oval =>
        Path()..addOval(
          Rect.fromCenter(
            center: rect.center,
            width: rect.width,
            height: rect.height * 0.72,
          ),
        ),
      ExpressiveShapeType.pill =>
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: rect.center,
              width: rect.width,
              height: rect.height * 0.62,
            ),
            Radius.circular(r),
          ),
        ),
      ExpressiveShapeType.triangle => _regularRoundedPolygon(
        rect,
        sides: 3,
        cornerFactor: 0.22,
        startAngle: -math.pi / 2,
      ),
      ExpressiveShapeType.diamond => _regularRoundedPolygon(
        rect,
        sides: 4,
        cornerFactor: 0.20,
        startAngle: -math.pi / 2,
      ),
      ExpressiveShapeType.pentagon => _regularRoundedPolygon(
        rect,
        sides: 5,
        cornerFactor: 0.22,
        startAngle: -math.pi / 2,
      ),
      ExpressiveShapeType.hexagon => _regularRoundedPolygon(
        rect,
        sides: 6,
        cornerFactor: 0.22,
        startAngle: 0,
      ),
      ExpressiveShapeType.gem => _regularRoundedPolygon(
        rect,
        sides: 6,
        cornerFactor: 0.14,
        startAngle: -math.pi / 2,
      ),
      ExpressiveShapeType.sunny => _scallopPath(
        rect,
        lobes: 8,
        innerRatio: 0.80,
      ),
      ExpressiveShapeType.verySunny => _scallopPath(
        rect,
        lobes: 12,
        innerRatio: 0.82,
      ),
      ExpressiveShapeType.cookie4 => _scallopPath(
        rect,
        lobes: 4,
        innerRatio: 0.76,
      ),
      ExpressiveShapeType.cookie6 => _scallopPath(
        rect,
        lobes: 6,
        innerRatio: 0.82,
      ),
      ExpressiveShapeType.cookie7 => _scallopPath(
        rect,
        lobes: 7,
        innerRatio: 0.84,
      ),
      ExpressiveShapeType.cookie9 => _scallopPath(
        rect,
        lobes: 9,
        innerRatio: 0.86,
      ),
      ExpressiveShapeType.cookie12 => _scallopPath(
        rect,
        lobes: 12,
        innerRatio: 0.88,
      ),
      ExpressiveShapeType.ghostish => _ghostishPath(rect),
      ExpressiveShapeType.clover4 => _scallopPath(
        rect,
        lobes: 4,
        innerRatio: 0.58,
      ),
      ExpressiveShapeType.clover8 => _scallopPath(
        rect,
        lobes: 8,
        innerRatio: 0.70,
      ),
      ExpressiveShapeType.burst => _starPath(
        rect,
        points: 12,
        innerRatio: 0.72,
        roundness: 0.08,
      ),
      ExpressiveShapeType.softBurst => _starPath(
        rect,
        points: 10,
        innerRatio: 0.76,
        roundness: 0.22,
      ),
      ExpressiveShapeType.boom => _starPath(
        rect,
        points: 15,
        innerRatio: 0.62,
        roundness: 0.06,
      ),
      ExpressiveShapeType.softBoom => _starPath(
        rect,
        points: 14,
        innerRatio: 0.72,
        roundness: 0.20,
      ),
      ExpressiveShapeType.flower => _scallopPath(
        rect,
        lobes: 8,
        innerRatio: 0.68,
      ),
      ExpressiveShapeType.puffy => _scallopPath(
        rect,
        lobes: 6,
        innerRatio: 0.78,
        stretchY: 0.88,
      ),
      ExpressiveShapeType.puffyDiamond => _scallopPath(
        rect,
        lobes: 4,
        innerRatio: 0.66,
      ),
      ExpressiveShapeType.pixelCircle => _pixelCirclePath(rect),
      ExpressiveShapeType.pixelTriangle => _pixelTrianglePath(rect),
      ExpressiveShapeType.bun => _bunPath(rect),
      ExpressiveShapeType.heart => _heartPath(rect),
    };
  }

  static Path _regularRoundedPolygon(
    Rect rect, {
    required int sides,
    required double cornerFactor,
    required double startAngle,
  }) {
    final cx = rect.center.dx;
    final cy = rect.center.dy;
    final rx = rect.width / 2;
    final ry = rect.height / 2;
    final pts = List<Offset>.generate(sides, (i) {
      final a = startAngle + (2 * math.pi * i / sides);
      return Offset(cx + rx * math.cos(a), cy + ry * math.sin(a));
    });
    return _roundedPolygon(pts, math.min(rx, ry) * cornerFactor);
  }

  static Path _roundedPolygon(List<Offset> pts, double cornerRadius) {
    final n = pts.length;
    final path = Path();
    for (var i = 0; i < n; i++) {
      final prev = pts[(i - 1 + n) % n];
      final curr = pts[i];
      final next = pts[(i + 1) % n];

      final v1 = prev - curr;
      final v2 = next - curr;
      final d1 = v1.distance;
      final d2 = v2.distance;
      final r = math.min(cornerRadius, math.min(d1, d2) * 0.45);
      final p1 = curr + v1 * (r / d1);
      final p2 = curr + v2 * (r / d2);

      if (i == 0) {
        path.moveTo(p1.dx, p1.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, p2.dx, p2.dy);
    }
    path.close();
    return path;
  }

  static Path _scallopPath(
    Rect rect, {
    required int lobes,
    required double innerRatio,
    double stretchX = 1.0,
    double stretchY = 1.0,
  }) {
    final cx = rect.center.dx;
    final cy = rect.center.dy;
    final rx = (rect.width / 2) * stretchX;
    final ry = (rect.height / 2) * stretchY;
    final steps = lobes * 16;
    final amp = (1 - innerRatio) / 2;
    final mid = (1 + innerRatio) / 2;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final theta = (2 * math.pi * i) / steps - math.pi / 2;
      final scale = mid + amp * math.cos(lobes * theta);
      final x = cx + rx * scale * math.cos(theta);
      final y = cy + ry * scale * math.sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  static Path _starPath(
    Rect rect, {
    required int points,
    required double innerRatio,
    required double roundness,
  }) {
    final cx = rect.center.dx;
    final cy = rect.center.dy;
    final rx = rect.width / 2;
    final ry = rect.height / 2;
    final total = points * 2;
    final pts = List<Offset>.generate(total, (i) {
      final a = -math.pi / 2 + (math.pi * i / points);
      final mult = i.isEven ? 1.0 : innerRatio;
      return Offset(cx + rx * mult * math.cos(a), cy + ry * mult * math.sin(a));
    });
    return _roundedPolygon(pts, math.min(rx, ry) * roundness);
  }

  static Path _archPath(Rect rect) {
    final r = rect.width / 2;
    final bottomR = math.min(rect.width, rect.height) * 0.16;
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(r),
        topRight: Radius.circular(r),
        bottomLeft: Radius.circular(bottomR),
        bottomRight: Radius.circular(bottomR),
      ),
    );
  }

  static Path _fanPath(Rect rect) {
    final r = math.min(rect.width, rect.height);
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(r * 0.85),
        topRight: Radius.circular(r * 0.18),
        bottomLeft: Radius.circular(r * 0.18),
        bottomRight: Radius.circular(r * 0.18),
      ),
    );
  }

  static Path _semicirclePath(Rect rect) {
    final h = rect.height * 0.56;
    final sub = Rect.fromCenter(
      center: rect.center,
      width: rect.width,
      height: h,
    );
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        sub,
        topLeft: Radius.circular(sub.width / 2),
        topRight: Radius.circular(sub.width / 2),
        bottomLeft: Radius.circular(sub.height * 0.2),
        bottomRight: Radius.circular(sub.height * 0.2),
      ),
    );
  }

  static Path _ghostishPath(Rect rect) {
    final r = rect.width / 2;
    final path = Path()
      ..moveTo(rect.left, rect.top + r)
      ..arcTo(
        Rect.fromLTWH(rect.left, rect.top, rect.width, rect.width),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(rect.right, rect.bottom - rect.height * 0.12)
      ..quadraticBezierTo(
        rect.right - rect.width * 0.17,
        rect.bottom + rect.height * 0.02,
        rect.center.dx + rect.width * 0.16,
        rect.bottom - rect.height * 0.10,
      )
      ..quadraticBezierTo(
        rect.center.dx,
        rect.bottom + rect.height * 0.04,
        rect.center.dx - rect.width * 0.16,
        rect.bottom - rect.height * 0.10,
      )
      ..quadraticBezierTo(
        rect.left + rect.width * 0.17,
        rect.bottom + rect.height * 0.02,
        rect.left,
        rect.bottom - rect.height * 0.12,
      )
      ..close();
    return path;
  }

  static Path _bunPath(Rect rect) {
    final h = rect.height * 0.48;
    final r = Radius.circular(h / 2);
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rect.left, rect.top, rect.width, h),
          r,
        ),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rect.left, rect.bottom - h, rect.width, h),
          r,
        ),
      );
  }

  static Path _heartPath(Rect rect) {
    final w = rect.width;
    final h = rect.height;
    final x = rect.left;
    final y = rect.top;
    return Path()
      ..moveTo(x + w * 0.5, y + h * 0.90)
      ..cubicTo(
        x + w * 0.05,
        y + h * 0.62,
        x + w * 0.02,
        y + h * 0.18,
        x + w * 0.28,
        y + h * 0.12,
      )
      ..cubicTo(
        x + w * 0.42,
        y + h * 0.09,
        x + w * 0.50,
        y + h * 0.22,
        x + w * 0.50,
        y + h * 0.26,
      )
      ..cubicTo(
        x + w * 0.50,
        y + h * 0.22,
        x + w * 0.58,
        y + h * 0.09,
        x + w * 0.72,
        y + h * 0.12,
      )
      ..cubicTo(
        x + w * 0.98,
        y + h * 0.18,
        x + w * 0.95,
        y + h * 0.62,
        x + w * 0.50,
        y + h * 0.90,
      )
      ..close();
  }

  static Path _pixelCirclePath(Rect rect) {
    final u = rect.width / 8;
    final v = rect.height / 8;
    final x = rect.left;
    final y = rect.top;
    return Path()
      ..moveTo(x + 2 * u, y)
      ..lineTo(x + 6 * u, y)
      ..lineTo(x + 6 * u, y + v)
      ..lineTo(x + 7 * u, y + v)
      ..lineTo(x + 7 * u, y + 2 * v)
      ..lineTo(x + 8 * u, y + 2 * v)
      ..lineTo(x + 8 * u, y + 6 * v)
      ..lineTo(x + 7 * u, y + 6 * v)
      ..lineTo(x + 7 * u, y + 7 * v)
      ..lineTo(x + 6 * u, y + 7 * v)
      ..lineTo(x + 6 * u, y + 8 * v)
      ..lineTo(x + 2 * u, y + 8 * v)
      ..lineTo(x + 2 * u, y + 7 * v)
      ..lineTo(x + u, y + 7 * v)
      ..lineTo(x + u, y + 6 * v)
      ..lineTo(x, y + 6 * v)
      ..lineTo(x, y + 2 * v)
      ..lineTo(x + u, y + 2 * v)
      ..lineTo(x + u, y + v)
      ..lineTo(x + 2 * u, y + v)
      ..close();
  }

  static Path _pixelTrianglePath(Rect rect) {
    final u = rect.width / 8;
    final v = rect.height / 8;
    final x = rect.left;
    final y = rect.top;
    return Path()
      ..moveTo(x + 3 * u, y)
      ..lineTo(x + 5 * u, y)
      ..lineTo(x + 5 * u, y + 2 * v)
      ..lineTo(x + 6 * u, y + 2 * v)
      ..lineTo(x + 6 * u, y + 4 * v)
      ..lineTo(x + 7 * u, y + 4 * v)
      ..lineTo(x + 7 * u, y + 6 * v)
      ..lineTo(x + 8 * u, y + 6 * v)
      ..lineTo(x + 8 * u, y + 8 * v)
      ..lineTo(x, y + 8 * v)
      ..lineTo(x, y + 6 * v)
      ..lineTo(x + u, y + 6 * v)
      ..lineTo(x + u, y + 4 * v)
      ..lineTo(x + 2 * u, y + 4 * v)
      ..lineTo(x + 2 * u, y + 2 * v)
      ..lineTo(x + 3 * u, y + 2 * v)
      ..close();
  }

  @override
  bool operator ==(Object other) {
    return other is ExpressivePolygonBorder &&
        other.type == type &&
        other.side == side &&
        other.rotation == rotation;
  }

  @override
  int get hashCode => Object.hash(type, side, rotation);
}

class _LerpedPolygonBorder extends ExpressivePolygonBorder {
  new({required this.a, required this.b, required this.t, super.side})
    : super(type: t < 0.5 ? a.type : b.type);

  final ExpressivePolygonBorder a;
  final ExpressivePolygonBorder b;
  final double t;

  @override
  Path _buildShapePath(Rect rect) {
    const samples = 96;
    final ptsA = ExpressivePolygonBorder._samplePath(
      a._buildShapePath(rect),
      samples,
    );
    final ptsB = ExpressivePolygonBorder._samplePath(
      b._buildShapePath(rect),
      samples,
    );
    if (ptsA.length != samples || ptsB.length != samples) {
      return (t < 0.5 ? a : b)._buildShapePath(rect);
    }
    final path = Path();
    for (var i = 0; i < samples; i++) {
      final p = Offset.lerp(ptsA[i], ptsB[i], t)!;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    return path;
  }
}

/// Convenience widget that clips and paints a container using any
/// [ExpressiveShapeType].
class ExpressiveShapeContainer extends StatelessWidget {
  const new({
    required this.shape,
    this.child,
    this.size = 48,
    this.color,
    this.borderSide = BorderSide.none,
    this.rotation = 0,
    super.key,
  });

  final ExpressiveShapeType shape;
  final Widget? child;
  final double size;
  final Color? color;
  final BorderSide borderSide;
  final double rotation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: color ?? scheme.primaryContainer,
        shape: ExpressivePolygonBorder(
          type: shape,
          side: borderSide,
          rotation: rotation,
        ),
        clipBehavior: Clip.antiAlias,
        child: Center(child: child),
      ),
    );
  }
}
