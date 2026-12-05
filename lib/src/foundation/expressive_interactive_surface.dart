import 'dart:async';

import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// A pressable surface that animates scale, shape morphing and colors using
/// the Material 3 Expressive spring tokens from [ExpressiveWearTheme].
class ExpressiveInteractiveSurface extends StatefulWidget {
  /// Creates an expressive interactive surface.
  const new({
    required this.child,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.radius,
    this.pressedRadius,
    this.borderSide,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.selected = false,
    this.semanticLabel,
    this.isButton = true,
    this.padding,
    this.width,
    this.height,
    this.constraints,
    this.hapticFeedback,
    super.key,
  });

  /// Content painted inside the surface.
  final Widget child;

  /// Background color of the surface.
  final Color backgroundColor;

  /// Foreground color used for text, icons and splash tint.
  final Color foregroundColor;

  /// Resting corner radius. Use [ExpressiveShapes.full] for a stadium/circle.
  final double radius;

  /// Corner radius while pressed. Defaults to [radius].
  final double? pressedRadius;

  /// Optional outline border.
  final BorderSide? borderSide;

  /// Called when the surface is tapped.
  final VoidCallback? onTap;

  /// Called when the surface is long-pressed.
  final VoidCallback? onLongPress;

  /// Whether the surface responds to input.
  final bool enabled;

  /// Whether the surface is in a selected state (for semantics).
  final bool selected;

  /// Optional semantic label for accessibility.
  final String? semanticLabel;

  /// Whether this surface should announce itself as a button to screen readers.
  final bool isButton;

  /// Optional inner padding.
  final EdgeInsetsGeometry? padding;

  /// Optional fixed width.
  final double? width;

  /// Optional fixed height.
  final double? height;

  /// Optional box constraints.
  final BoxConstraints? constraints;

  /// Overrides [ExpressiveWearTheme.hapticFeedback] for this surface.
  final bool? hapticFeedback;

  @override
  State<ExpressiveInteractiveSurface> createState() =>
      _ExpressiveInteractiveSurfaceState();
}

class _ExpressiveInteractiveSurfaceState
    extends State<ExpressiveInteractiveSurface>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  bool _pressed = false;

  bool get _isInteractive =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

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

  void _animateScale(double target) {
    final motion = ExpressiveWearTheme.of(context).motion;
    final simulation = SpringSimulation(
      motion.fastSpatial,
      _scaleController.value,
      target,
      _scaleController.velocity,
    );
    _scaleController.animateWith(simulation);
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    final motion = ExpressiveWearTheme.of(context).motion;
    _animateScale(value ? motion.pressedScale : 1.0);
  }

  void _handleTap() {
    if (!_isInteractive || widget.onTap == null) return;
    final emitHaptic =
        widget.hapticFeedback ?? ExpressiveWearTheme.of(context).hapticFeedback;
    if (emitHaptic) {
      unawaited(ExpressiveHaptics.tap(context));
    }
    widget.onTap!();
  }

  void _handleLongPress() {
    if (!_isInteractive || widget.onLongPress == null) return;
    final emitHaptic =
        widget.hapticFeedback ?? ExpressiveWearTheme.of(context).hapticFeedback;
    if (emitHaptic) {
      unawaited(ExpressiveHaptics.longPress(context));
    }
    widget.onLongPress!();
  }

  @override
  Widget build(BuildContext context) {
    final morphDuration = ExpressiveWearTheme.of(context)
        .motion
        .shapeMorphDuration;

    final targetRadius = _pressed && _isInteractive
        ? (widget.pressedRadius ?? widget.radius)
        : widget.radius;
    final targetShape = ExpressiveRoundedBorder(
      radius: targetRadius,
      side: widget.borderSide ?? BorderSide.none,
    );

    var content = widget.child;
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }

    content = DefaultTextStyle.merge(
      style: TextStyle(color: widget.foregroundColor),
      child: IconTheme.merge(
        data: IconThemeData(color: widget.foregroundColor),
        child: content,
      ),
    );

    return Semantics(
      button: widget.isButton,
      enabled: _isInteractive,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: AnimatedBuilder(
        animation: _scaleController,
        builder: (context, child) {
          return Transform.scale(scale: _scaleController.value, child: child);
        },
        child: Listener(
          onPointerDown: _isInteractive ? (_) => _setPressed(true) : null,
          onPointerUp: _isInteractive ? (_) => _setPressed(false) : null,
          onPointerCancel: _isInteractive ? (_) => _setPressed(false) : null,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: widget.backgroundColor),
            duration: morphDuration,
            curve: Curves.easeOutCubic,
            builder: (context, color, child) {
              return TweenAnimationBuilder<ShapeBorder?>(
                tween: ShapeBorderTween(end: targetShape),
                duration: morphDuration,
                curve: Curves.easeOutCubic,
                builder: (context, shape, _) {
                  final resolvedShape = shape ?? targetShape;
                  return Container(
                    width: widget.width,
                    height: widget.height,
                    constraints: widget.constraints,
                    child: Material(
                      color: color ?? widget.backgroundColor,
                      shape: resolvedShape,
                      animationDuration: Duration.zero,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        customBorder: resolvedShape,
                        splashColor: widget.foregroundColor.withValues(
                          alpha: 0.14,
                        ),
                        highlightColor: widget.foregroundColor.withValues(
                          alpha: 0.08,
                        ),
                        onTap: _isInteractive && widget.onTap != null
                            ? _handleTap
                            : null,
                        onLongPress:
                            _isInteractive && widget.onLongPress != null
                            ? _handleLongPress
                            : null,
                        child: child,
                      ),
                    ),
                  );
                },
              );
            },
            child: content,
          ),
        ),
      ),
    );
  }
}
