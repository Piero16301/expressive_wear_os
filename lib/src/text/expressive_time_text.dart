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
class ExpressiveCurvedText extends StatelessWidget {
  const new({
    required this.text,
    this.placement = ExpressiveCurvedTextPlacement.top,
    this.style,
    this.color,
    this.inset = 10,
    super.key,
  });

  final String text;
  final ExpressiveCurvedTextPlacement placement;
  final TextStyle? style;
  final Color? color;

  /// Distance in logical pixels from the circular screen edge to the text
  /// centerline.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final baseStyle =
        style ??
        (placement == ExpressiveCurvedTextPlacement.top
            ? tokens.typography.arcMedium
            : tokens.typography.arcMediumBottom);
    final resolvedStyle = baseStyle.copyWith(color: color ?? scheme.onSurface);

    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _CurvedTextPainter(
          text: text,
          style: resolvedStyle,
          placement: placement,
          inset: inset,
        ),
      ),
    );
  }
}

class _CurvedTextPainter extends CustomPainter {
  const new({
    required this.text,
    required this.style,
    required this.placement,
    required this.inset,
  });

  final String text;
  final TextStyle style;
  final ExpressiveCurvedTextPlacement placement;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (text.isEmpty) return;
    final radius = math.min(size.width, size.height) / 2 - inset;
    if (radius <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final letterSpacing = style.letterSpacing ?? 0;

    final painters = <TextPainter>[];
    var totalWidth = 0.0;
    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      final tp = TextPainter(
        text: TextSpan(text: char, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      painters.add(tp);
      totalWidth += tp.width + letterSpacing;
    }
    if (painters.isNotEmpty) {
      totalWidth -= letterSpacing;
    }

    final totalAngle = totalWidth / radius;
    final isTop = placement == ExpressiveCurvedTextPlacement.top;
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
        oldDelegate.inset != inset;
  }
}

/// Top-edge curved clock widget (`TimeText` in the official Wear OS Figma kit)
/// supporting 12-hour and 24-hour formats, optional leading status text, and
/// user font-scaling (e.g. `1.24` for Largest).
class ExpressiveTimeText extends StatefulWidget {
  const new({
    this.time,
    this.use24HourFormat = true,
    this.leadingText,
    this.separator = ' · ',
    this.textScaleFactor = 1.0,
    this.color,
    this.leadingColor,
    this.style,
    this.inset = 11,
    super.key,
  });

  /// Fixed time to display. When null, tracks the live system clock every
  /// second.
  final DateTime? time;

  /// Whether to format in 24-hour (`10:09`) or 12-hour (`10:09 AM`) format.
  final bool use24HourFormat;

  /// Optional status prefix curved before the time (e.g. `"Workout"`).
  final String? leadingText;

  /// Separator inserted between [leadingText] and the formatted time.
  final String separator;

  /// Font scale multiplier (`1.0` Default, `1.24` Largest in Figma).
  final double textScaleFactor;

  final Color? color;
  final Color? leadingColor;
  final TextStyle? style;
  final double inset;

  @override
  State<ExpressiveTimeText> createState() => _ExpressiveTimeTextState();
}

class _ExpressiveTimeTextState extends State<ExpressiveTimeText> {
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
    final scaled = base.copyWith(
      fontSize: (base.fontSize ?? 15) * widget.textScaleFactor,
    );

    return ExpressiveCurvedText(
      text: text,
      style: scaled,
      color: widget.color,
      inset: widget.inset,
    );
  }
}
