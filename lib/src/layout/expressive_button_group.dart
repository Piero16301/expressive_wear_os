import 'package:expressive_wear_os/src/foundation/expressive_breakpoints.dart';
import 'package:material_ui/material_ui.dart';

/// An entry inside an [ExpressiveButtonGroup] with an optional flex weight.
@immutable
class ExpressiveButtonGroupItem {
  /// Creates a button group item.
  const new({required this.child, this.flex = 1})
    : assert(flex > 0, 'flex must be positive.');

  /// The widget rendered in this slot.
  final Widget child;

  /// Relative width weight within its row. Defaults to `1`.
  final int flex;
}

/// Arranges 2 to 6 buttons or cards in expressive Wear OS rows, grids, or
/// asymmetric splits, adapting automatically to the `225 dp` screen breakpoint.
class ExpressiveButtonGroup extends StatelessWidget {
  /// Creates a grid/row button group from [items].
  ///
  /// When [items] contains more entries than [maxItemsPerRow], items are split
  /// evenly across rows (up to 2 rows for 4–6 items).
  const new({
    required this.items,
    this.maxItemsPerRow = 3,
    this.spacing = 4,
    this.runSpacing = 4,
    this.expandHeight = true,
    super.key,
  }) : _mode = _GroupMode.grid,
       smallItems = null,
       largeItems = null,
       smallMaxItemsPerRow = null,
       largeMaxItemsPerRow = null,
       primary = null,
       secondary = null,
       primaryOnLeft = true,
       primaryFlex = 1,
       secondaryFlex = 1;

  /// Creates an asymmetric split group with a tall [primary] slot on one side
  /// and stacked [secondary] slots on the other (matching the Wear OS Maps
  /// tile pattern).
  const new asymmetric({
    required Widget this.primary,
    required List<Widget> this.secondary,
    this.primaryOnLeft = true,
    this.primaryFlex = 1,
    this.secondaryFlex = 1,
    this.spacing = 4,
    this.runSpacing = 4,
    this.expandHeight = true,
    super.key,
  }) : _mode = _GroupMode.asymmetric,
       items = const [],
       maxItemsPerRow = 2,
       smallItems = null,
       largeItems = null,
       smallMaxItemsPerRow = null,
       largeMaxItemsPerRow = null;

  /// Creates a responsive group that displays [smallItems] on screens narrower
  /// than `225 dp` and [largeItems] on screens `>= 225 dp`.
  const new responsive({
    required List<ExpressiveButtonGroupItem> this.smallItems,
    required List<ExpressiveButtonGroupItem> this.largeItems,
    this.smallMaxItemsPerRow = 3,
    this.largeMaxItemsPerRow = 3,
    this.spacing = 4,
    this.runSpacing = 4,
    this.expandHeight = true,
    super.key,
  }) : _mode = _GroupMode.responsive,
       items = const [],
       maxItemsPerRow = 3,
       primary = null,
       secondary = null,
       primaryOnLeft = true,
       primaryFlex = 1,
       secondaryFlex = 1;

  final _GroupMode _mode;

  /// Items for the standard grid/row layout.
  final List<ExpressiveButtonGroupItem> items;

  /// Maximum number of items placed on a single row.
  final int maxItemsPerRow;

  /// Items displayed on compact screens (`< 225 dp`) in
  /// [ExpressiveButtonGroup.responsive] mode.
  final List<ExpressiveButtonGroupItem>? smallItems;

  /// Items displayed on large screens (`>= 225 dp`) in
  /// [ExpressiveButtonGroup.responsive] mode.
  final List<ExpressiveButtonGroupItem>? largeItems;

  /// Maximum items per row on compact screens in
  /// [ExpressiveButtonGroup.responsive] mode.
  final int? smallMaxItemsPerRow;

  /// Maximum items per row on large screens in
  /// [ExpressiveButtonGroup.responsive] mode.
  final int? largeMaxItemsPerRow;

  /// Tall primary slot in [ExpressiveButtonGroup.asymmetric] mode.
  final Widget? primary;

  /// Stacked secondary slots in [ExpressiveButtonGroup.asymmetric] mode.
  final List<Widget>? secondary;

  /// Places [primary] on the leading (left) side when `true`, or on the
  /// trailing (right) side when `false`.
  final bool primaryOnLeft;

  /// Horizontal flex weight of [primary] in [ExpressiveButtonGroup.asymmetric]
  /// mode.
  final int primaryFlex;

  /// Horizontal flex weight of the [secondary] column in
  /// [ExpressiveButtonGroup.asymmetric] mode.
  final int secondaryFlex;

  /// Horizontal gap between items in the same row.
  final double spacing;

  /// Vertical gap between stacked rows.
  final double runSpacing;

  /// Whether rows expand vertically to fill the available height.
  final bool expandHeight;

  @override
  Widget build(BuildContext context) {
    if (_mode == _GroupMode.asymmetric) {
      return _buildAsymmetric();
    }

    final isLarge = ExpressiveBreakpoints.isLarge(context);
    final resolvedItems = _mode == _GroupMode.responsive
        ? (isLarge ? largeItems! : smallItems!)
        : items;
    final resolvedMaxPerRow = _mode == _GroupMode.responsive
        ? (isLarge ? largeMaxItemsPerRow! : smallMaxItemsPerRow!)
        : maxItemsPerRow;

    if (resolvedItems.isEmpty) return const SizedBox.shrink();

    final rows = _chunkItems(resolvedItems, resolvedMaxPerRow);
    if (rows.length == 1) {
      return _buildRow(rows.first);
    }

    return Column(
      mainAxisSize: expandHeight ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) SizedBox(height: runSpacing),
          if (expandHeight)
            Expanded(child: _buildRow(rows[i]))
          else
            _buildRow(rows[i]),
        ],
      ],
    );
  }

  Widget _buildRow(List<ExpressiveButtonGroupItem> rowItems) {
    return Row(
      crossAxisAlignment: expandHeight
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < rowItems.length; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          Expanded(flex: rowItems[i].flex, child: rowItems[i].child),
        ],
      ],
    );
  }

  Widget _buildAsymmetric() {
    final secondaryColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < secondary!.length; i++) ...[
          if (i > 0) SizedBox(height: runSpacing),
          if (expandHeight) Expanded(child: secondary![i]) else secondary![i],
        ],
      ],
    );

    final leading = primaryOnLeft
        ? Expanded(flex: primaryFlex, child: primary!)
        : Expanded(flex: secondaryFlex, child: secondaryColumn);
    final trailing = primaryOnLeft
        ? Expanded(flex: secondaryFlex, child: secondaryColumn)
        : Expanded(flex: primaryFlex, child: primary!);

    return Row(
      crossAxisAlignment: expandHeight
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      children: [
        leading,
        SizedBox(width: spacing),
        trailing,
      ],
    );
  }

  static List<List<ExpressiveButtonGroupItem>> _chunkItems(
    List<ExpressiveButtonGroupItem> items,
    int maxPerRow,
  ) {
    final effectiveMax = maxPerRow < 1 ? 1 : maxPerRow;
    if (items.length <= effectiveMax) return [items];
    // For 4 items with maxPerRow 3, split 2+2 for visual balance on round
    // screens.
    final rowSize = items.length == 4 && effectiveMax == 3 ? 2 : effectiveMax;
    final rows = <List<ExpressiveButtonGroupItem>>[];
    for (var i = 0; i < items.length; i += rowSize) {
      final end = (i + rowSize).clamp(0, items.length);
      rows.add(items.sublist(i, end));
    }
    return rows;
  }
}

enum _GroupMode { grid, asymmetric, responsive }
