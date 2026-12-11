import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Height presets for [ExpressiveLinearProgressIndicator] matching Figma
/// `Progress-Indicator-Linear` (`Size=Small (8 dp) / Large (12 dp)`).
enum ExpressiveLinearProgressSize {
  /// Small bar (8 dp height).
  small(8),

  /// Large bar (12 dp height).
  large(12);

  new(this.height);
  final double height;
}

/// Horizontal Material 3 Expressive linear progress bar with pill ends,
/// indicator/track gap, and trailing stop dot (`Progress-Indicator-Linear` in
/// the official Wear OS Figma kit).
class ExpressiveLinearProgressIndicator extends StatelessWidget {
  const new({
    required this.progress,
    this.sizePreset = ExpressiveLinearProgressSize.small,
    this.height,
    this.gap = 4,
    this.showStopIndicator = true,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.indicatorColor,
    this.trackColor,
    this.animate = true,
    this.semanticLabel,
    super.key,
  });

  /// Normalized progress in `0.0..1.0`.
  final double progress;
  final ExpressiveLinearProgressSize sizePreset;
  final double? height;
  final double gap;
  final bool showStopIndicator;
  final bool enabled;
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
        : (trackColor ?? activeColor.withValues(alpha: 0.22));
    final barHeight = height ?? sizePreset.height;
    final clamped = progress.clamp(0.0, 1.0);
    final curve = ExpressiveSpringCurve(tokens.motion.defaultSpatial);

    Widget buildBar(double v) {
      return SizedBox(
        height: barHeight,
        width: double.infinity,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _LinearProgressPainter(
              progress: v,
              gap: gap,
              showStopIndicator: showStopIndicator,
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
              builder: (context, v, _) => buildBar(v.clamp(0.0, 1.0)),
            )
          : buildBar(clamped),
    );
  }
}

class _LinearProgressPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.gap,
    required this.showStopIndicator,
    required this.indicatorColor,
    required this.trackColor,
  });

  final double progress;
  final double gap;
  final bool showStopIndicator;
  final Color indicatorColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final r = Radius.circular(h / 2);
    final w = size.width;
    if (w <= 0 || h <= 0) return;

    final trackPaint = Paint()..color = trackColor;
    final activePaint = Paint()..color = indicatorColor;

    final activeWidth = (w * progress).clamp(0.0, w);

    if (activeWidth > 0) {
      final drawnActive = activeWidth < h ? h : activeWidth;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, drawnActive, h), r),
        activePaint,
      );
      final trackLeft = drawnActive + gap;
      if (trackLeft < w) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(trackLeft, 0, w - trackLeft, h),
            r,
          ),
          trackPaint,
        );
      }
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), r),
        trackPaint,
      );
    }

    if (showStopIndicator && progress < 0.98) {
      final dotR = (h * 0.25).clamp(1.5, 3.0);
      canvas.drawCircle(Offset(w - h / 2, h / 2), dotR, activePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LinearProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.gap != gap ||
        oldDelegate.showStopIndicator != showStopIndicator ||
        oldDelegate.indicatorColor != indicatorColor ||
        oldDelegate.trackColor != trackColor;
  }
}
