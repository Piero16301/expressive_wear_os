import 'dart:math' as math;

import 'package:expressive_wear_os/src/buttons/expressive_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Wear OS pill button with an animated circular loading ring wrapping its
/// leading icon or avatar (`Button-Loading` in the official Figma kit).
class ExpressiveLoadingButton extends StatefulWidget {
  const new({
    required this.label,
    this.secondaryLabel,
    this.icon,
    this.iconData,
    this.loading = true,
    this.progress,
    this.iconSizePreset = ExpressiveButtonIconSize.standard,
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.enabled = true,
    this.onPressed,
    this.height = 52,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  });

  final String label;
  final String? secondaryLabel;
  final Widget? icon;
  final IconData? iconData;
  final bool loading;

  /// Determinate progress in `0.0..1.0`. When null and [loading] is true, an
  /// indeterminate spinning arc is rendered.
  final double? progress;
  final ExpressiveButtonIconSize iconSizePreset;
  final ExpressiveVariant variant;
  final ExpressiveColorRole role;
  final bool enabled;
  final VoidCallback? onPressed;
  final double height;
  final String? semanticLabel;
  final bool? hapticFeedback;

  @override
  State<ExpressiveLoadingButton> createState() =>
      _ExpressiveLoadingButtonState();
}

class _ExpressiveLoadingButtonState extends State<ExpressiveLoadingButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.loading && widget.progress == null) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ExpressiveLoadingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loading && widget.progress == null) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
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
    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(
      context,
      role: widget.role,
      variant: widget.variant,
      enabled: widget.enabled,
    );
    final ringSize = widget.iconSizePreset.size;
    final hasSub =
        widget.secondaryLabel != null && widget.secondaryLabel!.isNotEmpty;

    return ExpressiveInteractiveSurface(
      backgroundColor: colors.container,
      foregroundColor: colors.content,
      radius: ExpressiveShapes.full,
      pressedRadius: tokens.shapes.medium,
      borderSide: colors.border,
      onTap: widget.onPressed,
      enabled: widget.enabled,
      semanticLabel: widget.semanticLabel ?? widget.label,
      constraints: BoxConstraints(minHeight: widget.height),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      hapticFeedback: widget.hapticFeedback,
      child: Row(
        children: [
          SizedBox(
            width: ringSize,
            height: ringSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (widget.icon != null || widget.iconData != null)
                  IconTheme.merge(
                    data: IconThemeData(
                      color: colors.accent,
                      size: ringSize * 0.48,
                    ),
                    child: widget.icon ?? Icon(widget.iconData),
                  ),
                if (widget.loading)
                  RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        return CustomPaint(
                          size: Size.square(ringSize),
                          painter: _LoadingRingPainter(
                            color: colors.accent,
                            trackColor: colors.accent.withValues(alpha: 0.22),
                            rotation: _controller.value * 2 * math.pi,
                            progress: widget.progress,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  maxLines: hasSub ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.labelMedium.copyWith(
                    color: colors.content,
                  ),
                ),
                if (hasSub)
                  Text(
                    widget.secondaryLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.bodySmall.copyWith(
                      color: colors.secondaryContent,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingRingPainter extends CustomPainter {
  const new({
    required this.color,
    required this.trackColor,
    required this.rotation,
    required this.progress,
  });

  final Color color;
  final Color trackColor;
  final double rotation;
  final double? progress;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 2.5;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawOval(arcRect, trackPaint);

    final indicatorPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (progress != null) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        2 * math.pi * progress!.clamp(0.0, 1.0),
        false,
        indicatorPaint,
      );
    } else {
      canvas.drawArc(
        arcRect,
        rotation - math.pi / 2,
        math.pi * 0.75,
        false,
        indicatorPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LoadingRingPainter oldDelegate) {
    return oldDelegate.rotation != rotation ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor;
  }
}
