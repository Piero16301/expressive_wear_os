import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:expressive_wear_os/src/theme/expressive_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 Expressive theme configuration for `expressive_wear_os`,
/// supporting light, dark, and system [ThemeMode] values.
abstract final class ExpressiveTheme {
  /// Default theme mode ([ThemeMode.system]).
  static const ThemeMode defaultTheme = ThemeMode.system;

  /// Key for light theme mode.
  static const String lightKey = 'LIGHT';

  /// Key for dark theme mode.
  static const String darkKey = 'DARK';

  /// Key for system theme mode.
  static const String systemKey = 'SYSTEM';

  /// Resolves a [ThemeMode] from its key (`'LIGHT'`, `'DARK'`, `'SYSTEM'`).
  ///
  /// Matching is case-insensitive. Returns [fallback] (defaulting to
  /// [defaultTheme]) when [key] is null or unrecognized.
  static ThemeMode fromKey(String? key, {ThemeMode fallback = defaultTheme}) {
    return switch (key?.toUpperCase()) {
      lightKey => ThemeMode.light,
      darkKey => ThemeMode.dark,
      systemKey => ThemeMode.system,
      _ => fallback,
    };
  }

  /// Returns the standardized key for [theme] (`'LIGHT'`, `'DARK'`,
  /// `'SYSTEM'`).
  static String toKey(ThemeMode theme) {
    return switch (theme) {
      ThemeMode.light => lightKey,
      ThemeMode.dark => darkKey,
      ThemeMode.system => systemKey,
    };
  }

  /// Alias of [toKey] for storage helper compatibility.
  static String getThemeName(ThemeMode theme) => toKey(theme);

  /// Alias of [fromKey] for storage helper compatibility.
  static ThemeMode getThemeByName(
    String? themeName, {
    ThemeMode fallback = defaultTheme,
  }) => fromKey(themeName, fallback: fallback);

  /// Builds the light [ThemeData] with [ExpressiveWearTheme] tokens attached.
  static ThemeData light({
    Color baseColor = ExpressiveColors.defaultColor,
    String fontFamily = ExpressiveFonts.defaultFont,
    ExpressiveWearTheme tokens = const ExpressiveWearTheme(),
  }) {
    final colorScheme = ColorScheme.fromSeed(seedColor: baseColor);

    return _buildTheme(
      colorScheme: colorScheme,
      brightness: Brightness.light,
      fontFamily: fontFamily,
      tokens: tokens,
    );
  }

  /// Builds the dark [ThemeData] with [ExpressiveWearTheme] tokens attached.
  static ThemeData dark({
    Color baseColor = ExpressiveColors.defaultColor,
    String fontFamily = ExpressiveFonts.defaultFont,
    ExpressiveWearTheme tokens = const ExpressiveWearTheme(),
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: baseColor,
      brightness: Brightness.dark,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      tokens: tokens,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Brightness brightness,
    required ExpressiveWearTheme tokens,
    String? fontFamily,
  }) {
    final baseTheme = brightness == Brightness.dark
        ? ThemeData.dark()
        : ThemeData.light();

    var textTheme = baseTheme.textTheme;
    if (fontFamily != null) {
      textTheme = textTheme.apply(fontFamily: fontFamily).applyFontVariations(
        const <FontVariation>[
          FontVariation('ROND', 100),
          FontVariation('wght', 500),
        ],
      );
    }

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? Colors.black
          : colorScheme.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[tokens],
      appBarTheme: const AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: colorScheme.onSurface,
          fontVariations: const <FontVariation>[FontVariation('ROND', 100)],
        ),
        backgroundColor: colorScheme.surfaceContainer,
        closeIconColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}

/// Applies variable-font [FontVariation] axes across every [TextTheme] slot.
extension TextThemeFontVariations on TextTheme {
  /// Returns a copy of this [TextTheme] with [fontVariations] applied.
  TextTheme applyFontVariations(List<FontVariation> fontVariations) {
    return copyWith(
      displayLarge: displayLarge?.copyWith(fontVariations: fontVariations),
      displayMedium: displayMedium?.copyWith(fontVariations: fontVariations),
      displaySmall: displaySmall?.copyWith(fontVariations: fontVariations),
      headlineLarge: headlineLarge?.copyWith(fontVariations: fontVariations),
      headlineMedium: headlineMedium?.copyWith(fontVariations: fontVariations),
      headlineSmall: headlineSmall?.copyWith(fontVariations: fontVariations),
      titleLarge: titleLarge?.copyWith(fontVariations: fontVariations),
      titleMedium: titleMedium?.copyWith(fontVariations: fontVariations),
      titleSmall: titleSmall?.copyWith(fontVariations: fontVariations),
      bodyLarge: bodyLarge?.copyWith(fontVariations: fontVariations),
      bodyMedium: bodyMedium?.copyWith(fontVariations: fontVariations),
      bodySmall: bodySmall?.copyWith(fontVariations: fontVariations),
      labelLarge: labelLarge?.copyWith(fontVariations: fontVariations),
      labelMedium: labelMedium?.copyWith(fontVariations: fontVariations),
      labelSmall: labelSmall?.copyWith(fontVariations: fontVariations),
    );
  }
}

/// Utility helper for persisting and reading [ThemeMode] values.
abstract final class ThemeHelper {
  /// Key for light theme (`'LIGHT'`).
  static const String lightKey = ExpressiveTheme.lightKey;

  /// Key for dark theme (`'DARK'`).
  static const String darkKey = ExpressiveTheme.darkKey;

  /// Key for system theme (`'SYSTEM'`).
  static const String systemKey = ExpressiveTheme.systemKey;

  /// Returns the standardized key associated with [theme].
  static String getThemeName(ThemeMode theme) => ExpressiveTheme.toKey(theme);

  /// Resolves a [ThemeMode] from its key or name.
  static ThemeMode getThemeByName(
    String? themeName, {
    ThemeMode fallback = ExpressiveTheme.defaultTheme,
  }) => ExpressiveTheme.fromKey(themeName, fallback: fallback);

  /// Resolves a [ThemeMode] from its key.
  static ThemeMode fromKey(
    String? key, {
    ThemeMode fallback = ExpressiveTheme.defaultTheme,
  }) => ExpressiveTheme.fromKey(key, fallback: fallback);

  /// Returns the standardized key associated with [theme].
  static String toKey(ThemeMode theme) => ExpressiveTheme.toKey(theme);
}

/// Alias for [ThemeHelper].
typedef ExpressiveThemeHelper = ThemeHelper;
