import 'dart:async';
import 'dart:math' as math;

import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Height and proportional width presets for [ExpressiveEdgeButton] matching
/// the official Wear OS Material 3 Expressive Figma Design Kit (`Edge-Button`).
enum ExpressiveEdgeButtonSize {
  /// Compact edge button (46 dp, matching Figma `Small`).
  extraSmall(46, minWidth: 98, maxWidth: 128),

  /// Small edge button (46 dp, matching Figma `Small`).
  small(46, minWidth: 98, maxWidth: 128),

  /// Standard edge button (56 dp, matching Figma `Default`).
  medium(56, minWidth: 108, maxWidth: 136),

  /// Large edge button (70 dp, matching Figma `Large`).
  large(70, minWidth: 120, maxWidth: 148),

  /// Extra-large edge button (96 dp, matching Figma `Extra-Large`).
  extraLarge(96, minWidth: 136, maxWidth: 164);

  new(this.height, {required this.minWidth, required this.maxWidth});

  /// Target height in logical pixels.
  final double height;

  /// Default minimum width in logical pixels.
  final double minWidth;

  /// Default maximum width in logical pixels.
  final double maxWidth;
}

/// Bottom edge-hugging button whose lower contour follows the circular edge of
/// a Wear OS screen (e.g. `"More"`, `"Browse"`, or a centered icon).
class ExpressiveEdgeButton extends StatefulWidget {
  /// Creates an edge button.
  const new({
    this.label,
    this.icon,
    this.iconData,
    this.onPressed,
    this.onLongPress,
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.size = ExpressiveEdgeButtonSize.small,
    this.direction = Axis.horizontal,
    this.width,
    this.enabled = true,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    this.labelStyle,
    this.iconSize,
    this.semanticLabel,
    this.hapticFeedback,
    this.contentOpacity,
    super.key,
  }) : assert(
         label != null || icon != null || iconData != null,
         'Provide at least label, icon, or iconData.',
       ),
       assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Optional text label (e.g. `"More"` or `"Browse"`).
  final String? label;

  /// Optional custom icon widget.
  final Widget? icon;

  /// Optional icon data.
  final IconData? iconData;

  /// Called when the button is tapped.
  final VoidCallback? onPressed;

  /// Called when the button is long-pressed.
  final VoidCallback? onLongPress;

  /// Visual emphasis variant (`filled`, `tonal`, `surface`, or `outlined`).
  final ExpressiveVariant variant;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Height preset for the button.
  final ExpressiveEdgeButtonSize size;

  /// Layout direction for [label] and [icon]/[iconData].
  ///
  /// Defaults to [Axis.horizontal] (icon beside label). Use [Axis.vertical] for
  /// native Wear OS Material 3 Expressive tall edge buttons with the [label]
  /// centered above the icon.
  final Axis direction;

  /// Optional explicit width. Defaults to a proportional watch edge width.
  final double? width;

  /// Whether the button is enabled.
  final bool enabled;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved content color.
  final Color? foregroundColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the label text style.
  final TextStyle? labelStyle;

  /// Size of the icon. Defaults to `18` when [direction] is [Axis.vertical]
  /// and `20` when [direction] is [Axis.horizontal].
  final double? iconSize;

  /// Optional accessibility label.
  final String? semanticLabel;

  /// Overrides [ExpressiveWearTheme.hapticFeedback].
  final bool? hapticFeedback;

  /// Optional animation that fades the button's inner content (label and icon)
  /// without affecting container opacity or rebuilding the button.
  final Animation<double>? contentOpacity;

  @override
  State<ExpressiveEdgeButton> createState() => _ExpressiveEdgeButtonState();
}

