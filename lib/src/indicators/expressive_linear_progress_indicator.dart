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
///
/// When [progress] is non-null, renders a determinate progress bar in
/// `0.0..1.0`. When [progress] is null (or constructed via
/// [ExpressiveLinearProgressIndicator.indeterminate]), renders an infinite
/// left-to-right indeterminate loading animation.
class ExpressiveLinearProgressIndicator extends StatefulWidget {
  const new({
    this.progress,
    this.sizePreset = ExpressiveLinearProgressSize.small,
    this.height,
    this.gap = 4,
    this.showStopIndicator = true,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.indicatorColor,
    this.trackColor,
    this.animate = true,
    this.indeterminateDuration = const Duration(milliseconds: 1800),
    this.semanticLabel,
    super.key,
  });

  /// Creates an indeterminate linear progress indicator that continuously
  /// sweeps from left to right without requiring a [progress] value.
  const new indeterminate({
    this.sizePreset = ExpressiveLinearProgressSize.small,
    this.height,
    this.gap = 4,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.indicatorColor,
    this.trackColor,
    this.animate = true,
    this.indeterminateDuration = const Duration(milliseconds: 1800),
    this.semanticLabel,
    super.key,
  }) : progress = null,
       showStopIndicator = false;

  /// Normalized progress in `0.0..1.0`, or `null` for indeterminate loading.
  final double? progress;
  final ExpressiveLinearProgressSize sizePreset;
  final double? height;
  final double gap;
  final bool showStopIndicator;
  final bool enabled;
  final ExpressiveColorRole role;
  final Color? indicatorColor;
  final Color? trackColor;
  final bool animate;

  /// Duration of one full indeterminate sweep cycle.
  final Duration indeterminateDuration;
  final String? semanticLabel;

  /// Whether this indicator is in indeterminate mode (`progress == null`).
  bool get isIndeterminate => progress == null;

  @override
  State<ExpressiveLinearProgressIndicator> createState() =>
      _ExpressiveLinearProgressIndicatorState();
}

class _ExpressiveLinearProgressIndicatorState
    extends State<ExpressiveLinearProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _shouldAnimateIndeterminate =>
      widget.progress == null && widget.animate && widget.enabled;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.indeterminateDuration,
    );
    if (_shouldAnimateIndeterminate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ExpressiveLinearProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.indeterminateDuration != oldWidget.indeterminateDuration) {
      _controller.duration = widget.indeterminateDuration;
      if (_shouldAnimateIndeterminate) {
        _controller.repeat();
      }
    }
    if (_shouldAnimateIndeterminate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!_shouldAnimateIndeterminate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(
      context,
      role: widget.role,
      variant: ExpressiveVariant.surface,
      enabled: widget.enabled,
    );

    final activeColor = !widget.enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : (widget.indicatorColor ?? colors.accent);
    final inactiveColor = !widget.enabled
        ? scheme.onSurface.withValues(alpha: 0.12)
        : (widget.trackColor ?? activeColor.withValues(alpha: 0.22));
    final barHeight = widget.height ?? widget.sizePreset.height;
    final textDirection = Directionality.of(context);

    if (widget.progress == null) {
      Widget buildIndeterminateBar(double animationValue) {
        return SizedBox(
          height: barHeight,
          width: double.infinity,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _IndeterminateLinearProgressPainter(
                animationValue: animationValue,
                gap: widget.gap,
                indicatorColor: activeColor,
                trackColor: inactiveColor,
                textDirection: textDirection,
              ),
            ),
          ),
        );
      }

      return Semantics(
        label: widget.semanticLabel,
        child: widget.animate && widget.enabled
            ? AnimatedBuilder(
                animation: _controller,
                builder: (context, _) =>
                    buildIndeterminateBar(_controller.value),
              )
            : buildIndeterminateBar(0.35),
      );
    }

    final clamped = widget.progress!.clamp(0.0, 1.0);
    final curve = ExpressiveSpringCurve(tokens.motion.defaultSpatial);

    Widget buildDeterminateBar(double v) {
      return SizedBox(
        height: barHeight,
        width: double.infinity,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _LinearProgressPainter(
              progress: v,
              gap: widget.gap,
              showStopIndicator: widget.showStopIndicator,
              indicatorColor: activeColor,
              trackColor: inactiveColor,
              textDirection: textDirection,
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: widget.semanticLabel,
      value: '${(clamped * 100).round()}%',
      child: widget.animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(end: clamped),
              duration: curve.duration,
              curve: curve,
              builder: (context, v, _) =>
                  buildDeterminateBar(v.clamp(0.0, 1.0)),
            )
          : buildDeterminateBar(clamped),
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
    required this.textDirection,
  });

  final double progress;
  final double gap;
  final bool showStopIndicator;
  final Color indicatorColor;
  final Color trackColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final r = Radius.circular(h / 2);
    final w = size.width;
    if (w <= 0 || h <= 0) return;

    canvas.save();
    if (textDirection == TextDirection.rtl) {
      canvas
        ..translate(w, 0)
        ..scale(-1, 1);
    }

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

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LinearProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.gap != gap ||
        oldDelegate.showStopIndicator != showStopIndicator ||
        oldDelegate.indicatorColor != indicatorColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.textDirection != textDirection;
  }
}

