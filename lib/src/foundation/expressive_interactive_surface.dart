import 'dart:async';

import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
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
    with TickerProviderStateMixin {
  AnimationController? _scaleController;
  AnimationController? _morphController;
  ColorTween? _colorTween;
  ShapeBorderTween? _shapeTween;
  bool _pressed = false;

  bool get _isInteractive =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled &&
        (_pressed ||
            (_morphController?.isAnimating ?? false) ||
            (_scaleController?.isAnimating ?? false))) {
      _resetToRestingState();
    }
  }

  @override
  void deactivate() {
    if (_pressed ||
        (_morphController?.isAnimating ?? false) ||
        (_scaleController?.isAnimating ?? false)) {
      _pressed = false;
      _scaleController?.stop();
      _morphController?.stop();
      _colorTween = null;
      _shapeTween = null;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scaleController?.value = 1.0;
        _morphController?.value = 1.0;
      });
    }
    super.deactivate();
  }

  @override
  void dispose() {
    _scaleController?.dispose();
    _morphController?.dispose();
    super.dispose();
  }

  void _resetToRestingState() {
    _pressed = false;
    _scaleController
      ?..stop()
      ..value = 1.0;
    _morphController
      ?..stop()
      ..value = 1.0;
    _colorTween = null;
    _shapeTween = null;
  }

  ShapeBorder _targetShape({required bool pressed}) {
    final targetRadius = pressed && _isInteractive
        ? (widget.pressedRadius ?? widget.radius)
        : widget.radius;
    return ExpressiveRoundedBorder(
      radius: targetRadius,
      side: widget.borderSide ?? BorderSide.none,
    );
  }

  Color _currentColor() {
    final controller = _morphController;
    final tween = _colorTween;
    if (controller == null || tween == null) {
      return widget.backgroundColor;
    }
    final t = Curves.easeOutCubic.transform(controller.value);
    return tween.transform(t) ?? widget.backgroundColor;
  }

  ShapeBorder _currentShape() {
    final controller = _morphController;
    final tween = _shapeTween;
    if (controller == null || tween == null) {
      return _targetShape(pressed: _pressed);
    }
    final t = Curves.easeOutCubic.transform(controller.value);
    return tween.transform(t) ?? _targetShape(pressed: _pressed);
  }

  AnimationController _ensureScaleController() {
    return _scaleController ??= AnimationController.unbounded(
      vsync: this,
      value: 1,
    );
  }

  bool _startMorph({
    required Color targetColor,
    required ShapeBorder targetShape,
    Color? fallbackBeginColor,
    ShapeBorder? fallbackBeginShape,
  }) {
    final beginColor = _morphController != null
        ? _currentColor()
        : (fallbackBeginColor ?? _currentColor());
    final beginShape = _morphController != null
        ? _currentShape()
        : (fallbackBeginShape ?? _currentShape());
    if (beginColor == targetColor && beginShape == targetShape) {
      _morphController?.stop();
      _colorTween = null;
      _shapeTween = null;
      return false;
    }
    final morphDuration = ExpressiveWearTheme.of(context)
        .motion
        .shapeMorphDuration;
    final created = _morphController == null;
    final controller = _morphController ??= AnimationController(
      vsync: this,
      duration: morphDuration,
    )..duration = morphDuration;
    _colorTween = ColorTween(begin: beginColor, end: targetColor);
    _shapeTween = ShapeBorderTween(begin: beginShape, end: targetShape);
    controller.forward(from: 0);
    return created;
  }

  void _animateScale(double target) {
    final motion = ExpressiveWearTheme.of(context).motion;
    final controller = _ensureScaleController();
    final simulation = SpringSimulation(
      motion.fastSpatial,
      controller.value,
      target,
      controller.velocity,
    );
    controller.animateWith(simulation);
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    final scaleCreated = _scaleController == null;
    final morphCreated = _startMorph(
      targetColor: widget.backgroundColor,
      targetShape: _targetShape(pressed: value),
    );
    _pressed = value;
    final motion = ExpressiveWearTheme.of(context).motion;
    _animateScale(value ? motion.pressedScale : 1.0);
    if (scaleCreated || morphCreated) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant ExpressiveInteractiveSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasInteractive =
        oldWidget.enabled &&
        (oldWidget.onTap != null || oldWidget.onLongPress != null);
    final shapeChanged =
        oldWidget.radius != widget.radius ||
        oldWidget.pressedRadius != widget.pressedRadius ||
        oldWidget.borderSide != widget.borderSide ||
        wasInteractive != _isInteractive;
    if (oldWidget.backgroundColor != widget.backgroundColor || shapeChanged) {
      final oldRadius = _pressed && wasInteractive
          ? (oldWidget.pressedRadius ?? oldWidget.radius)
          : oldWidget.radius;
      final oldShape = ExpressiveRoundedBorder(
        radius: oldRadius,
        side: oldWidget.borderSide ?? BorderSide.none,
      );
      _startMorph(
        targetColor: widget.backgroundColor,
        targetShape: _targetShape(pressed: _pressed),
        fallbackBeginColor: oldWidget.backgroundColor,
        fallbackBeginShape: oldShape,
      );
    }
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
    final targetShape = _targetShape(pressed: _pressed);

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

    Widget buildMaterial(Color color, ShapeBorder shape, Widget? child) {
      return Container(
        width: widget.width,
        height: widget.height,
        constraints: widget.constraints,
        child: Material(
          color: color,
          shape: shape,
          animationDuration: Duration.zero,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            splashColor: widget.foregroundColor.withValues(alpha: 0.14),
            highlightColor: widget.foregroundColor.withValues(alpha: 0.08),
            onTap: _isInteractive && widget.onTap != null ? _handleTap : null,
            onLongPress: _isInteractive && widget.onLongPress != null
                ? _handleLongPress
                : null,
            child: child,
          ),
        ),
      );
    }

    final morphController = _morphController;
    final surface = morphController != null
        ? AnimatedBuilder(
            animation: morphController,
            builder: (context, child) =>
                buildMaterial(_currentColor(), _currentShape(), child),
            child: content,
          )
        : buildMaterial(widget.backgroundColor, targetShape, content);

    final listener = Listener(
      onPointerDown: _isInteractive ? (_) => _setPressed(true) : null,
      onPointerUp: _isInteractive ? (_) => _setPressed(false) : null,
      onPointerCancel: _isInteractive ? (_) => _setPressed(false) : null,
      child: surface,
    );

    final scaleController = _scaleController;
    final scaled = scaleController != null
        ? AnimatedBuilder(
            animation: scaleController,
            builder: (context, child) =>
                Transform.scale(scale: scaleController.value, child: child),
            child: listener,
          )
        : listener;

    return Semantics(
      button: widget.isButton,
      enabled: _isInteractive,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: scaled,
    );
  }
}
