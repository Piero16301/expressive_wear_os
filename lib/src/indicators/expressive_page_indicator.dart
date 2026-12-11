import 'dart:async';
import 'dart:math' as math;

import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_rotary_input.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:material_ui/material_ui.dart';

/// Placement of [ExpressivePageIndicator] matching Figma `Page-Indicator`
/// (`Position=Horizontal-Bottom / Vertical-Right / Vertical-Left`).
enum ExpressivePageIndicatorPosition {
  /// Curved along the bottom edge (6 o'clock).
  horizontalBottom,

  /// Curved along the right edge (3 o'clock).
  verticalRight,

  /// Curved along the left edge (9 o'clock).
  verticalLeft,
}

/// Curved Wear OS page indicator (`Page-Indicator` in the official Figma kit)
/// supporting 2 to 7+ pages with a curved black background capsule, sliding
/// window shrinkage on edge dots when `pageCount >= 6`, and automatic
/// fade-out after page transitions (matching `ExpressiveScrollbar`).
class ExpressivePageIndicator extends StatefulWidget {
  const new({
    required this.pageCount,
    required this.currentPage,
    this.controller,
    this.onPageChanged,
    this.position = ExpressivePageIndicatorPosition.horizontalBottom,
    this.selectedColor,
    this.unselectedColor,
    this.backgroundColor,
    this.showBackground = true,
    this.dotSize = 6,
    this.margin = 5,
    this.maxVisibleDots = 6,
    this.autoHide = true,
    this.hideDelay = const Duration(milliseconds: 1500),
    this.fadeDuration = const Duration(milliseconds: 300),
    this.enableRotary = false,
    this.invertRotary = false,
    this.focusNode,
    this.rotaryStepThreshold = 28.0,
    super.key,
  }) : assert(pageCount >= 1, 'pageCount must be >= 1'),
       assert(
         rotaryStepThreshold > 0,
         'rotaryStepThreshold must be greater than 0',
       );

  final int pageCount;

  /// Current active page index (fractional values supported for smooth
  /// `PageController` transitions).
  final double currentPage;

  /// Optional [PageController] animated when [enableRotary] is `true`.
  final PageController? controller;

  /// Optional callback invoked when the page changes via rotary crown input.
  final ValueChanged<int>? onPageChanged;
  final ExpressivePageIndicatorPosition position;

  /// Color of the active page dot. Defaults to `Colors.white`
  /// (`background/on-background` in Figma) when [showBackground] is true.
  final Color? selectedColor;

  /// Color of inactive page dots. Defaults to translucent white when
  /// [showBackground] is true.
  final Color? unselectedColor;

  /// Color of the curved capsule container behind the dots. Defaults to
  /// `Colors.black` (`#000000`, `background/background` in Figma) when
  /// [showBackground] is true.
  final Color? backgroundColor;

  /// Whether to draw the curved background capsule behind the indicator dots.
  final bool showBackground;

  /// Diameter of each dot in logical pixels (`6 dp` in Figma).
  final double dotSize;

  /// Distance in logical pixels from the circular screen edge to the outer edge
  /// of the dots (`5 dp` in Figma, placing the `12 dp` black capsule `2 dp`
  /// from the screen bezel).
  final double margin;

  final int maxVisibleDots;

  /// Whether the indicator automatically fades out after [hideDelay] once page
  /// movement stops, and reappears when [currentPage] changes again.
  final bool autoHide;

  /// How long the indicator stays visible after the last page movement before
  /// fading out (matches `ExpressiveScrollbar`'s `1500 ms` delay).
  final Duration hideDelay;

  /// Duration of the fade-in / fade-out opacity transition.
  final Duration fadeDuration;

  /// Enables Wear OS rotary crown page navigation. Defaults to `false` so
  /// pages containing `ExpressiveScrollbar`, `ExpressiveSlider`,
  /// `ExpressiveStepper`, or `ExpressiveMediaPlayer` don't compete for rotary
  /// events.
  final bool enableRotary;

  /// When true, reverses the rotary crown page direction.
  final bool invertRotary;

  /// Optional focus node scoping rotary input to when focused.
  final FocusNode? focusNode;

  /// Accumulated rotary delta required to advance or rewind one page.
  final double rotaryStepThreshold;

  @override
  State<ExpressivePageIndicator> createState() =>
      _ExpressivePageIndicatorState();
}

