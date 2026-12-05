import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A wrapper widget that scales its [child] based on its vertical position
/// within a scrollable Wear OS viewport, shrinking items near the top and
/// bottom edges of the circular screen.
class ExpressiveScrollItem extends StatefulWidget {
  /// Creates an [ExpressiveScrollItem].
  const new({
    required this.scrollController,
    required this.child,
    this.minScale = 0.5,
    this.maxScale = 1.0,
    super.key,
  });

  /// The scroll controller of the scrollable widget this item belongs to.
  final ScrollController scrollController;

  /// The widget to be scaled.
  final Widget child;

  /// The minimum scale applied to the item at the edges of the viewport.
  final double minScale;

  /// The maximum scale applied to the item at the center of the viewport.
  final double maxScale;

  @override
  State<ExpressiveScrollItem> createState() => _ExpressiveScrollItemState();
}

class _ExpressiveScrollItemState extends State<ExpressiveScrollItem> {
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

        final renderObject = context.findRenderObject();
        if (renderObject is RenderBox && widget.scrollController.hasClients) {
          final viewport = RenderAbstractViewport.maybeOf(renderObject);

          if (viewport != null) {
            final viewportDimension =
                widget.scrollController.position.viewportDimension;

            final offsetToReveal = viewport.getOffsetToReveal(
              renderObject,
              0.5,
            );

            final currentScrollOffset = widget.scrollController.position.pixels;
            final distanceToCenter =
                (offsetToReveal.offset - currentScrollOffset).abs();

            final maxDistance = viewportDimension / 2;
            if (maxDistance > 0) {
              final normalizedDistance = (distanceToCenter / maxDistance).clamp(
                0.0,
                1.0,
              );

              final edgeDistance = normalizedDistance <= 0.5
                  ? 0.0
                  : (normalizedDistance - 0.5) / 0.5;

              final curvedDistance = Curves.easeIn.transform(edgeDistance);

              scale =
                  widget.maxScale -
                  (widget.maxScale - widget.minScale) * curvedDistance;
            }
          }
        }

        return Align(
          heightFactor: scale,
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: widget.child,
    );
  }
}
