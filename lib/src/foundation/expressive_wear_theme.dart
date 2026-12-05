import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_typography.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The tokens (shapes, typography, motion and haptics) shared by all
/// components.
///
/// Colors are not part of this extension: components always read them from
/// the ambient [ColorScheme], so any app theme is inherited automatically.
///
/// Register it in [ThemeData.extensions] to customize the tokens:
///
/// ```dart
/// ThemeData(
///   colorScheme: ColorScheme.fromSeed(
///     seedColor: Colors.teal,
///     brightness: Brightness.dark,
///   ),
///   extensions: const [ExpressiveWearTheme(hapticFeedback: false)],
/// )
/// ```
@immutable
class ExpressiveWearTheme extends ThemeExtension<ExpressiveWearTheme> {
  /// Creates the component tokens.
  const new({
    this.shapes = const ExpressiveShapes(),
    this.typography = const ExpressiveTypography(),
    this.motion = const ExpressiveMotion(),
    this.hapticFeedback = true,
  });

  /// The corner radius scale.
  final ExpressiveShapes shapes;

  /// The type scale.
  final ExpressiveTypography typography;

  /// The spring motion tokens.
  final ExpressiveMotion motion;

  /// Whether interactive components emit haptic feedback when tapped.
  final bool hapticFeedback;

  /// Returns the tokens of the closest [Theme], falling back to the defaults
  /// when no [ExpressiveWearTheme] extension is registered.
  ///
  /// The typography inherits the font family of the theme text theme.
  // Follows Flutter's static `Theme.of` lookup convention.
  // ignore: prefer_constructors_over_static_methods
  static ExpressiveWearTheme of(BuildContext context) {
    final theme = Theme.of(context);
    final tokens =
        theme.extension<ExpressiveWearTheme>() ?? const ExpressiveWearTheme();
    return tokens.copyWith(
      typography: tokens.typography.inheritFrom(theme.textTheme),
    );
  }

  /// Builds a dark [ThemeData] suited for Wear OS that includes these tokens.
  ///
  /// Apps can use any [ThemeData] instead; this is only a convenience.
  static ThemeData buildThemeData({
    ColorScheme? colorScheme,
    Color seedColor = const Color(0xFFD0BCFF),
    Brightness brightness = Brightness.dark,
    ExpressiveWearTheme tokens = const ExpressiveWearTheme(),
    String? fontFamily,
  }) {
    final scheme =
        colorScheme ??
        ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);
    return ThemeData(
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? Colors.black
          : scheme.surface,
      extensions: [tokens],
    );
  }

  @override
  ExpressiveWearTheme copyWith({
    ExpressiveShapes? shapes,
    ExpressiveTypography? typography,
    ExpressiveMotion? motion,
    bool? hapticFeedback,
  }) {
    return ExpressiveWearTheme(
      shapes: shapes ?? this.shapes,
      typography: typography ?? this.typography,
      motion: motion ?? this.motion,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
    );
  }

  @override
  ExpressiveWearTheme lerp(
    covariant ThemeExtension<ExpressiveWearTheme>? other,
    double t,
  ) {
    if (other is! ExpressiveWearTheme) return this;
    return ExpressiveWearTheme(
      shapes: ExpressiveShapes.lerp(shapes, other.shapes, t),
      typography: ExpressiveTypography.lerp(typography, other.typography, t),
      motion: t < 0.5 ? motion : other.motion,
      hapticFeedback: t < 0.5 ? hapticFeedback : other.hapticFeedback,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExpressiveWearTheme &&
        other.shapes == shapes &&
        other.typography == typography &&
        other.motion == motion &&
        other.hapticFeedback == hapticFeedback;
  }

  @override
  int get hashCode => Object.hash(shapes, typography, motion, hapticFeedback);
}

/// Haptic feedback helpers used by the interactive components.
///
/// Uses the Flutter haptics for now; Wear OS specific `VibrationEffect`
/// patterns can be added later through the platform channel.
abstract final class ExpressiveHaptics {
  /// Emits a light tap feedback when enabled in [ExpressiveWearTheme].
  static Future<void> tap(BuildContext context) async {
    if (!ExpressiveWearTheme.of(context).hapticFeedback) return;
    await HapticFeedback.lightImpact();
  }

  /// Emits a selection feedback when enabled in [ExpressiveWearTheme].
  static Future<void> selection(BuildContext context) async {
    if (!ExpressiveWearTheme.of(context).hapticFeedback) return;
    await HapticFeedback.selectionClick();
  }

  /// Emits a long press feedback when enabled in [ExpressiveWearTheme].
  static Future<void> longPress(BuildContext context) async {
    if (!ExpressiveWearTheme.of(context).hapticFeedback) return;
    await HapticFeedback.mediumImpact();
  }
}
