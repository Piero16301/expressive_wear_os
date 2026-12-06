import 'dart:math' as math;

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
/// supporting 2 to 7+ pages with sliding window shrinkage on edge dots when
/// `pageCount >= 6`.
class ExpressivePageIndicator extends StatelessWidget {
  const new({
    required this.pageCount,
    required this.currentPage,
    this.position = ExpressivePageIndicatorPosition.horizontalBottom,
    this.selectedColor,
    this.unselectedColor,
    this.dotSize = 6,
    this.margin = 8,
    this.maxVisibleDots = 6,
    super.key,
  }) : assert(pageCount >= 1, 'pageCount must be >= 1');

  final int pageCount;

  /// Current active page index (fractional values supported for smooth
  /// `PageController` transitions).
  final double currentPage;
  final ExpressivePageIndicatorPosition position;
  final Color? selectedColor;
  final Color? unselectedColor;
  final double dotSize;
  final double margin;
  final int maxVisibleDots;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _PageIndicatorPainter(
          pageCount: pageCount,
          currentPage: currentPage.clamp(0.0, (pageCount - 1).toDouble()),
          position: position,
          selectedColor: selectedColor ?? scheme.onSurface,
          unselectedColor:
              unselectedColor ?? scheme.onSurface.withValues(alpha: 0.34),
          dotSize: dotSize,
          margin: margin,
          maxVisibleDots: maxVisibleDots,
        ),
      ),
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
    required this.dotSize,
    required this.margin,
    required this.maxVisibleDots,
  });

  final int pageCount;
  final double currentPage;
  final ExpressivePageIndicatorPosition position;
  final Color selectedColor;
  final Color unselectedColor;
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
    // Sliding window start index when pageCount > maxVisibleDots
    var windowStart = 0;
    if (pageCount > maxVisibleDots) {
      final activeIdx = currentPage.round();
      windowStart = (activeIdx - (maxVisibleDots ~/ 2)).clamp(
        0,
        pageCount - maxVisibleDots,
      );
    }

    final stepAngle = (dotSize * 1.9) / radius;
    final totalSpan = stepAngle * (visibleCount - 1);

    final baseAngle = switch (position) {
      ExpressivePageIndicatorPosition.horizontalBottom => math.pi / 2,
      ExpressivePageIndicatorPosition.verticalRight => 0.0,
      ExpressivePageIndicatorPosition.verticalLeft => math.pi,
    };

    for (var i = 0; i < visibleCount; i++) {
      final pageIndex = windowStart + i;
      final offsetFromCenter = i - (visibleCount - 1) / 2;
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

      // Edge dot shrinkage when there are hidden pages before/after window
      var edgeScale = 1.0;
      if (i == 0 && windowStart > 0) {
        edgeScale = 0.65;
      } else if (i == visibleCount - 1 &&
          windowStart + visibleCount < pageCount) {
        edgeScale = 0.65;
      }

      final r = (dotSize / 2) * edgeScale * (0.85 + 0.30 * highlight);
      final color = Color.lerp(unselectedColor, selectedColor, highlight)!;
      final dotCenter = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      canvas.drawCircle(dotCenter, r, Paint()..color = color);
    }
    // Suppress unused totalSpan warning if needed
    assert(totalSpan >= 0, 'valid span');
  }

  @override
  bool shouldRepaint(covariant _PageIndicatorPainter oldDelegate) {
    return oldDelegate.pageCount != pageCount ||
        oldDelegate.currentPage != currentPage ||
        oldDelegate.position != position ||
        oldDelegate.selectedColor != selectedColor ||
        oldDelegate.unselectedColor != unselectedColor ||
        oldDelegate.dotSize != dotSize ||
        oldDelegate.margin != margin;
  }
}