class _ExpressiveEdgeButtonState extends State<ExpressiveEdgeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  bool _pressed = false;

  bool get _isInteractive =>
      widget.enabled &&
      (widget.onPressed != null || widget.onLongPress != null);

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController.unbounded(vsync: this, value: 1);
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    final motion = ExpressiveWearTheme.of(context).motion;
    final simulation = SpringSimulation(
      motion.fastSpatial,
      _scaleController.value,
      value ? motion.pressedScale : 1.0,
      _scaleController.velocity,
    );
    _scaleController.animateWith(simulation);
  }

  void _handleTap() {
    if (!_isInteractive || widget.onPressed == null) return;
    if (widget.hapticFeedback == true) {
      unawaited(ExpressiveHaptics.tap(context));
    }
    widget.onPressed!();
  }

  void _handleLongPress() {
    if (!_isInteractive || widget.onLongPress == null) return;
    final emitHaptic =
        widget.hapticFeedback ?? ExpressiveWearTheme.of(context).hapticFeedback;
    if (emitHaptic) unawaited(ExpressiveHaptics.longPress(context));
    widget.onLongPress!();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final resolved = ExpressiveColors.of(
      context,
      role: widget.role,
      variant: widget.variant,
      enabled: widget.enabled,
    );
    final bg = widget.backgroundColor ?? resolved.container;
    final fg = widget.foregroundColor ?? resolved.content;
    final border = widget.borderSide ?? resolved.border ?? BorderSide.none;
    final effectsCurve = ExpressiveSpringCurve(tokens.motion.fastEffects);
    final shape = _WearEdgeButtonBorder(side: border);

    final hasIcon = widget.icon != null || widget.iconData != null;
    final hasLabel = widget.label != null && widget.label!.isNotEmpty;
    final isVertical = widget.direction == Axis.vertical;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final resolvedMaxWidth =
        widget.width ?? math.min(widget.size.maxWidth, screenWidth);
    final resolvedMinWidth =
        widget.width ?? math.min(widget.size.minWidth, resolvedMaxWidth);
    final defaultLabelStyle = isVertical
        ? (widget.size == ExpressiveEdgeButtonSize.large ||
                  widget.size == ExpressiveEdgeButtonSize.extraLarge
              ? tokens.typography.labelMedium
              : tokens.typography.labelSmall)
        : tokens.typography.labelMedium;
    final effectiveLabelStyle = (widget.labelStyle ?? defaultLabelStyle)
        .copyWith(color: fg);
    final effectiveIconSize = widget.iconSize ?? (isVertical ? 18.0 : 20.0);

    Widget buildIcon() => IconTheme.merge(
      data: IconThemeData(color: fg, size: effectiveIconSize),
      child: widget.icon ?? Icon(widget.iconData),
    );

    Widget buildLabel() => Flexible(
      child: Text(
        widget.label!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: effectiveLabelStyle,
      ),
    );

    return Semantics(
      button: true,
      enabled: _isInteractive,
      label: widget.semanticLabel ?? widget.label,
      child: AnimatedBuilder(
        animation: _scaleController,
        builder: (context, child) =>
            Transform.scale(scale: _scaleController.value, child: child),
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: bg),
          duration: effectsCurve.duration,
          curve: effectsCurve,
          builder: (context, animatedBg, child) {
            return ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: resolvedMinWidth,
                maxWidth: resolvedMaxWidth,
                minHeight: widget.size.height,
                maxHeight: widget.size.height,
              ),
              child: Material(
                color: animatedBg ?? bg,
                shape: shape,
                animationDuration: Duration.zero,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: shape,
                  splashColor: fg.withValues(alpha: 0.14),
                  highlightColor: fg.withValues(alpha: 0.08),
                  onTap: _isInteractive && widget.onPressed != null
                      ? _handleTap
                      : null,
                  onLongPress: _isInteractive && widget.onLongPress != null
                      ? _handleLongPress
                      : null,
                  onHighlightChanged: _isInteractive ? _setPressed : null,
                  child: child,
                ),
              ),
            );
          },
          child: Center(
            child: _wrapContentOpacity(
              Padding(
                padding: isVertical
                    ? const EdgeInsets.fromLTRB(16, 8, 16, 10)
                    : const EdgeInsets.fromLTRB(14, 0, 14, 2),
                child: isVertical
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (hasLabel) buildLabel(),
                          if (hasLabel && hasIcon) const SizedBox(height: 4),
                          if (hasIcon) buildIcon(),
                        ],
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (hasIcon) buildIcon(),
                          if (hasIcon && hasLabel) const SizedBox(width: 6),
                          if (hasLabel) buildLabel(),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _wrapContentOpacity(Widget child) {
    final opacity = widget.contentOpacity;
    if (opacity == null) return child;
    return FadeTransition(opacity: opacity, child: child);
  }
}

/// Custom contour for [ExpressiveEdgeButton]: exact match to Figma's
/// `Button-Edge` geometry — a rounded top rectangle (`topRadius`) joined
/// seamlessly to a bottom half-ellipse (`rx = width / 2`, `ry = height - topRadius`).
class _WearEdgeButtonBorder extends OutlinedBorder {
  const new({super.side});

  Path _buildPath(Rect rect) {
    final w = rect.width;
    final h = rect.height;
    final topRadius = math.min(h * 0.37, w * 0.22);
    final rx = w / 2;
    final ry = math.max(1, h - topRadius).toDouble();
    final sideY = rect.top + topRadius;

    return Path()
      ..moveTo(rect.left + topRadius, rect.top)
      ..lineTo(rect.right - topRadius, rect.top)
      ..arcToPoint(
        Offset(rect.right, sideY),
        radius: Radius.circular(topRadius),
      )
      ..arcToPoint(Offset(rect.left, sideY), radius: Radius.elliptical(rx, ry))
      ..arcToPoint(
        Offset(rect.left + topRadius, rect.top),
        radius: Radius.circular(topRadius),
      )
      ..close();
  }

  @override
  OutlinedBorder copyWith({BorderSide? side}) =>
      _WearEdgeButtonBorder(side: side ?? this.side);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _buildPath(rect.deflate(side.strokeInset));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _buildPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(_buildPath(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => _WearEdgeButtonBorder(side: side.scale(t));
}
