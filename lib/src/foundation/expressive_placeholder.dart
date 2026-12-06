import 'package:expressive_wear_os/src/buttons/expressive_icon_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Animated shimmer/pulse skeleton placeholders matching `Button-Placeholder`,
/// `Icon-Button-Placeholder`, and `Card-Placeholder` in the official Wear OS
/// Figma Design Kit.
class ExpressivePlaceholder extends StatefulWidget {
  const new({
    this.width,
    this.height = 52,
    this.radius,
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.animate = true,
    this.child,
    super.key,
  });

  /// Pill button skeleton (`Button-Placeholder`).
  const new button({
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.animate = true,
    this.width,
    this.height = 52,
    super.key,
  }) : radius = ExpressiveShapes.full,
       child = null;

  /// Circular icon button skeleton (`Icon-Button-Placeholder`).
  new iconButton({
    ExpressiveIconButtonSize sizePreset = ExpressiveIconButtonSize.standard,
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.animate = true,
    super.key,
  }) : width = sizePreset.diameter,
       height = sizePreset.diameter,
       radius = ExpressiveShapes.full,
       child = null;

  /// Card skeleton (`Card-Placeholder` — Tonal / Outline).
  const new card({
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.animate = true,
    this.width,
    this.height = 68,
    super.key,
  }) : radius = null,
       child = null;

  final double? width;
  final double height;
  final double? radius;
  final ExpressiveVariant variant;
  final ExpressiveColorRole role;
  final bool animate;
  final Widget? child;

  @override
  State<ExpressivePlaceholder> createState() => _ExpressivePlaceholderState();
}

class _ExpressivePlaceholderState extends State<ExpressivePlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ExpressivePlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.animate && _controller.isAnimating) {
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
    );
    final resolvedRadius = widget.radius ?? tokens.shapes.large;
    final effectiveRadius = resolvedRadius == ExpressiveShapes.full
        ? widget.height / 2
        : resolvedRadius;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final pulse = widget.animate ? 0.55 + (_controller.value * 0.45) : 0.8;
        final bg = widget.variant == ExpressiveVariant.outlined
            ? Colors.transparent
            : colors.container.withValues(alpha: pulse);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(effectiveRadius),
            border: colors.border != null
                ? Border.fromBorderSide(
                    colors.border!.copyWith(
                      color: colors.border!.color.withValues(alpha: pulse),
                    ),
                  )
                : null,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
