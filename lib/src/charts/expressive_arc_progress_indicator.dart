import 'dart:math' as math;

import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Gap placement for [ExpressiveArcProgressIndicator] matching Figma
/// `Progress-Indicator` (`Type=Full / Top Gap / Bottom Gap`).
enum ExpressiveProgressGapType {
  /// Full 360° closed ring (`Type=Full`).
  full,

  /// Open gap at the top (`Type=Top Gap`, e.g. for TimeText clearance).
  topGap,

  /// Open gap at the bottom (`Type=Bottom Gap`).
  bottomGap,
}

/// Stroke thickness presets matching Figma `Stroke Width=Small / Medium`.
enum ExpressiveProgressStrokeWidth {
  /// Small stroke (4 dp).
  small(4),

  /// Medium stroke (8 dp).
  medium(8);

  new(this.width);
  final double width;
}

/// Circular/arc progress indicator matching Wear OS Material 3 Expressive
/// `Progress-Indicator` and `Progress-Indicator-Small` (supports full-screen,
/// 1–14 segments, Top/Bottom/Full gap, overflow > 1.0, and disabled state).
class ExpressiveArcProgressIndicator extends StatelessWidget {
  const new({
    required this.progress,
    this.child,
    this.iconData,
    this.size = 56,
    this.strokeWidth = 6,
    this.strokeWidthPreset,
    this.sweepAngle,
    this.gapType = ExpressiveProgressGapType.bottomGap,
    this.segments = 1,
    this.gapAngle = 0.12,
    this.allowOverflow = false,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.indicatorColor,
    this.overflowColor,
    this.trackColor,
    this.iconColor,
    this.iconSize,
    this.animate = true,
    this.semanticLabel,
    super.key,
  }) : assert(
         child == null || iconData == null,
         'Provide either child or iconData, not both.',
       ),
       assert(segments >= 1 && segments <= 14, 'segments must be 1..14');

  /// Full-screen edge-hugging circular progress indicator (`Progress-Indicator`
  /// 192×192 in Figma).
  const new fullScreen({
    required this.progress,
    this.child,
    this.gapType = ExpressiveProgressGapType.topGap,
    this.segments = 1,
    this.strokeWidthPreset = ExpressiveProgressStrokeWidth.medium,
    this.allowOverflow = false,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.indicatorColor,
    this.overflowColor,
    this.trackColor,
    this.animate = true,
    this.semanticLabel,
    super.key,
  }) : iconData = null,
       size = double.infinity,
       strokeWidth = 8,
       sweepAngle = null,
       gapAngle = 0.08,
       iconColor = null,
       iconSize = null;

  /// Progress fraction. Clamped to `[0.0, 1.0]` unless [allowOverflow] is true
  /// (where values `> 1.0` render an overflow wrap arc).
  final double progress;
  final Widget? child;
  final IconData? iconData;
  final double size;
  final double strokeWidth;
  final ExpressiveProgressStrokeWidth? strokeWidthPreset;
  final double? sweepAngle;
  final ExpressiveProgressGapType gapType;

  /// Number of discrete segments (1–14, matching Figma `Segments=1..14`).
  final int segments;
  final double gapAngle;

  /// When true, progress values above `1.0` render an overflow arc on top.
  final bool allowOverflow;
  final bool enabled;
  final ExpressiveColorRole role;
  final Color? indicatorColor;
  final Color? overflowColor;
  final Color? trackColor;
  final Color? iconColor;
  final double? iconSize;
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
        : (trackColor ?? activeColor.withValues(alpha: 0.22));
    final overColor = overflowColor ?? scheme.tertiary;
    final centerColor = iconColor ?? activeColor;
    final effectiveStroke = strokeWidthPreset?.width ?? strokeWidth;
    final effectiveSweep =
        sweepAngle ??
        (gapType == ExpressiveProgressGapType.full
            ? math.pi * 2
            : math.pi * 1.65);
    final target = allowOverflow
        ? progress.clamp(0.0, 2.0)
        : progress.clamp(0.0, 1.0);
    final springCurve = ExpressiveSpringCurve(tokens.motion.defaultSpatial);

    final centerWidget =
        child ??
        (iconData != null
            ? Icon(
                iconData,
                color: centerColor,
                size: iconSize ?? (size.isFinite ? size * 0.42 : 24),
              )
            : null);

    Widget buildGauge(double value) {
      final painter = _ArcProgressPainter(
        progress: value,
        strokeWidth: effectiveStroke,
        sweepAngle: effectiveSweep,
        gapType: gapType,
        segments: segments,
        gapAngle: gapAngle,
        indicatorColor: activeColor,
        overflowColor: overColor,
        trackColor: inactiveColor,
      );
      final painted = RepaintBoundary(
        child: CustomPaint(
          painter: painter,
          child: centerWidget != null ? Center(child: centerWidget) : null,
        ),
      );
      if (!size.isFinite) {
        return SizedBox.expand(
          child: Padding(padding: const EdgeInsets.all(4), child: painted),
        );
      }
      return SizedBox(width: size, height: size, child: painted);
    }

