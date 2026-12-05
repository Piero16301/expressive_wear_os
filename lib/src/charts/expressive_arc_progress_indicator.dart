import 'dart:math' as math;

import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Open-bottom circular arc progress indicator matching Wear OS Material 3
/// Expressive gauges, animated with the theme's spring motion tokens.
class ExpressiveArcProgressIndicator extends StatelessWidget {
  /// Creates an expressive arc progress indicator.
  const new({
    required this.progress,
    this.child,
    this.iconData,
    this.size = 56,
    this.strokeWidth = 6,
    this.sweepAngle = math.pi * 1.5,
    this.gapAngle = 0.22,
    this.role = ExpressiveColorRole.primary,
    this.indicatorColor,
    this.trackColor,
    this.iconColor,
    this.iconSize,
    this.animate = true,
    this.semanticLabel,
    super.key,
  }) : assert(
         child == null || iconData == null,
         'Provide either child or iconData, not both.',
       );

  /// Progress fraction clamped to `[0.0, 1.0]`.
  final double progress;

  /// Optional widget centered inside the arc.
  final Widget? child;

  /// Optional icon centered inside the arc.
  final IconData? iconData;

  /// Outer diameter of the gauge. Defaults to `56`.
  final double size;

  /// Thickness of the arc stroke. Defaults to `6`.
  final double strokeWidth;

  /// Total angular sweep of the arc in radians. Defaults to `270°`
  /// (`1.5 * pi`).
  final double sweepAngle;

  /// Angular gap in radians between the active indicator and the remaining
  /// track. Defaults to `0.22`.
  final double gapAngle;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Overrides the active arc color.
  final Color? indicatorColor;

  /// Overrides the inactive track color.
  final Color? trackColor;

  /// Overrides the centered icon color.
  final Color? iconColor;

  /// Size of [iconData]. Defaults to 42% of [size].
  final double? iconSize;

  /// Whether changes to [progress] animate with the theme's spring curve.
  final bool animate;

  /// Optional accessibility label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: ExpressiveVariant.surface,
    );

    final activeColor = indicatorColor ?? colors.accent;
    final inactiveColor = trackColor ?? activeColor.withValues(alpha: 0.22);
    final centerColor = iconColor ?? activeColor;
    final clamped = progress.clamp(0.0, 1.0);
    final springCurve = ExpressiveSpringCurve(tokens.motion.defaultSpatial);

    final centerWidget =
        child ??
        (iconData != null
            ? Icon(iconData, color: centerColor, size: iconSize ?? size * 0.42)
            : null);

    Widget buildGauge(double value) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ArcProgressPainter(
            progress: value,
            strokeWidth: strokeWidth,
            sweepAngle: sweepAngle,
            gapAngle: gapAngle,
            indicatorColor: activeColor,
            trackColor: inactiveColor,
          ),
          child: centerWidget != null ? Center(child: centerWidget) : null,
        ),
      );
    }

    return Semantics(
      label: semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(end: clamped),
              duration: springCurve.duration,
              curve: springCurve,
              builder: (context, value, _) => buildGauge(value.clamp(0.0, 1.0)),
            )
          : buildGauge(clamped),
    );
  }
}

class _ArcProgressPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.strokeWidth,
    required this.sweepAngle,
    required this.gapAngle,
    required this.indicatorColor,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final double sweepAngle;
  final double gapAngle;
  final Color indicatorColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    // Open at the bottom (centered around +pi/2).
    final startAngle = (math.pi / 2) + (2 * math.pi - sweepAngle) / 2;
    final activeSweep = sweepAngle * progress;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final indicatorPaint = Paint()
      ..color = indicatorColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (progress <= 0) {
      canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);
      return;
    }

    if (progress >= 1) {
      canvas.drawArc(rect, startAngle, sweepAngle, false, indicatorPaint);
      return;
    }

    canvas.drawArc(rect, startAngle, activeSweep, false, indicatorPaint);

    final trackStart = startAngle + activeSweep + gapAngle;
    final trackSweep = sweepAngle - activeSweep - gapAngle;
    if (trackSweep > 0.02) {
      canvas.drawArc(rect, trackStart, trackSweep, false, trackPaint);
    }
  }

  @override
  bool shouldRepaint(_ArcProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.sweepAngle != sweepAngle ||
        oldDelegate.gapAngle != gapAngle ||
        oldDelegate.indicatorColor != indicatorColor ||
        oldDelegate.trackColor != trackColor;
  }
}
