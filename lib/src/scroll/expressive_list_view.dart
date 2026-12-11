import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/scroll/expressive_scroll_item.dart';
import 'package:expressive_wear_os/src/scroll/expressive_scrollbar.dart';
import 'package:material_ui/material_ui.dart';

/// A Wear OS-optimized virtualized list view combining [ListView.separated],
/// [ExpressiveScrollItem] (compositor-only scaling & opacity), and optional
/// [ExpressiveScrollbar] (circular scroll indicator + rotary crown input).
///
/// Designed as a high-FPS (60 Hz) drop-in alternative to
/// `SingleChildScrollView + Column` for Wear OS lists containing cards,
/// buttons, PNGs, or SVGs.
class ExpressiveListView extends StatefulWidget {
  /// Creates an [ExpressiveListView] from an explicit list of [children].
  ///
  /// Uses a lazy builder internally so off-screen children are only laid out
  /// and painted when scrolled near the viewport.
  const new({
    required List<Widget> children,
    this.controller,
    this.padding,
    this.itemSpacing = 8.0,
    this.physics,
    this.shrinkWrap = false,
    this.cacheExtent,
    this.enableScrollTransform = true,
    this.minScale = 0.75,
    this.maxScale = 1.0,
    this.minOpacity = 1.0,
    this.curve = Curves.easeInOut,
    this.anchorToCenter = true,
    this.showScrollbar = true,
    this.hideIndicator = false,
    this.scrollbarRole = ExpressiveColorRole.primary,
    this.hapticFeedback = ExpressiveHapticFeedback.rotaryTick,
    super.key,
  }) : _children = children,
       _itemBuilder = null,
       _separatorBuilder = null,
       _itemCount = children.length;

  /// Creates a lazily built [ExpressiveListView] using `itemBuilder`.
  const new builder({
    required this._itemBuilder,
    this._itemCount,
    this.controller,
    this.padding,
    this.itemSpacing = 8.0,
    this.physics,
    this.shrinkWrap = false,
    this.cacheExtent,
    this.enableScrollTransform = true,
    this.minScale = 0.75,
    this.maxScale = 1.0,
    this.minOpacity = 1.0,
    this.curve = Curves.easeInOut,
    this.anchorToCenter = true,
    this.showScrollbar = true,
    this.hideIndicator = false,
    this.scrollbarRole = ExpressiveColorRole.primary,
    this.hapticFeedback = ExpressiveHapticFeedback.rotaryTick,
    super.key,
  }) : _children = null,
       _separatorBuilder = null;

  /// Creates a lazily built [ExpressiveListView] with custom separators built
  /// by `separatorBuilder`.
  const new separated({
    required IndexedWidgetBuilder this._itemBuilder,
    required IndexedWidgetBuilder this._separatorBuilder,
    required int this._itemCount,
    this.controller,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.cacheExtent,
    this.enableScrollTransform = true,
    this.minScale = 0.75,
    this.maxScale = 1.0,
    this.minOpacity = 1.0,
    this.curve = Curves.easeInOut,
    this.anchorToCenter = true,
    this.showScrollbar = true,
    this.hideIndicator = false,
    this.scrollbarRole = ExpressiveColorRole.primary,
    this.hapticFeedback = ExpressiveHapticFeedback.rotaryTick,
    super.key,
  }) : _children = null,
       itemSpacing = 0.0;

  final List<Widget>? _children;
  final IndexedWidgetBuilder? _itemBuilder;
  final IndexedWidgetBuilder? _separatorBuilder;
  final int? _itemCount;

  /// Optional scroll controller. When omitted, an internal [ScrollController]
  /// is created and disposed automatically.
  final ScrollController? controller;

  /// Padding around the list content. Defaults to
  /// `EdgeInsets.symmetric(horizontal: 10, vertical: 32)` to clear the
  /// circular Wear OS bezel at the top and bottom.
  final EdgeInsetsGeometry? padding;

  /// Vertical spacing between items for the default and `.builder`
  /// constructors. Defaults to `8.0`.
  final double itemSpacing;

  /// Scroll physics forwarded to the underlying [ListView].
  final ScrollPhysics? physics;

  /// Whether the extent of the scroll view should be determined by its
  /// contents. Defaults to `false`.
  final bool shrinkWrap;

  /// Cache extent forwarded to the underlying [ListView].
  final double? cacheExtent;

