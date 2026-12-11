import 'dart:math' as math;

import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Arc length presets for [ExpressiveLevelIndicator] matching Figma
/// `Level-Indicator-RSB` (`Size=Short / Default / Long`).
enum ExpressiveLevelIndicatorSize {
  /// Short arc (44°).
  short(44),

  /// Default arc (72°).
  standard(72),

  /// Long arc (104°).
  long(104);

  new(this.sweepDegrees);
  final double sweepDegrees;
}

/// Curved edge level indicator (`Level-Indicator-RSB` in the official Wear OS
/// Figma kit) used with the rotary side button (RSB) for volume, brightness,
/// or stepper levels.
class ExpressiveLevelIndicator extends StatelessWidget {
  const new({
    required this.value,
    this.sizePreset = ExpressiveLevelIndicatorSize.standard,
    this.enabled = true,
    this.strokeWidth = 6,
    this.margin = 4,
    this.onLeftEdge = false,
    this.role = ExpressiveColorRole.primary,
    this.indicatorColor,
    this.trackColor,
    this.animate = true,
    this.semanticLabel,
    super.key,
  });

  /// Normalized level in `0.0..1.0`.
  final double value;
  final ExpressiveLevelIndicatorSize sizePreset;
  final bool enabled;
  final double strokeWidth;
  final double margin;

  /// Places the indicator along the left edge when true, or right edge
  /// (default).
  final bool onLeftEdge;
  final ExpressiveColorRole role;
  final Color? indicatorColor;
  final Color? trackColor;
  final bool animate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: ExpressiveVariant.surface,
      enabled: enabled,
    );

    final activeColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : (indicatorColor ?? colors.accent);
    final inactiveColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.12)
        : (trackColor ?? scheme.surfaceContainerHigh);
    final clamped = value.clamp(0.0, 1.0);
    final curve = ExpressiveSpringCurve(tokens.motion.fastSpatial);

    Widget buildArc(double v) {
      return IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _LevelIndicatorPainter(
              value: v,
              sweepDegrees: sizePreset.sweepDegrees,
              strokeWidth: strokeWidth,
              margin: margin,
              onLeftEdge: onLeftEdge,
              indicatorColor: activeColor,
              trackColor: inactiveColor,
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(end: clamped),
              duration: curve.duration,
              curve: curve,
              builder: (context, v, _) => buildArc(v.clamp(0.0, 1.0)),
            )
          : buildArc(clamped),
    );
  }
}

class _LevelIndicatorPainter extends CustomPainter {
  const new({
    required this.value,
    required this.sweepDegrees,
    required this.strokeWidth,
    required this.margin,
    required this.onLeftEdge,
    required this.indicatorColor,
    required this.trackColor,
  });

  final double value;
  final double sweepDegrees;
  final double strokeWidth;
  final double margin;
  final bool onLeftEdge;
  final Color indicatorColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide / 2) - strokeWidth / 2 - margin;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweepRad = sweepDegrees * math.pi / 180;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = indicatorColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (!onLeftEdge) {
      // Right edge: bottom -> top (increases upward)
      final bottomAngle = sweepRad / 2;
      canvas.drawArc(rect, -sweepRad / 2, sweepRad, false, trackPaint);
      if (value > 0) {
        canvas.drawArc(
          rect,
          bottomAngle,
          -sweepRad * value,
          false,
          activePaint,
        );
      }
    } else {
      // Left edge: bottom -> top
      final bottomAngle = math.pi - sweepRad / 2;
      canvas.drawArc(rect, math.pi - sweepRad / 2, sweepRad, false, trackPaint);
      if (value > 0) {
        canvas.drawArc(rect, bottomAngle, sweepRad * value, false, activePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LevelIndicatorPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.sweepDegrees != sweepDegrees ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.margin != margin ||
        oldDelegate.onLeftEdge != onLeftEdge ||
        oldDelegate.indicatorColor != indicatorColor ||
        oldDelegate.trackColor != trackColor;
  }
}
