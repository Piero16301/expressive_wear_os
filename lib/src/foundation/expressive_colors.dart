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

  /// Medium emphasis: the role container color, e.g. `primaryContainer`.
  tonal,

  /// Low emphasis: a neutral `surfaceContainer` with role-colored accents.
  surface,

  /// Lowest emphasis: transparent container with an outline.
  outlined,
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
      return ExpressiveColors(
        container: variant == ExpressiveVariant.outlined
            ? Colors.transparent
            : scheme.onSurface.withValues(alpha: 0.12),
        content: scheme.onSurface.withValues(alpha: 0.38),
        secondaryContent: scheme.onSurface.withValues(alpha: 0.38),
        accent: scheme.onSurface.withValues(alpha: 0.38),
        border: variant == ExpressiveVariant.outlined
            ? BorderSide(color: scheme.onSurface.withValues(alpha: 0.12))
            : null,
      );
    }

    final effectiveVariant = selected
        ? switch (variant) {
            ExpressiveVariant.filled => ExpressiveVariant.tonal,
            ExpressiveVariant.tonal => ExpressiveVariant.filled,
            ExpressiveVariant.surface => ExpressiveVariant.tonal,
            ExpressiveVariant.outlined => ExpressiveVariant.tonal,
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
      ExpressiveVariant.tonal => ExpressiveColors(
        container: palette.container,
        content: palette.onContainer,
        secondaryContent: palette.onContainer.withValues(alpha: 0.8),
        accent: palette.onContainer,
      ),
      ExpressiveVariant.surface => ExpressiveColors(
        container: scheme.surfaceContainer,
        content: scheme.onSurface,
        secondaryContent: scheme.onSurfaceVariant,
        accent: palette.main,
      ),
      ExpressiveVariant.outlined => ExpressiveColors(
        container: Colors.transparent,
        content: scheme.onSurface,
        secondaryContent: scheme.onSurfaceVariant,
        accent: palette.main,
        border: BorderSide(color: scheme.outlineVariant),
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