  /// Whether to wrap each item in [ExpressiveScrollItem]. Defaults to `true`.
  ///
  /// When `false`, each item is still isolated in a [RepaintBoundary].
  final bool enableScrollTransform;

  /// Forwarded to [ExpressiveScrollItem.minScale].
  final double minScale;

  /// Forwarded to [ExpressiveScrollItem.maxScale].
  final double maxScale;

  /// Forwarded to [ExpressiveScrollItem.minOpacity].
  final double minOpacity;

  /// Forwarded to [ExpressiveScrollItem.curve].
  final Curve curve;

  /// Forwarded to [ExpressiveScrollItem.anchorToCenter].
  final bool anchorToCenter;

  /// Whether to wrap the list in [ExpressiveScrollbar]. Defaults to `true`.
  final bool showScrollbar;

  /// Forwarded to [ExpressiveScrollbar.hideIndicator].
  final bool hideIndicator;

  /// Forwarded to [ExpressiveScrollbar.role].
  final ExpressiveColorRole scrollbarRole;

  /// Forwarded to [ExpressiveScrollbar.hapticFeedback].
  final ExpressiveHapticFeedback hapticFeedback;

  @override
  State<ExpressiveListView> createState() => _ExpressiveListViewState();
}

class _ExpressiveListViewState extends State<ExpressiveListView> {
  static const EdgeInsets _defaultWearPadding = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 32,
  );

  ScrollController? _internalController;

  ScrollController get _effectiveController =>
      widget.controller ?? (_internalController ??= ScrollController());

  @override
  void didUpdateWidget(covariant ExpressiveListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != null && _internalController != null) {
      _internalController!.dispose();
      _internalController = null;
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  Widget _buildItem(BuildContext context, int index, ScrollController ctrl) {
    final child = widget._children != null
        ? widget._children![index]
        : widget._itemBuilder!(context, index);

    if (widget.enableScrollTransform) {
      return ExpressiveScrollItem(
        scrollController: ctrl,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        minOpacity: widget.minOpacity,
        curve: widget.curve,
        anchorToCenter: widget.anchorToCenter,
        child: child,
      );
    }

    return RepaintBoundary(child: child);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _effectiveController;
    final padding = widget.padding ?? _defaultWearPadding;
    final itemCount = widget._itemCount;
    final separatorBuilder = widget._separatorBuilder;

    final scrollCacheExtent = widget.cacheExtent != null
        ? ScrollCacheExtent.pixels(widget.cacheExtent!)
        : null;

    final Widget listView;
    if (separatorBuilder != null && itemCount != null) {
      listView = ListView.separated(
        controller: controller,
        padding: padding,
        physics: widget.physics,
        shrinkWrap: widget.shrinkWrap,
        scrollCacheExtent: scrollCacheExtent,
        addRepaintBoundaries: false,
        itemCount: itemCount,
        itemBuilder: (context, index) => _buildItem(context, index, controller),
        separatorBuilder: separatorBuilder,
      );
    } else if (widget.itemSpacing > 0 && itemCount != null) {
      listView = ListView.separated(
        controller: controller,
        padding: padding,
        physics: widget.physics,
        shrinkWrap: widget.shrinkWrap,
        scrollCacheExtent: scrollCacheExtent,
        addRepaintBoundaries: false,
        itemCount: itemCount,
        itemBuilder: (context, index) => _buildItem(context, index, controller),
        separatorBuilder: (_, _) => SizedBox(height: widget.itemSpacing),
      );
    } else {
      listView = ListView.builder(
        controller: controller,
        padding: padding,
        physics: widget.physics,
        shrinkWrap: widget.shrinkWrap,
        scrollCacheExtent: scrollCacheExtent,
        addRepaintBoundaries: false,
        itemCount: itemCount,
        itemBuilder: (context, index) {
          final item = _buildItem(context, index, controller);
          if (widget.itemSpacing <= 0) return item;
          return Padding(
            padding: EdgeInsets.only(bottom: widget.itemSpacing),
            child: item,
          );
        },
      );
    }

    if (!widget.showScrollbar) {
      return listView;
    }

    return ExpressiveScrollbar(
      controller: controller,
      hideIndicator: widget.hideIndicator,
      role: widget.scrollbarRole,
      hapticFeedback: widget.hapticFeedback,
      child: listView,
    );
  }
}
