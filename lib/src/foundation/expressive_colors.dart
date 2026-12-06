import 'package:material_ui/material_ui.dart';

/// The color family of the active [ColorScheme] a component is painted with.
enum ExpressiveColorRole {
  /// Uses `primary`, `onPrimary`, `primaryContainer` and
  /// `onPrimaryContainer`.
  primary,

  /// Uses `secondary`, `onSecondary`, `secondaryContainer` and
  /// `onSecondaryContainer`.
  secondary,

  /// Uses `tertiary`, `onTertiary`, `tertiaryContainer` and
  /// `onTertiaryContainer`.
  tertiary,

  /// Uses `error`, `onError`, `errorContainer` and `onErrorContainer`.
  error,

  /// Uses the neutral surface colors of the scheme.
  neutral,
}

/// The emphasis level used to paint a component.
enum ExpressiveVariant {
  /// High emphasis: the role color as container, e.g. `primary`.
  filled,

  /// High-medium emphasis (Figma `Filled Variant` / `Variant (Highlighted)`):
  /// the role container color, e.g. `primaryContainer`.
  filledVariant,

  /// Medium emphasis (Figma `Tonal`): `surfaceContainer` with role-colored
  /// accents and `onSurface` content.
  tonal,

  /// Low emphasis: `surfaceContainerLow` with role-colored accents.
  surface,

  /// Outlined emphasis (Figma `Outline`): transparent container with an
  /// `outline` border.
  outlined,

  /// Lowest emphasis (Figma `Child (No background)`): transparent container
  /// without border.
  child,
}

/// Wear OS Material 3 Expressive extended color tokens (dim and semantic roles)
/// not present in Flutter's standard [ColorScheme].
@immutable
class ExpressiveWearColorTokens {
  const new({
    this.primaryDim = const Color(0xFFD0BCFF),
    this.secondaryDim = const Color(0xFFBAC3FF),
    this.tertiaryDim = const Color(0xFFFFB77A),
    this.errorDim = const Color(0xFFEC928E),
    this.semanticGreen = const Color(0xFF93E5C3),
    this.onSemanticGreen = const Color(0xFF003828),
    this.semanticYellow = const Color(0xFFFEE170),
    this.onSemanticYellow = const Color(0xFF3A3000),
  });

  /// Derives dim tokens from an active [ColorScheme] while preserving the
  /// official M3 Wear OS semantic status colors.
  factory fromScheme(ColorScheme scheme) {
    return ExpressiveWearColorTokens(
      primaryDim: Color.lerp(scheme.primary, scheme.primaryContainer, 0.28)!,
      secondaryDim: Color.lerp(
        scheme.secondary,
        scheme.secondaryContainer,
        0.28,
      )!,
      tertiaryDim: Color.lerp(scheme.tertiary, scheme.tertiaryContainer, 0.28)!,
      errorDim: Color.lerp(scheme.error, scheme.errorContainer, 0.22)!,
    );
  }

  /// Dimmed primary role (`primary-dim`).
  final Color primaryDim;

  /// Dimmed secondary role (`secondary-dim`).
  final Color secondaryDim;

  /// Dimmed tertiary role (`tertiary-dim`).
  final Color tertiaryDim;

  /// Dimmed error role (`error-dim`).
  final Color errorDim;

  /// Semantic green container (`semantic/green G85`).
  final Color semanticGreen;

  /// Foreground on [semanticGreen] (`semantic/on-green G20`).
  final Color onSemanticGreen;

  /// Semantic yellow container (`semantic/yellow Y90`).
  final Color semanticYellow;

  /// Foreground on [semanticYellow] (`semantic/on-yellow Y20`).
  final Color onSemanticYellow;
}

/// Colors resolved from the ambient [ColorScheme] for a component.
///
/// Every component in this package resolves its colors through
/// [ExpressiveColors.of], so apps only have to configure their [ThemeData]
/// and every component inherits the active theme automatically.
@immutable
class ExpressiveColors {
  /// Creates a set of resolved colors.
  const new({
    required this.container,
    required this.content,
    required this.secondaryContent,
    required this.accent,
    this.border,
  });

