import 'dart:async';
import 'dart:math' as math;

import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Placement of curved arc text on a round Wear OS screen.
enum ExpressiveCurvedTextPlacement {
  /// Curves clockwise along the top edge (12 o'clock).
  top,

  /// Curves counter-clockwise along the bottom edge (6 o'clock) so glyphs stay
  /// upright.
  bottom,
}

/// Draws text along a circular arc matching the Wear OS Material 3 Expressive
/// `arcLarge`, `arcMedium`, and `arcSmall` typography tokens.
class ExpressiveCurvedText extends StatefulWidget {
  const new({
    required this.text,
    this.placement = ExpressiveCurvedTextPlacement.top,
    this.style,
    this.color,
    this.backgroundColor,
    this.backgroundPadding = const EdgeInsets.symmetric(
      horizontal: 6,
      vertical: 2,
    ),
    this.inset = 10,
    super.key,
  });

  final String text;
  final ExpressiveCurvedTextPlacement placement;
  final TextStyle? style;
  final Color? color;

  /// Optional curved capsule background drawn behind the text arc (e.g. the
  /// `#000000` curved scrim behind `TimeText` in the Wear OS Figma kit).
  final Color? backgroundColor;

  /// Padding around the text glyphs when [backgroundColor] is non-null.
  final EdgeInsets backgroundPadding;

  /// Distance in logical pixels from the circular screen edge to the text
  /// centerline.
  final double inset;

  @override
  State<ExpressiveCurvedText> createState() => _ExpressiveCurvedTextState();
}

class _ExpressiveCurvedTextState extends State<ExpressiveCurvedText> {
  String? _cachedText;
  TextStyle? _cachedStyle;
  List<TextPainter> _cachedPainters = const [];
  double _cachedTotalWidth = 0;
  double _cachedMaxCharHeight = 0;

  void _disposePainters() {
    for (final tp in _cachedPainters) {
      tp.dispose();
    }
    _cachedPainters = const [];
  }

  void _ensureLaidOut(String text, TextStyle style) {
    if (_cachedText == text && _cachedStyle == style) return;
    _disposePainters();

    _cachedText = text;
    _cachedStyle = style;

    if (text.isEmpty) {
      _cachedTotalWidth = 0;
      _cachedMaxCharHeight = 0;
      return;
    }

    final letterSpacing = style.letterSpacing ?? 0;
    final painters = <TextPainter>[];
    var totalWidth = 0.0;
    var maxCharHeight = 0.0;

    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      final tp = TextPainter(
        text: TextSpan(text: char, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      painters.add(tp);
      totalWidth += tp.width + letterSpacing;
      if (tp.height > maxCharHeight) {
        maxCharHeight = tp.height;
      }
    }
    if (painters.isNotEmpty) {
      totalWidth -= letterSpacing;
    }

    _cachedPainters = painters;
    _cachedTotalWidth = totalWidth;
    _cachedMaxCharHeight = maxCharHeight;
  }

  @override
  void dispose() {
    _disposePainters();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final baseStyle =
        widget.style ??
        (widget.placement == ExpressiveCurvedTextPlacement.top
            ? tokens.typography.arcMedium
            : tokens.typography.arcMediumBottom);
    final resolvedStyle = baseStyle.copyWith(
      color: widget.color ?? scheme.onSurface,
    );

    _ensureLaidOut(widget.text, resolvedStyle);

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _CurvedTextPainter(
            text: widget.text,
            style: resolvedStyle,
            painters: _cachedPainters,
            totalWidth: _cachedTotalWidth,
            maxCharHeight: _cachedMaxCharHeight,
            placement: widget.placement,
            inset: widget.inset,
            backgroundColor: widget.backgroundColor,
            backgroundPadding: widget.backgroundPadding,
          ),
        ),
      ),
    );
  }
}

class _CurvedTextPainter extends CustomPainter {
  const new({
    required this.text,
    required this.style,
    required this.painters,
    required this.totalWidth,
    required this.maxCharHeight,
    required this.placement,
    required this.inset,
    this.backgroundColor,
    this.backgroundPadding = const EdgeInsets.symmetric(
      horizontal: 6,
      vertical: 2,
    ),
  });

  final String text;
  final TextStyle style;
  final List<TextPainter> painters;
  final double totalWidth;
  final double maxCharHeight;
  final ExpressiveCurvedTextPlacement placement;
  final double inset;
  final Color? backgroundColor;
  final EdgeInsets backgroundPadding;

