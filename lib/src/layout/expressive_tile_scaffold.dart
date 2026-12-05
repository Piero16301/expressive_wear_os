import 'dart:math' as math;

import 'package:expressive_wear_os/src/buttons/expressive_edge_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_breakpoints.dart';
import 'package:material_ui/material_ui.dart';

/// Base layout container for Wear OS Material 3 Expressive tile screens.
///
/// Arranges an optional [header] at the top, an expanded [body] in the center,
/// and an optional [bottom] slot (such as an `ExpressiveBottomLabel` or an
/// `ExpressiveEdgeButton`) at the bottom, adapting margins and spacing at the
/// Wear OS `225 dp` breakpoint.
class ExpressiveTileScaffold extends StatelessWidget {
  /// Creates a Wear OS tile scaffold.
  const new({
    required this.body,
    this.header,
    this.bottom,
    this.backgroundColor,
    this.contentPadding,
    this.headerSpacing,
    this.bottomSpacing,
    this.clipRound = false,
    super.key,
  });

  /// Main content displayed in the central area of the screen.
  final Widget body;

  /// Optional top slot, typically an `ExpressiveTileHeader`.
  final Widget? header;

  /// Optional bottom slot, typically an `ExpressiveBottomLabel` or
  /// `ExpressiveEdgeButton`.
  final Widget? bottom;

  /// Background color of the scaffold. Defaults to
  /// [ThemeData.scaffoldBackgroundColor].
  final Color? backgroundColor;

  /// Overrides the responsive outer padding around the scaffold content.
  final EdgeInsetsGeometry? contentPadding;

  /// Vertical gap between [header] and [body].
  final double? headerSpacing;

  /// Vertical gap between [body] and [bottom].
  final double? bottomSpacing;

  /// When `true`, clips the scaffold to a circle matching the shortest side.
  /// Useful when previewing watch tiles inside rectangular containers.
  final bool clipRound;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final shortestSide = math.min(
          constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width,
          constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : MediaQuery.sizeOf(context).height,
        );
        final isLarge =
            ExpressiveBreakpoints.fromWidth(shortestSide) ==
            ExpressiveScreenSize.large;

        final horizontalPadding = shortestSide * (isLarge ? 0.055 : 0.05);
        final topPadding = shortestSide * (isLarge ? 0.045 : 0.04);
        final bottomPadding = bottom is ExpressiveEdgeButton
            ? 3.0
            : bottom != null
            ? shortestSide * (isLarge ? 0.04 : 0.035)
            : shortestSide * 0.06;

        final resolvedPadding =
            contentPadding ??
            EdgeInsets.fromLTRB(
              horizontalPadding,
              topPadding,
              horizontalPadding,
              bottomPadding,
            );
        final topGap = headerSpacing ?? (isLarge ? 8.0 : 6.0);
        final bottomGap = bottomSpacing ?? (isLarge ? 8.0 : 6.0);

        Widget content = ColoredBox(
          color: bgColor,
          child: Padding(
            padding: resolvedPadding,
            child: Column(
              children: [
                if (header != null) ...[
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: shortestSide * 0.14,
                    ),
                    child: header,
                  ),
                  SizedBox(height: topGap),
                ],
                Expanded(child: Center(child: body)),
                if (bottom != null) ...[SizedBox(height: bottomGap), bottom!],
              ],
            ),
          ),
        );

        if (clipRound) {
          content = ClipOval(child: content);
        }

        return content;
      },
    );
  }
}