  /// Resolves the colors of [role] and [variant] from [scheme].
  ///
  /// When [selected] is true the emphasis is swapped (filled ⇄ tonal) so
  /// selected items stand out from their siblings. When [enabled] is false
  /// the Material disabled colors are used.
  factory resolve(
    ColorScheme scheme, {
    ExpressiveColorRole role = ExpressiveColorRole.primary,
    ExpressiveVariant variant = ExpressiveVariant.filled,
    bool enabled = true,
    bool selected = false,
  }) {
    if (!enabled) {
      final isTransparent =
          variant == ExpressiveVariant.outlined ||
          variant == ExpressiveVariant.child;
      return ExpressiveColors(
        container: isTransparent
            ? Colors.transparent
            : scheme.onSurface.withValues(alpha: 0.12),
        content: scheme.onSurface.withValues(alpha: 0.38),
        secondaryContent: scheme.onSurface.withValues(alpha: 0.38),
        accent: scheme.onSurface.withValues(alpha: 0.38),
        border: variant == ExpressiveVariant.outlined
            ? BorderSide(color: scheme.onSurface.withValues(alpha: 0.20))
            : null,
      );
    }

    final effectiveVariant = selected
        ? switch (variant) {
            ExpressiveVariant.filled => ExpressiveVariant.filledVariant,
            ExpressiveVariant.filledVariant => ExpressiveVariant.filled,
            ExpressiveVariant.tonal => ExpressiveVariant.filled,
            ExpressiveVariant.surface => ExpressiveVariant.filledVariant,
            ExpressiveVariant.outlined => ExpressiveVariant.filledVariant,
            ExpressiveVariant.child => ExpressiveVariant.filledVariant,
          }
        : variant;

    final palette = _RolePalette.of(scheme, role);

    return switch (effectiveVariant) {
      ExpressiveVariant.filled => ExpressiveColors(
        container: palette.main,
        content: palette.onMain,
        secondaryContent: palette.onMain.withValues(alpha: 0.8),
        accent: palette.onMain,
      ),
      ExpressiveVariant.filledVariant => ExpressiveColors(
        container: palette.container,
        content: palette.onContainer,
        secondaryContent: palette.onContainer.withValues(alpha: 0.8),
        accent: palette.onContainer,
      ),
      ExpressiveVariant.tonal => ExpressiveColors(
        container: scheme.surfaceContainer,
        content: scheme.onSurface,
        secondaryContent: scheme.onSurfaceVariant,
        accent: palette.main,
      ),
      ExpressiveVariant.surface => ExpressiveColors(
        container: scheme.surfaceContainerLow,
        content: scheme.onSurface,
        secondaryContent: scheme.onSurfaceVariant,
        accent: palette.main,
      ),
      ExpressiveVariant.outlined => ExpressiveColors(
        container: Colors.transparent,
        content: scheme.onSurface,
        secondaryContent: scheme.onSurfaceVariant,
        accent: palette.main,
        border: BorderSide(color: scheme.outline),
      ),
      ExpressiveVariant.child => ExpressiveColors(
        container: Colors.transparent,
        content: scheme.onSurface,
        secondaryContent: scheme.onSurfaceVariant,
        accent: palette.main,
      ),
    };
  }

  /// Resolves the colors from the [ColorScheme] of the closest [Theme].
  factory of(
    BuildContext context, {
    ExpressiveColorRole role = ExpressiveColorRole.primary,
    ExpressiveVariant variant = ExpressiveVariant.filled,
    bool enabled = true,
    bool selected = false,
  }) {
    return ExpressiveColors.resolve(
      Theme.of(context).colorScheme,
      role: role,
      variant: variant,
      enabled: enabled,
      selected: selected,
    );
  }

  /// Default base seed color for dynamic themes.
  static const Color defaultColor = Colors.teal;