  @override
  void paint(Canvas canvas, Size size) {
    if (text.isEmpty || painters.isEmpty) return;
    final radius = math.min(size.width, size.height) / 2 - inset;
    if (radius <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final letterSpacing = style.letterSpacing ?? 0;

    final isTop = placement == ExpressiveCurvedTextPlacement.top;

    if (backgroundColor != null && maxCharHeight > 0) {
      final strokeWidth = maxCharHeight + backgroundPadding.vertical;
      final outerArcLength = totalWidth + backgroundPadding.horizontal;
      final centerlineArcLength = math.max<double>(
        0,
        outerArcLength - strokeWidth,
      );
      final bgSweepAngle = centerlineArcLength > 0
          ? centerlineArcLength / radius
          : 0.0001;
      final centerAngle = isTop ? -math.pi / 2 : math.pi / 2;
      final bgStartAngle = centerAngle - bgSweepAngle / 2;
      final bgPaint = Paint()
        ..color = backgroundColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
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

    final totalAngle = totalWidth / radius;
    var currentAngle = isTop
        ? -math.pi / 2 - totalAngle / 2
        : math.pi / 2 + totalAngle / 2;

    for (final tp in painters) {
      final charAngle = (tp.width + letterSpacing) / radius;
      final midAngle = isTop
          ? currentAngle + (tp.width / 2) / radius
          : currentAngle - (tp.width / 2) / radius;

      final x = center.dx + radius * math.cos(midAngle);
      final y = center.dy + radius * math.sin(midAngle);

      canvas
        ..save()
        ..translate(x, y)
        ..rotate(isTop ? midAngle + math.pi / 2 : midAngle - math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();

      currentAngle += isTop ? charAngle : -charAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _CurvedTextPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.style != style ||
        oldDelegate.placement != placement ||
        oldDelegate.inset != inset ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.backgroundPadding != backgroundPadding;
  }
}

/// Top-edge curved clock widget (`TimeText` in the official Wear OS Figma kit)
/// supporting 12-hour and 24-hour formats, curved black background capsule,
/// optional leading status text, and user font-scaling (e.g. `1.24` for
/// Largest).
class ExpressiveTimeText extends StatefulWidget {
  const new({
    this.time,
    this.use24HourFormat = true,
    this.leadingText,
    this.separator = ' · ',
    this.textScaleFactor = 1.0,
    this.color,
    this.leadingColor,
    this.backgroundColor,
    this.showBackground = true,
    this.style,
    this.inset,
    super.key,
  });

  /// Fixed time to display. When null, tracks the live system clock every
  /// second.
  final DateTime? time;

  /// Whether to format in 24-hour (`09:30`) or 12-hour (`9:30`) format.
  final bool use24HourFormat;

  /// Optional status prefix curved before the time (e.g. `"Workout"`).
  final String? leadingText;

  /// Separator inserted between [leadingText] and the formatted time.
  final String separator;

  /// Font scale multiplier (`1.0` Default, `1.24` Largest in Figma).
  final double textScaleFactor;

  /// Foreground color of the time digits. Defaults to `#CCCCCC`
  /// (`semantic/grey` in the Wear OS Figma kit) when [showBackground] is true.
  final Color? color;
  final Color? leadingColor;

  /// Color of the curved capsule scrim behind the time. Defaults to
  /// `Colors.black` (`#000000`, `background/background` in Figma) when
  /// [showBackground] is true.
  final Color? backgroundColor;

  /// Whether to draw the curved background capsule behind the time text.
  final bool showBackground;

  final TextStyle? style;

  /// Distance in logical pixels from the circular screen edge to the text
  /// centerline. When null, aligns the curved background capsule `2 dp` from
  /// the screen bezel (`13 dp` at default 15sp scale, `15 dp` at 124% scale).
  final double? inset;

  @override
  State<ExpressiveTimeText> createState() => _ExpressiveTimeTextState();
}

class _ExpressiveTimeTextState extends State<ExpressiveTimeText> {
  static const Color _figmaTimeTextColor = Color(0xFFCCCCCC);

  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.time == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        final now = DateTime.now();
        if (now.minute != _now.minute && mounted) {
          setState(() => _now = now);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final mm = dt.minute.toString().padLeft(2, '0');
    if (widget.use24HourFormat) {
      final hh = dt.hour.toString().padLeft(2, '0');
      return '$hh:$mm';
    }
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    return '$h12:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final dt = widget.time ?? _now;
    final timeStr = _formatTime(dt);
    final text = widget.leadingText != null && widget.leadingText!.isNotEmpty
        ? '${widget.leadingText}${widget.separator}$timeStr'
        : timeStr;

    final base = widget.style ?? tokens.typography.arcMedium;
    final scaledFontSize = (base.fontSize ?? 15) * widget.textScaleFactor;
    final scaled = base.copyWith(fontSize: scaledFontSize);
    final lineHeight = scaledFontSize * (scaled.height ?? 1.2);
    final effectiveInset = widget.inset ?? ((lineHeight + 4) / 2 + 2);
    final effectiveBackground = widget.showBackground
        ? (widget.backgroundColor ?? Colors.black)
        : null;
    final effectiveColor =
        widget.color ?? (widget.showBackground ? _figmaTimeTextColor : null);

    return ExpressiveCurvedText(
      text: text,
      style: scaled,
      color: effectiveColor,
      backgroundColor: effectiveBackground,
      inset: effectiveInset,
    );
  }
}
