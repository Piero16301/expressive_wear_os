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
class ExpressiveScrollItem extends StatefulWidget {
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

  /// Whether to anchor [Transform.scale] toward the viewport center.
  ///
  /// When `true` (default), items in the upper half of the viewport scale
  /// toward [Alignment.bottomCenter] and items in the lower half scale toward
  /// [Alignment.topCenter], keeping each item flush with its neighbor closer to
  /// the center instead of opening dead space. When `false`, [Alignment.center]
  /// is used.
  final bool anchorToCenter;

  @override
  State<ExpressiveScrollItem> createState() => _ExpressiveScrollItemState();
}

class _ExpressiveScrollItemState extends State<ExpressiveScrollItem> {
  static const double _centerDeadzone = 0.2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.scrollController,
      builder: (context, child) {
        var scale = widget.maxScale;
        var opacity = 1.0;
        var alignment = Alignment.center;

        final renderObject = context.findRenderObject();
        if (renderObject is RenderBox &&
            renderObject.hasSize &&
            widget.scrollController.hasClients &&
            widget.scrollController.position.hasViewportDimension) {
          final viewport = RenderAbstractViewport.maybeOf(renderObject);

          if (viewport != null) {
            final viewportDimension =
                widget.scrollController.position.viewportDimension;

            final offsetToReveal = viewport.getOffsetToReveal(
              renderObject,
              0.5,
            );

            final currentScrollOffset = widget.scrollController.position.pixels;
            final signedDelta = offsetToReveal.offset - currentScrollOffset;
            final itemHeight = renderObject.size.height;
            final halfItem = itemHeight / 2;

            // Measure from the item's nearest edge to the viewport center so
            // tall cards stay full-scale while any part of them crosses center.
            final edgeToCenterDistance = (signedDelta.abs() - halfItem).clamp(
              0.0,
              double.infinity,
            );

            final maxDistance = viewportDimension / 2;
            if (maxDistance > 0) {
              final normalizedDistance = (edgeToCenterDistance / maxDistance)
                  .clamp(0.0, 1.0);

              final edgeDistance = normalizedDistance <= _centerDeadzone
                  ? 0.0
                  : (normalizedDistance - _centerDeadzone) /
                        (1.0 - _centerDeadzone);

              final curvedDistance = widget.curve.transform(edgeDistance);

              scale =
                  widget.maxScale -
                  (widget.maxScale - widget.minScale) * curvedDistance;

              if (widget.minOpacity < 1.0) {
                final clampedMinOpacity = widget.minOpacity.clamp(0.0, 1.0);
                opacity = 1.0 - (1.0 - clampedMinOpacity) * curvedDistance;
              }
            }

            if (widget.anchorToCenter && halfItem > 0) {
              // Smoothly transition alignment across the item's center:
              // upper half (signedDelta < 0) -> bottomCenter (y = +1),
              // lower half (signedDelta > 0) -> topCenter (y = -1).
              final alignY = (-signedDelta / halfItem).clamp(-1.0, 1.0);
              alignment = Alignment(0, alignY);
            }
          }
        }

        Widget result = Transform.scale(
          scale: scale,
          alignment: alignment,
          child: child,
        );

        if (opacity < 1.0) {
          result = Opacity(opacity: opacity, child: result);
        }

        return result;
      },
      child: widget.child,
    );
  }
}