  /// Available seed colors with their standardized persistence keys.
  static const Map<String, Color> palette = <String, Color>{
    'RED': Colors.red,
    'PINK': Colors.pink,
    'PURPLE': Colors.purple,
    'DEEP_PURPLE': Colors.deepPurple,
    'INDIGO': Colors.indigo,
    'BLUE': Colors.blue,
    'LIGHT_BLUE': Colors.lightBlue,
    'CYAN': Colors.cyan,
    'TEAL': Colors.teal,
    'GREEN': Colors.green,
    'LIGHT_GREEN': Colors.lightGreen,
    'LIME': Colors.lime,
    'YELLOW': Colors.yellow,
    'AMBER': Colors.amber,
    'ORANGE': Colors.orange,
    'DEEP_ORANGE': Colors.deepOrange,
    'BROWN': Colors.brown,
    'GREY': Colors.grey,
    'BLUE_GREY': Colors.blueGrey,
  };

  /// Returns the palette [Color] matching [key] (e.g. `'GREEN'`, `'RED'`), or
  /// [defaultColor] when null or unknown.
  static Color fromKey(String? key) {
    if (key == null) return defaultColor;
    return palette[key.toUpperCase()] ?? defaultColor;
  }

  /// Returns the standardized palette key associated with [color].
  static String toKey(Color color) {
    for (final entry in palette.entries) {
      if (entry.value.toARGB32() == color.toARGB32()) {
        return entry.key;
      }
    }
    return 'GREEN';
  }

  /// The background color of the component.
  final Color container;

  /// The color of primary content such as labels.
  final Color content;

  /// The color of secondary content such as subtitles or units.
  final Color secondaryContent;

  /// The color of accents such as icons or progress indicators.
  final Color accent;

  /// The optional outline of the component.
  final BorderSide? border;

  /// Returns a copy of these colors with the given fields replaced.
  ExpressiveColors copyWith({
    Color? container,
    Color? content,
    Color? secondaryContent,
    Color? accent,
    BorderSide? border,
  }) {
    return ExpressiveColors(
      container: container ?? this.container,
      content: content ?? this.content,
      secondaryContent: secondaryContent ?? this.secondaryContent,
      accent: accent ?? this.accent,
      border: border ?? this.border,
    );
  }

  /// Linearly interpolates between two sets of colors.
  // Follows Flutter's static `lerp` convention.
  // ignore: prefer_constructors_over_static_methods
  static ExpressiveColors lerp(
    ExpressiveColors a,
    ExpressiveColors b,
    double t,
  ) {
    final clamped = t.clamp(0.0, 1.0);
    return ExpressiveColors(
      container: Color.lerp(a.container, b.container, clamped)!,
      content: Color.lerp(a.content, b.content, clamped)!,
      secondaryContent: Color.lerp(
        a.secondaryContent,
        b.secondaryContent,
        clamped,
      )!,
      accent: Color.lerp(a.accent, b.accent, clamped)!,
      border: _lerpBorder(a.border, b.border, clamped),
    );
  }

  static BorderSide? _lerpBorder(BorderSide? a, BorderSide? b, double t) {
    if (a == null && b == null) return null;
    return BorderSide.lerp(
      a ?? BorderSide(color: b!.color.withValues(alpha: 0), width: 0),
      b ?? BorderSide(color: a!.color.withValues(alpha: 0), width: 0),
      t,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExpressiveColors &&
        other.container == container &&
        other.content == content &&
        other.secondaryContent == secondaryContent &&
        other.accent == accent &&
        other.border == border;
  }

  @override
  int get hashCode =>
      Object.hash(container, content, secondaryContent, accent, border);
}

class _RolePalette {
  const new(this.main, this.onMain, this.container, this.onContainer);

  factory of(ColorScheme scheme, ExpressiveColorRole role) {
    return switch (role) {
      ExpressiveColorRole.primary => _RolePalette(
        scheme.primary,
        scheme.onPrimary,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      ExpressiveColorRole.secondary => _RolePalette(
        scheme.secondary,
        scheme.onSecondary,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      ExpressiveColorRole.tertiary => _RolePalette(
        scheme.tertiary,
        scheme.onTertiary,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      ExpressiveColorRole.error => _RolePalette(
        scheme.error,
        scheme.onError,
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      ExpressiveColorRole.neutral => _RolePalette(
        scheme.onSurface,
        scheme.surface,
        scheme.surfaceContainerHighest,
        scheme.onSurface,
      ),
    };
  }

  final Color main;
  final Color onMain;
  final Color container;
  final Color onContainer;
}
