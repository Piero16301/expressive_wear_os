import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A wrapper widget that scales (and optionally fades) its [child] based on
/// its vertical position within a scrollable Wear OS viewport, shrinking items
/// near the top and bottom edges of the circular screen.
///
/// By default, scaling is anchored toward the center of the viewport
/// ([Alignment.bottomCenter] when above center, [Alignment.topCenter] when
/// below center) and distance is measured from the item's nearest edge to the
/// viewport center. This prevents excessive empty gaps around tall cards
/// (`120–180 dp`) and avoids layout-height feedback loops that cause scroll
/// jitter.
///
/// Internally wraps [child] in a [RepaintBoundary] and applies scale and
/// opacity directly in [RenderExpressiveScrollItem.paint] via compositor
/// layers ([TransformLayer] and [OpacityLayer]), avoiding widget rebuilds and
/// re-rasterization during scroll.
class ExpressiveScrollItem extends StatelessWidget {
  /// Creates an [ExpressiveScrollItem].
  const new({
    required this.scrollController,
    required this.child,
    this.minScale = 0.75,
    this.maxScale = 1.0,
    this.minOpacity = 1.0,
    this.curve = Curves.easeInOut,
    this.anchorToCenter = true,
    super.key,
  });

  /// The scroll controller of the scrollable widget this item belongs to.
  final ScrollController scrollController;

  /// The widget to be scaled.
  final Widget child;

  /// The minimum scale applied to the item at the edges of the viewport.
  ///
  /// Defaults to `0.75`.
  final double minScale;

  /// The maximum scale applied to the item at the center of the viewport.
  ///
  /// Defaults to `1.0`.
  final double maxScale;

  /// The minimum opacity applied to the item at the edges of the viewport.
  ///
  /// Defaults to `1.0` (no fade). Set to a lower value (for example `0.6`) for
  /// a Wear OS `TransformingLazyColumn`-style edge fade.
  final double minOpacity;

  /// The easing curve applied to the scale and opacity progression as the item
  /// moves away from the center deadzone toward the viewport edges.
  ///
  /// Defaults to [Curves.easeInOut].
  final Curve curve;

  /// Whether to anchor scaling toward the viewport center.
  ///
  /// When `true` (default), items in the upper half of the viewport scale
  /// toward [Alignment.bottomCenter] and items in the lower half scale toward
  /// [Alignment.topCenter], keeping each item flush with its neighbor closer to
  /// the center instead of opening dead space. When `false`, [Alignment.center]
  /// is used.
  final bool anchorToCenter;

  @override
  Widget build(BuildContext context) {
    return _ExpressiveScrollItemRenderWidget(
      scrollController: scrollController,
      minScale: minScale,
      maxScale: maxScale,
      minOpacity: minOpacity,
      curve: curve,
      anchorToCenter: anchorToCenter,
      child: RepaintBoundary(child: child),
    );
  }
}

class _ExpressiveScrollItemRenderWidget extends SingleChildRenderObjectWidget {
  const new({
    required this.scrollController,
    required this.minScale,
    required this.maxScale,
    required this.minOpacity,
    required this.curve,
    required this.anchorToCenter,
    required super.child,
  });

  final ScrollController scrollController;
  final double minScale;
  final double maxScale;
  final double minOpacity;
  final Curve curve;
  final bool anchorToCenter;

  @override
  RenderExpressiveScrollItem createRenderObject(BuildContext context) {
    return RenderExpressiveScrollItem(
      scrollController: scrollController,
      minScale: minScale,
      maxScale: maxScale,
      minOpacity: minOpacity,
      curve: curve,
      anchorToCenter: anchorToCenter,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderExpressiveScrollItem renderObject,
  ) {
    renderObject
      ..scrollController = scrollController
      ..minScale = minScale
      ..maxScale = maxScale
      ..minOpacity = minOpacity
      ..curve = curve
      ..anchorToCenter = anchorToCenter;
  }
}

/// Render object that computes scroll-driven scale, alignment, and opacity
/// directly in the paint/compositor phase without triggering widget rebuilds
/// or layout passes.
class RenderExpressiveScrollItem extends RenderProxyBox {
  /// Creates a [RenderExpressiveScrollItem].
  new({
    required this._scrollController,
    this._minScale = 0.75,
    this._maxScale = 1.0,
    this._minOpacity = 1.0,
    this._curve = Curves.easeInOut,
    this._anchorToCenter = true,
  });

