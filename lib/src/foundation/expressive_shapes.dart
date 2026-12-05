import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The corner radius scale of Material 3 Expressive for Wear OS.
@immutable
class ExpressiveShapes {
  /// Creates a corner radius scale.
  const new({
    this.extraSmall = 4,
    this.small = 8,
    this.medium = 18,
    this.large = 26,
    this.extraLarge = 36,
  });

  /// Radius used by very small elements. Defaults to 4.
  final double extraSmall;

  /// Radius used by small elements. Defaults to 8.
  final double small;

  /// Radius used by medium elements and pressed cards. Defaults to 18.
  final double medium;

  /// Radius used by cards and pressed buttons. Defaults to 26.
  final double large;

  /// Radius used by large containers. Defaults to 36.
  final double extraLarge;

  /// A radius that always produces a fully rounded (stadium) shape.
  static const double full = double.infinity;

  /// Returns a copy of this scale with the given fields replaced.
  ExpressiveShapes copyWith({
    double? extraSmall,
    double? small,
    double? medium,
    double? large,
    double? extraLarge,
  }) {
    return ExpressiveShapes(
      extraSmall: extraSmall ?? this.extraSmall,
      small: small ?? this.small,
      medium: medium ?? this.medium,
      large: large ?? this.large,
      extraLarge: extraLarge ?? this.extraLarge,
    );
  }

  /// Linearly interpolates between two scales.
  // Follows Flutter's static `lerp` convention.
  // ignore: prefer_constructors_over_static_methods
  static ExpressiveShapes lerp(
    ExpressiveShapes a,
    ExpressiveShapes b,
    double t,
  ) {
    return ExpressiveShapes(
      extraSmall: lerpDouble(a.extraSmall, b.extraSmall, t)!,
      small: lerpDouble(a.small, b.small, t)!,
      medium: lerpDouble(a.medium, b.medium, t)!,
      large: lerpDouble(a.large, b.large, t)!,
      extraLarge: lerpDouble(a.extraLarge, b.extraLarge, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExpressiveShapes &&
        other.extraSmall == extraSmall &&
        other.small == small &&
        other.medium == medium &&
        other.large == large &&
        other.extraLarge == extraLarge;
  }

  @override
  int get hashCode => Object.hash(extraSmall, small, medium, large, extraLarge);
}

/// A rounded rectangle whose radius is clamped to half of its shortest side.
///
/// Using [ExpressiveShapes.full] as [radius] produces a stadium, and the
/// border can smoothly morph between a stadium and any other radius, which
/// is how components animate their shape when pressed or selected.
class ExpressiveRoundedBorder extends OutlinedBorder {
  /// Creates a rounded border.
  const new({required this.radius, super.side});

  /// The requested corner radius, clamped when painted.
  final double radius;

  double _effectiveRadius(Rect rect) => math.min(radius, rect.shortestSide / 2);

  /// The radius used to paint this border inside [rect].
  double resolveRadius(Rect rect) => _effectiveRadius(rect);

  RRect _rrect(Rect rect) =>
      RRect.fromRectAndRadius(rect, Radius.circular(_effectiveRadius(rect)));

  @override
  ExpressiveRoundedBorder copyWith({BorderSide? side, double? radius}) {
    return ExpressiveRoundedBorder(
      radius: radius ?? this.radius,
      side: side ?? this.side,
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(_rrect(rect).deflate(side.strokeInset));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(_rrect(rect));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    final rrect = _rrect(rect).inflate(side.strokeOffset / 2);
    canvas.drawRRect(rrect, side.toPaint());
  }

  @override
  ShapeBorder scale(double t) {
    return ExpressiveRoundedBorder(
      radius: radius.isFinite ? radius * t : radius,
      side: side.scale(t),
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ExpressiveRoundedBorder) return _lerp(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ExpressiveRoundedBorder) return _lerp(this, b, t);
    return super.lerpTo(b, t);
  }

  static ExpressiveRoundedBorder _lerp(
    ExpressiveRoundedBorder a,
    ExpressiveRoundedBorder b,
    double t,
  ) {
    return _LerpedRoundedBorder(a, b, t);
  }

  @override
  bool operator ==(Object other) {
    return other is ExpressiveRoundedBorder &&
        other.runtimeType == runtimeType &&
        other.radius == radius &&
        other.side == side;
  }

  @override
  int get hashCode => Object.hash(radius, side);
}

/// Interpolates two rounded borders after clamping, so a stadium can morph
/// smoothly into a finite radius.
class _LerpedRoundedBorder extends ExpressiveRoundedBorder {
  new(this.a, this.b, this.t)
    : super(
        radius: b.radius,
        side: BorderSide.lerp(a.side, b.side, t.clamp(0.0, 1.0)),
      );

  final ExpressiveRoundedBorder a;
  final ExpressiveRoundedBorder b;
  final double t;

  @override
  double _effectiveRadius(Rect rect) {
    final value = lerpDouble(a.resolveRadius(rect), b.resolveRadius(rect), t)!;
    return value.clamp(0.0, rect.shortestSide / 2);
  }

  @override
  bool operator ==(Object other) {
    return other is _LerpedRoundedBorder &&
        other.a == a &&
        other.b == b &&
        other.t == t;
  }

  @override
  int get hashCode => Object.hash(a, b, t);
}
