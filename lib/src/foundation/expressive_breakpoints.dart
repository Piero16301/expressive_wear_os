import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The Wear OS screen size class based on the Material 3 Expressive
/// breakpoint (225 dp).
enum ExpressiveScreenSize {
  /// Compact watch screens (width < 225 dp, e.g. 192–216 dp).
  small,

  /// Large watch screens (width >= 225 dp, e.g. 225–240+ dp).
  large,
}

/// Breakpoint utilities matching the Wear OS Material 3 Expressive design kit.
abstract final class ExpressiveBreakpoints {
  /// The width threshold in logical pixels separating small and large Wear OS
  /// screens.
  static const double largeScreenThreshold = 225;

  /// Resolves the screen size class from a given [width].
  static ExpressiveScreenSize fromWidth(double width) {
    return width >= largeScreenThreshold
        ? ExpressiveScreenSize.large
        : ExpressiveScreenSize.small;
  }

  /// Resolves the screen size class from the shortest side of the ambient
  /// [MediaQuery].
  static ExpressiveScreenSize of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return fromWidth(math.min(size.width, size.height));
  }

  /// Whether the ambient screen meets or exceeds [largeScreenThreshold].
  static bool isLarge(BuildContext context) =>
      of(context) == ExpressiveScreenSize.large;
}