    return Semantics(
      label: semanticLabel,
      value: '${(target * 100).round()}%',
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(end: target),
              duration: springCurve.duration,
              curve: springCurve,
              builder: (context, value, _) => buildGauge(
                allowOverflow ? value.clamp(0.0, 2.0) : value.clamp(0.0, 1.0),
              ),
            )
          : buildGauge(target),
    );
  }
}

class _ArcProgressPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.strokeWidth,
    required this.sweepAngle,
    required this.gapType,
    required this.segments,
    required this.gapAngle,
    required this.indicatorColor,
    required this.overflowColor,
    required this.trackColor,
  });

  final double progress;
  final double strokeWidth;
  final double sweepAngle;
  final ExpressiveProgressGapType gapType;
  final int segments;
  final double gapAngle;
  final Color indicatorColor;
  final Color overflowColor;
  final Color trackColor;

  double get _startAngle => switch (gapType) {
    ExpressiveProgressGapType.full => -math.pi / 2,
    ExpressiveProgressGapType.topGap =>
      (-math.pi / 2) + (2 * math.pi - sweepAngle) / 2,
    ExpressiveProgressGapType.bottomGap =>
      (math.pi / 2) + (2 * math.pi - sweepAngle) / 2,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final startAngle = _startAngle;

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

    final overflowPaint = Paint()
      ..color = overflowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (segments > 1) {
      _paintSegmented(
        canvas,
        rect,
        startAngle,
        trackPaint,
        indicatorPaint,
        overflowPaint,
      );
      return;
    }

    final baseProgress = progress.clamp(0.0, 1.0);
    final overflowProgress = (progress - 1.0).clamp(0.0, 1.0);

    if (baseProgress <= 0) {
      canvas.drawArc(rect, startAngle, sweepAngle, false, trackPaint);
      return;
    }

    if (baseProgress >= 1) {
      canvas.drawArc(rect, startAngle, sweepAngle, false, indicatorPaint);
      if (overflowProgress > 0) {
        canvas.drawArc(
          rect,
          startAngle,
          sweepAngle * overflowProgress,
          false,
          overflowPaint,
        );
      }
      return;
    }

    final activeSweep = sweepAngle * baseProgress;
    canvas.drawArc(rect, startAngle, activeSweep, false, indicatorPaint);

    final trackStart = startAngle + activeSweep + gapAngle;
    final trackSweep = sweepAngle - activeSweep - gapAngle;
    if (trackSweep > 0.02) {
      canvas.drawArc(rect, trackStart, trackSweep, false, trackPaint);
    }
  }

  void _paintSegmented(
    Canvas canvas,
    Rect rect,
    double startAngle,
    Paint trackPaint,
    Paint indicatorPaint,
    Paint overflowPaint,
  ) {
    final radius = rect.width / 2;
    final isFull = gapType == ExpressiveProgressGapType.full;
    final totalGaps = isFull ? segments : segments - 1;
    // Account for round stroke caps extending by strokeWidth / 2 on each end.
    final capAngle = radius > 0 ? strokeWidth / radius : 0.0;
    final segGap = math.min(
      capAngle + gapAngle,
      (sweepAngle / segments) * 0.45,
    );
    final segSweep = (sweepAngle - segGap * totalGaps) / segments;
    if (segSweep <= 0) return;

    final baseProgress = progress.clamp(0.0, 1.0);
    final overflowProgress = (progress - 1.0).clamp(0.0, 1.0);
    final filledUnits = baseProgress * segments;
    final overflowUnits = overflowProgress * segments;

    for (var i = 0; i < segments; i++) {
      final segStart = startAngle + i * (segSweep + segGap);
      final fillFrac = (filledUnits - i).clamp(0.0, 1.0);
      final overFrac = (overflowUnits - i).clamp(0.0, 1.0);

      if (fillFrac <= 0) {
        canvas.drawArc(rect, segStart, segSweep, false, trackPaint);
      } else if (fillFrac >= 1) {
        canvas.drawArc(rect, segStart, segSweep, false, indicatorPaint);
      } else {
        canvas
          ..drawArc(rect, segStart, segSweep, false, trackPaint)
          ..drawArc(rect, segStart, segSweep * fillFrac, false, indicatorPaint);
      }

      if (overFrac > 0) {
        canvas.drawArc(
          rect,
          segStart,
          segSweep * overFrac,
          false,
          overflowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ArcProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.sweepAngle != sweepAngle ||
        oldDelegate.gapType != gapType ||
        oldDelegate.segments != segments ||
        oldDelegate.gapAngle != gapAngle ||
        oldDelegate.indicatorColor != indicatorColor ||
        oldDelegate.overflowColor != overflowColor ||
        oldDelegate.trackColor != trackColor;
  }
}