  static const double _centerDeadzone = 0.2;

  ScrollController _scrollController;
  ScrollController get scrollController => _scrollController;
  set scrollController(ScrollController value) {
    if (_scrollController == value) return;
    if (attached) {
      _scrollController.removeListener(_onScroll);
    }
    _scrollController = value;
    if (attached) {
      _scrollController.addListener(_onScroll);
    }
    markNeedsPaint();
  }

  double _minScale;
  double get minScale => _minScale;
  set minScale(double value) {
    if (_minScale == value) return;
    _minScale = value;
    markNeedsPaint();
  }

  double _maxScale;
  double get maxScale => _maxScale;
  set maxScale(double value) {
    if (_maxScale == value) return;
    _maxScale = value;
    markNeedsPaint();
  }

  double _minOpacity;
  double get minOpacity => _minOpacity;
  set minOpacity(double value) {
    if (_minOpacity == value) return;
    _minOpacity = value;
    markNeedsPaint();
  }

  Curve _curve;
  Curve get curve => _curve;
  set curve(Curve value) {
    if (_curve == value) return;
    _curve = value;
    markNeedsPaint();
  }

  bool _anchorToCenter;
  bool get anchorToCenter => _anchorToCenter;
  set anchorToCenter(bool value) {
    if (_anchorToCenter == value) return;
    _anchorToCenter = value;
    markNeedsPaint();
  }

  final LayerHandle<TransformLayer> _transformLayer =
      LayerHandle<TransformLayer>();
  final LayerHandle<OpacityLayer> _opacityLayer = LayerHandle<OpacityLayer>();

  Matrix4? _effectiveTransform;

  double _lastScale = 1;
  double _lastOpacity = 1;
  Alignment _lastAlignment = Alignment.center;
  bool _lastWasCulled = false;

  /// The scale most recently applied during [paint], exposed for testing.
  @visibleForTesting
  double get debugScale => _lastScale;

  /// The opacity most recently applied during [paint], exposed for testing.
  @visibleForTesting
  double get debugOpacity => _lastOpacity;

  /// The alignment most recently applied during [paint], exposed for testing.
  @visibleForTesting
  Alignment get debugAlignment => _lastAlignment;

  /// Whether the item was culled in the most recent [paint], exposed for
  /// testing.
  @visibleForTesting
  bool get debugWasCulled => _lastWasCulled;

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scrollController.addListener(_onScroll);
  }

  @override
  void detach() {
    _scrollController.removeListener(_onScroll);
    super.detach();
  }

  @override
  void dispose() {
    _transformLayer.layer = null;
    _opacityLayer.layer = null;
    super.dispose();
  }

  void _onScroll() {
    markNeedsPaint();
  }

  void _clearLayers() {
    _transformLayer.layer = null;
    _opacityLayer.layer = null;
    _effectiveTransform = null;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) {
      _clearLayers();
      return;
    }

    var scale = _maxScale;
    var opacity = 1.0;
    var alignment = Alignment.center;
    var isCulled = false;