class _ExpressivePageIndicatorState extends State<ExpressivePageIndicator> {
  bool _isVisible = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    if (widget.autoHide && widget.pageCount > 1) {
      _scheduleHide();
    }
  }

  @override
  void didUpdateWidget(covariant ExpressivePageIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.autoHide) {
      _hideTimer?.cancel();
      if (!_isVisible) {
        _isVisible = true;
      }
      return;
    }

    if (widget.currentPage != oldWidget.currentPage ||
        widget.pageCount != oldWidget.pageCount ||
        widget.autoHide != oldWidget.autoHide) {
      _showIndicator();
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _showIndicator() {
    if (!widget.autoHide) return;
    if (!_isVisible) {
      setState(() => _isVisible = true);
    }
    _scheduleHide();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(widget.hideDelay, () {
      if (mounted) {
        setState(() => _isVisible = false);
      }
    });
  }

  void _handleRotaryStep(int step) {
    final delta = widget.invertRotary ? -step : step;
    final controller = widget.controller;
    final current = (controller != null && controller.hasClients)
        ? (controller.page ?? widget.currentPage).round()
        : widget.currentPage.round();
    final next = (current + delta).clamp(0, widget.pageCount - 1);

    if (next == current) {
      unawaited(
        ExpressiveRotaryInput.performHaptic(
          context,
          type: ExpressiveRotaryHapticType.limit,
        ),
      );
      return;
    }

    unawaited(ExpressiveRotaryInput.performHaptic(context));
    _showIndicator();
    if (controller != null && controller.hasClients) {
      controller.animateToPage(
        next,
        duration: ExpressiveMotion.fastDuration,
        curve: Curves.easeOutCubic,
      );
    }
    widget.onPageChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveBackground = widget.showBackground
        ? (widget.backgroundColor ?? Colors.black)
        : null;
    final effectiveSelected =
        widget.selectedColor ??
        (widget.showBackground ? Colors.white : scheme.onSurface);
    final effectiveUnselected =
        widget.unselectedColor ??
        (widget.showBackground
            ? Colors.white.withValues(alpha: 0.38)
            : scheme.onSurface.withValues(alpha: 0.34));

    final indicator = IgnorePointer(
      child: AnimatedOpacity(
        opacity: _isVisible ? 1.0 : 0.0,
        duration: widget.fadeDuration,
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _PageIndicatorPainter(
              pageCount: widget.pageCount,
              currentPage: widget.currentPage.clamp(
                0.0,
                (widget.pageCount - 1).toDouble(),
              ),
              position: widget.position,
              selectedColor: effectiveSelected,
              unselectedColor: effectiveUnselected,
              backgroundColor: effectiveBackground,
              dotSize: widget.dotSize,
              margin: widget.margin,
              maxVisibleDots: widget.maxVisibleDots,
            ),
          ),
        ),
      ),
    );

    return ExpressiveRotaryListener(
      enabled: widget.enableRotary && widget.pageCount > 1,
      focusNode: widget.focusNode,
      stepThreshold: widget.rotaryStepThreshold,
      onStep: _handleRotaryStep,
      child: indicator,
    );
  }
}

class _PageIndicatorPainter extends CustomPainter {
  const new({
    required this.pageCount,
    required this.currentPage,
    required this.position,
    required this.selectedColor,
    required this.unselectedColor,
    required this.backgroundColor,
    required this.dotSize,
    required this.margin,
    required this.maxVisibleDots,
  });

  final int pageCount;
  final double currentPage;
  final ExpressivePageIndicatorPosition position;
  final Color selectedColor;
  final Color unselectedColor;
  final Color? backgroundColor;
  final double dotSize;
  final double margin;
  final int maxVisibleDots;

  @override
  void paint(Canvas canvas, Size size) {
    if (pageCount <= 1) return;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide / 2) - margin - dotSize / 2;
    if (radius <= 0) return;

    final visibleCount = math.min(pageCount, maxVisibleDots);
    final maxWindowStart = (pageCount - visibleCount).toDouble();
    final anchorSlot = (visibleCount - 1) ~/ 2;
    // Continuous sliding window so dots glide smoothly without jumping or
    // bouncing at half-page boundaries when pageCount > maxVisibleDots.
    final windowStart = maxWindowStart > 0
        ? (currentPage - anchorSlot).clamp(0.0, maxWindowStart)
        : 0.0;

    final stepAngle = (dotSize + 4) / radius;
    final totalSpan = stepAngle * (visibleCount - 1);