class _IndeterminateLinearProgressPainter extends CustomPainter {
  const new({
    required this.animationValue,
    required this.gap,
    required this.indicatorColor,
    required this.trackColor,
    required this.textDirection,
  });

  final double animationValue;
  final double gap;
  final Color indicatorColor;
  final Color trackColor;
  final TextDirection textDirection;

  static const Curve _line1Head = Interval(
    0,
    750 / 1800,
    curve: Cubic(0.2, 0, 0.8, 1),
  );
  static const Curve _line1Tail = Interval(
    333 / 1800,
    (333 + 750) / 1800,
    curve: Cubic(0.4, 0, 1, 1),
  );
  static const Curve _line2Head = Interval(
    1000 / 1800,
    (1000 + 567) / 1800,
    curve: Cubic(0, 0, 0.65, 1),
  );
  static const Curve _line2Tail = Interval(
    1267 / 1800,
    (1267 + 533) / 1800,
    curve: Cubic(0.1, 0, 0.45, 1),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    final r = Radius.circular(h / 2);
    final trackPaint = Paint()..color = trackColor;
    final activePaint = Paint()..color = indicatorColor;

    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, r));
    if (textDirection == TextDirection.rtl) {
      canvas
        ..translate(w, 0)
        ..scale(-1, 1);
    }

    final t = animationValue.clamp(0.0, 1.0);
    final x1Start = _line1Tail.transform(t) * w;
    final x1End = _line1Head.transform(t) * w;
    final x2Start = _line2Tail.transform(t) * w;
    final x2End = _line2Head.transform(t) * w;

    final activeSegments = <(double, double)>[
      if (x1End - x1Start > 0.5) (x1Start, x1End),
      if (x2End - x2Start > 0.5) (x2Start, x2End),
    ]..sort((a, b) => a.$1.compareTo(b.$1));

    if (activeSegments.isEmpty) {
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), r),
          trackPaint,
        )
        ..restore();
      return;
    }

    for (final (start, end) in activeSegments) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(start, 0, end, h), r),
        activePaint,
      );
    }

    // Draw inactive track segments around and between active segments with gap.
    var cursor = 0.0;
    for (final (start, end) in activeSegments) {
      final trackEnd = start - gap;
      if (trackEnd - cursor > 0.5) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(cursor, 0, trackEnd, h), r),
          trackPaint,
        );
      }
      cursor = end + gap;
    }
    if (w - cursor > 0.5) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(cursor, 0, w, h), r),
        trackPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _IndeterminateLinearProgressPainter oldDelegate,
  ) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.gap != gap ||
        oldDelegate.indicatorColor != indicatorColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.textDirection != textDirection;
  }
}