    if (hasSize &&
        _scrollController.positions.length == 1 &&
        _scrollController.position.hasViewportDimension) {
      final viewport = RenderAbstractViewport.maybeOf(this);

      if (viewport != null) {
        final viewportDimension = _scrollController.position.viewportDimension;
        final offsetToReveal = viewport.getOffsetToReveal(this, 0.5);
        final currentScrollOffset = _scrollController.position.pixels;
        final signedDelta = offsetToReveal.offset - currentScrollOffset;
        final itemHeight = size.height;
        final halfItem = itemHeight / 2;

        // Measure from the item's nearest edge to the viewport center so tall
        // cards stay full-scale while any part of them crosses center.
        final edgeToCenterDistance = (signedDelta.abs() - halfItem).clamp(
          0.0,
          double.infinity,
        );

        final maxDistance = viewportDimension / 2;
        if (maxDistance > 0 && edgeToCenterDistance > maxDistance) {
          isCulled = true;
        } else if (maxDistance > 0) {
          final normalizedDistance = (edgeToCenterDistance / maxDistance).clamp(
            0.0,
            1.0,
          );

          final edgeDistance = normalizedDistance <= _centerDeadzone
              ? 0.0
              : (normalizedDistance - _centerDeadzone) /
                    (1.0 - _centerDeadzone);

          final curvedDistance = _curve.transform(edgeDistance);

          scale = _maxScale - (_maxScale - _minScale) * curvedDistance;

          if (_minOpacity < 1.0) {
            final clampedMinOpacity = _minOpacity.clamp(0.0, 1.0);
            opacity = 1.0 - (1.0 - clampedMinOpacity) * curvedDistance;
          }
        }

        if (!isCulled && _anchorToCenter && halfItem > 0) {
          // Smoothly transition alignment across the item's center:
          // upper half (signedDelta < 0) -> bottomCenter (y = +1),
          // lower half (signedDelta > 0) -> topCenter (y = -1).
          final alignY = (-signedDelta / halfItem).clamp(-1.0, 1.0);
          alignment = Alignment(0, alignY);
        }
      }
    }

    _lastScale = scale;
    _lastOpacity = opacity;
    _lastAlignment = alignment;
    _lastWasCulled = isCulled;

    if (isCulled) {
      _clearLayers();
      return;
    }

    final needsScale = (scale - 1.0).abs() >= 1e-6;
    final alpha = (opacity.clamp(0.0, 1.0) * 255).round();

    if (alpha == 0) {
      _clearLayers();
      return;
    }

    final needsOpacity = alpha < 255;

    // Fast path (center deadzone): paint child directly without pushing layers.
    if (!needsScale && !needsOpacity) {
      _clearLayers();
      context.paintChild(child, offset);
      return;
    }

    Matrix4? transform;
    if (needsScale) {
      final origin = alignment.alongSize(size);
      final tx = origin.dx * (1.0 - scale);
      final ty = origin.dy * (1.0 - scale);
      transform = Matrix4(
        scale,
        0,
        0,
        0,
        0,
        scale,
        0,
        0,
        0,
        0,
        1,
        0,
        tx,
        ty,
        0,
        1,
      );
    }
    _effectiveTransform = transform;

    void paintWithTransform(PaintingContext ctx, Offset childOffset) {
      if (transform != null) {
        _transformLayer.layer = ctx.pushTransform(
          needsCompositing,
          childOffset,
          transform,
          (innerContext, innerOffset) =>
              innerContext.paintChild(child, innerOffset),
          oldLayer: _transformLayer.layer,
        );
      } else {
        _transformLayer.layer = null;
        ctx.paintChild(child, childOffset);
      }
    }

    if (needsOpacity) {
      _opacityLayer.layer = context.pushOpacity(
        offset,
        alpha,
        paintWithTransform,
        oldLayer: _opacityLayer.layer,
      );
    } else {
      _opacityLayer.layer = null;
      paintWithTransform(context, offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final transform = _effectiveTransform;
    if (transform == null) {
      return super.hitTestChildren(result, position: position);
    }
    return result.addWithPaintTransform(
      transform: transform,
      position: position,
      hitTest: (result, position) =>
          super.hitTestChildren(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final effective = _effectiveTransform;
    if (effective != null) {
      transform.multiply(effective);
    }
  }
}
