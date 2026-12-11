import 'dart:math' as math;

import 'package:expressive_wear_os/src/foundation/expressive_breakpoints.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A single data point rendered inside an [ExpressiveChart].
@immutable
class ExpressiveChartEntry {
  /// Creates a chart entry.
  const new({required this.value, this.label, this.highlighted = false});

  /// Numeric value of this bar or point.
  final double value;

  /// Optional x-axis label beneath the entry (e.g. `"M"`, `"T"`, `"W"`).
  final String? label;

  /// Whether this entry is emphasized with the highlight color (e.g. today's
  /// peak bar).
  final bool highlighted;
}

/// Visual style of an [ExpressiveChart].
enum ExpressiveChartType {
  /// Rounded vertical capsule bars with optional gridlines and axis labels.
  bar,

  /// Smooth line chart with subtle gradient fill beneath the curve.
  line,
}

/// Compact Wear OS bar or line chart wrapped in an expressive container,
/// inheriting all colors from the active [ColorScheme] and animating with
/// spring physics.
class ExpressiveChart extends StatelessWidget {
  /// Creates a bar chart.
  const new bar({
    required this.entries,
    this.maxValue,
    this.yAxisLabels,
    this.showYAxisLabels,
    this.showGridLines = true,
    this.role = ExpressiveColorRole.primary,
    this.highlightRole = ExpressiveColorRole.tertiary,
    this.variant = ExpressiveVariant.surface,
    this.backgroundColor,
    this.barColor,
    this.highlightColor,
    this.mutedColor,
    this.gridColor,
    this.labelColor,
    this.height = 96,
    this.padding = const EdgeInsets.fromLTRB(12, 10, 12, 8),
    this.radius,
    this.animate = true,
    this.semanticLabel,
    super.key,
  }) : type = ExpressiveChartType.bar;

  /// Creates a line chart.
  const new line({
    required this.entries,
    this.height = 96,
    this.padding = const EdgeInsets.fromLTRB(12, 10, 12, 8),
    this.radius,
    this.animate = true,
    this.maxValue,
    this.yAxisLabels,
    this.showYAxisLabels,
    this.showGridLines = true,
    this.role = ExpressiveColorRole.primary,
    this.highlightRole = ExpressiveColorRole.tertiary,
    this.variant = ExpressiveVariant.surface,
    this.backgroundColor,
    this.barColor,
    this.highlightColor,
    this.mutedColor,
    this.gridColor,
    this.labelColor,
    this.semanticLabel,
    super.key,
  }) : type = ExpressiveChartType.line;

  /// Chart visualization type.
  final ExpressiveChartType type;

  /// Ordered data points to plot.
  final List<ExpressiveChartEntry> entries;

  /// Optional upper bound for the y-axis. Defaults to the highest entry value.
  final double? maxValue;

  /// Optional trailing y-axis labels ordered from top to bottom (e.g.
  /// `['2h', '1h', '0m']`).
  final List<String>? yAxisLabels;

  /// Whether [yAxisLabels] are shown. Defaults to `true` on large screens
  /// (`>= 225 dp`) and `false` on small screens, matching the Wear OS kit.
  final bool? showYAxisLabels;

  /// Whether horizontal reference gridlines are painted.
  final bool showGridLines;

  /// Color role for standard bars/lines.
  final ExpressiveColorRole role;

  /// Color role for highlighted entries.
  final ExpressiveColorRole highlightRole;

  /// Container emphasis variant. Defaults to [ExpressiveVariant.surface].
  final ExpressiveVariant variant;

  /// Overrides the container background color.
  final Color? backgroundColor;

  /// Overrides the standard bar or line stroke color.
  final Color? barColor;

  /// Overrides the highlighted bar or point color.
  final Color? highlightColor;

  /// Overrides the color of zero/minimal bars.
  final Color? mutedColor;

  /// Overrides the horizontal gridline color.
  final Color? gridColor;

  /// Overrides the axis label color.
  final Color? labelColor;

  /// Total height of the chart container. Defaults to `96`.
  final double height;

  /// Inner padding of the chart container.
  final EdgeInsetsGeometry padding;

  /// Overrides the container corner radius. Defaults to `shapes.medium`.
  final double? radius;

  /// Whether bars/lines animate in with the theme's spring curve.
  final bool animate;

  /// Optional accessibility label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final isLarge = ExpressiveBreakpoints.isLarge(context);

    final containerColors = ExpressiveColors.of(
      context,
      role: role,
      variant: variant,
    );
    final highlightColors = ExpressiveColors.of(
      context,
      role: highlightRole,
      variant: ExpressiveVariant.surface,
    );

    final bg = backgroundColor ?? containerColors.container;
    final primaryStroke = barColor ?? containerColors.accent;
    final activeHighlight = highlightColor ?? highlightColors.accent;
    final inactiveBar = mutedColor ?? primaryStroke.withValues(alpha: 0.35);
    final effectiveGrid =
        gridColor ?? scheme.outlineVariant.withValues(alpha: 0.4);
    final effectiveLabel = labelColor ?? containerColors.secondaryContent;

    final displayYAxis =
        (showYAxisLabels ?? isLarge) &&
        yAxisLabels != null &&
        yAxisLabels!.isNotEmpty;
    final hasXAxis = entries.any((e) => e.label != null && e.label!.isNotEmpty);

    final computedMax =
        maxValue ??
        entries.fold<double>(0, (prev, e) => math.max(prev, e.value));
    final safeMax = computedMax <= 0 ? 1.0 : computedMax;
    final springCurve = ExpressiveSpringCurve(tokens.motion.slowSpatial);