    final baseAngle = switch (position) {
      ExpressivePageIndicatorPosition.horizontalBottom => math.pi / 2,
      ExpressivePageIndicatorPosition.verticalRight => 0.0,
      ExpressivePageIndicatorPosition.verticalLeft => math.pi,
    };

    if (backgroundColor != null) {
      final bgStrokeWidth = dotSize + 6;
      final bgStartAngle = baseAngle - totalSpan / 2;
      final bgSweepAngle = totalSpan > 0 ? totalSpan : 0.0001;
      final bgPaint = Paint()
        ..color = backgroundColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = bgStrokeWidth
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        bgStartAngle,
        bgSweepAngle,
        false,
        bgPaint,
      );
    }

    const minEdgeScale = 0.65;
    final leftHiddenFactor = windowStart.clamp(0.0, 1.0);
    final rightHiddenFactor = (maxWindowStart - windowStart).clamp(0.0, 1.0);
    final leftEdgeScale = 1.0 - (1.0 - minEdgeScale) * leftHiddenFactor;
    final rightEdgeScale = 1.0 - (1.0 - minEdgeScale) * rightHiddenFactor;

    final firstPage = math.max(0, windowStart.floor() - 1);
    final lastPage = math.min(pageCount - 1, windowStart.ceil() + visibleCount);
    final lastSlot = (visibleCount - 1).toDouble();

    for (var pageIndex = firstPage; pageIndex <= lastPage; pageIndex++) {
      final slot = pageIndex - windowStart;
      if (slot <= -1.0 || slot >= visibleCount) continue;

      var edgeScale = 1.0;
      var opacity = 1.0;
      if (slot < 0.0) {
        final t = (1.0 + slot).clamp(0.0, 1.0);
        edgeScale = leftEdgeScale * t;
        opacity = t;
      } else if (slot < 1.0) {
        edgeScale = leftEdgeScale + (1.0 - leftEdgeScale) * slot;
      }

      if (slot > lastSlot) {
        final t = (1.0 - (slot - lastSlot)).clamp(0.0, 1.0);
        edgeScale = math.min(edgeScale, rightEdgeScale * t);
        opacity = math.min(opacity, t);
      } else if (slot > lastSlot - 1.0) {
        final distFromEnd = (lastSlot - slot).clamp(0.0, 1.0);
        final rightScale =
            rightEdgeScale + (1.0 - rightEdgeScale) * distFromEnd;
        edgeScale = math.min(edgeScale, rightScale);
      }

      if (opacity <= 0.0 || edgeScale <= 0.0) continue;

      // Compress entering/exiting dots slightly past the end slots so they
      // fade cleanly inside the curved capsule caps.
      final visualSlot = slot < 0.0
          ? slot * 0.5
          : (slot > lastSlot ? lastSlot + (slot - lastSlot) * 0.5 : slot);

      final offsetFromCenter = visualSlot - lastSlot / 2;
      // On bottom edge, pages go left-to-right (decreasing angle around +pi/2).
      // On right edge, pages go top-to-bottom (increasing angle around 0).
      // On left edge, pages go top-to-bottom (decreasing angle around pi).
      final angle = switch (position) {
        ExpressivePageIndicatorPosition.horizontalBottom =>
          baseAngle - offsetFromCenter * stepAngle,
        ExpressivePageIndicatorPosition.verticalRight =>
          baseAngle + offsetFromCenter * stepAngle,
        ExpressivePageIndicatorPosition.verticalLeft =>
          baseAngle - offsetFromCenter * stepAngle,
      };

      final dist = (currentPage - pageIndex).abs();
      final highlight = (1.0 - dist).clamp(0.0, 1.0);

      final r = (dotSize / 2) * edgeScale;
      final baseColor = Color.lerp(unselectedColor, selectedColor, highlight)!;
      final color = baseColor.withValues(alpha: baseColor.a * opacity);
      final dotCenter = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      canvas.drawCircle(dotCenter, r, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _PageIndicatorPainter oldDelegate) {
    return oldDelegate.pageCount != pageCount ||
        oldDelegate.currentPage != currentPage ||
        oldDelegate.position != position ||
        oldDelegate.selectedColor != selectedColor ||
        oldDelegate.unselectedColor != unselectedColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.dotSize != dotSize ||
        oldDelegate.margin != margin ||
        oldDelegate.maxVisibleDots != maxVisibleDots;
  }
}