    final axisStyle = tokens.typography.bodyExtraSmall.copyWith(
      fontSize: 10,
      height: 1.1,
      color: effectiveLabel,
    );

    Widget buildPlot(double factor) {
      return RepaintBoundary(
        child: CustomPaint(
          painter: type == ExpressiveChartType.bar
              ? _BarChartPainter(
                  entries: entries,
                  maxValue: safeMax,
                  progress: factor,
                  barColor: primaryStroke,
                  highlightColor: activeHighlight,
                  mutedColor: inactiveBar,
                  gridColor: effectiveGrid,
                  showGridLines: showGridLines,
                  gridCount: displayYAxis ? yAxisLabels!.length : 3,
                )
              : _LineChartPainter(
                  entries: entries,
                  maxValue: safeMax,
                  progress: factor,
                  lineColor: primaryStroke,
                  highlightColor: activeHighlight,
                  gridColor: effectiveGrid,
                  showGridLines: showGridLines,
                  gridCount: displayYAxis ? yAxisLabels!.length : 3,
                ),
        ),
      );
    }

    return Semantics(
      label: semanticLabel,
      child: Container(
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius ?? tokens.shapes.medium),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: SizedBox.expand(
                      child: animate
                          ? TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: springCurve.duration,
                              curve: springCurve,
                              builder: (context, value, _) =>
                                  buildPlot(value.clamp(0.0, 1.15)),
                            )
                          : buildPlot(1),
                    ),
                  ),
                  if (hasXAxis) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        for (final entry in entries)
                          Expanded(
                            child: Text(
                              entry.label ?? '',
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              style: axisStyle,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (displayYAxis) ...[
              const SizedBox(width: 6),
              Padding(
                padding: EdgeInsets.only(bottom: hasXAxis ? 14 : 0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final label in yAxisLabels!)
                      Text(label, maxLines: 1, style: axisStyle),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const new({
    required this.entries,
    required this.maxValue,
    required this.progress,
    required this.barColor,
    required this.highlightColor,
    required this.mutedColor,
    required this.gridColor,
    required this.showGridLines,
    required this.gridCount,
  });

  final List<ExpressiveChartEntry> entries;
  final double maxValue;
  final double progress;
  final Color barColor;
  final Color highlightColor;
  final Color mutedColor;
  final Color gridColor;
  final bool showGridLines;
  final int gridCount;

  @override
  void paint(Canvas canvas, Size size) {
    if (showGridLines && gridCount >= 2) {
      final gridPaint = Paint()
        ..color = gridColor
        ..strokeWidth = 1;
      for (var i = 0; i < gridCount; i++) {
        final y = size.height * (i / (gridCount - 1));
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    if (entries.isEmpty) return;

    final slotWidth = size.width / entries.length;
    final barWidth = (slotWidth * 0.56).clamp(4.0, 14.0);
    final barRadius = Radius.circular(barWidth / 2);

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final normalized = (entry.value / maxValue).clamp(0.0, 1.0);
      final isMinimal = normalized <= 0.08;
      final barHeight = isMinimal
          ? barWidth * 0.75
          : (size.height * normalized * progress).clamp(barWidth, size.height);
      final left = i * slotWidth + (slotWidth - barWidth) / 2;
      final rect = Rect.fromLTWH(
        left,
        size.height - barHeight,
        barWidth,
        barHeight,
      );

      final paint = Paint()
        ..color = entry.highlighted
            ? highlightColor
            : (isMinimal ? mutedColor : barColor);

      canvas.drawRRect(RRect.fromRectAndRadius(rect, barRadius), paint);
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter oldDelegate) {
    return oldDelegate.entries != entries ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.progress != progress ||
        oldDelegate.barColor != barColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.mutedColor != mutedColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.showGridLines != showGridLines;
  }
}

class _LineChartPainter extends CustomPainter {
  const new({
    required this.entries,
    required this.maxValue,
    required this.progress,
    required this.lineColor,
    required this.highlightColor,
    required this.gridColor,
    required this.showGridLines,
    required this.gridCount,
  });

  final List<ExpressiveChartEntry> entries;
  final double maxValue;
  final double progress;
  final Color lineColor;
  final Color highlightColor;
  final Color gridColor;
  final bool showGridLines;
  final int gridCount;

  @override
  void paint(Canvas canvas, Size size) {
    if (showGridLines && gridCount >= 2) {
      final gridPaint = Paint()
        ..color = gridColor
        ..strokeWidth = 1;
      for (var i = 0; i < gridCount; i++) {
        final y = size.height * (i / (gridCount - 1));
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    if (entries.isEmpty) return;

    const verticalInset = 4.0;
    final usableHeight = math.max(1, size.height - verticalInset * 2);
    final points = <Offset>[];

    for (var i = 0; i < entries.length; i++) {
      final x = entries.length == 1
          ? size.width / 2
          : (size.width * (i / (entries.length - 1)));
      final normalized = (entries[i].value / maxValue).clamp(0.0, 1.0);
      final y =
          size.height -
          verticalInset -
          (usableHeight * normalized * progress.clamp(0.0, 1.0));
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final midX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.28),
          lineColor.withValues(alpha: 0),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, strokePaint);

    for (var i = 0; i < entries.length; i++) {
      if (entries[i].highlighted) {
        canvas.drawCircle(points[i], 4, Paint()..color = highlightColor);
      }
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter oldDelegate) {
    return oldDelegate.entries != entries ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.progress != progress ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.showGridLines != showGridLines;
  }
}
