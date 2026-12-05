import 'package:material_ui/material_ui.dart';

/// The type scale of Material 3 Expressive for Wear OS.
///
/// The styles only define size, height, weight and letter spacing. The font
/// family is inherited from the ambient [ThemeData.textTheme] (see
/// [ExpressiveTypography.inheritFrom]) and colors are applied by each
/// component from the active [ColorScheme].
@immutable
class ExpressiveTypography {
  /// Creates a type scale. Omitted styles use the Wear OS defaults.
  const new({
    this.numeralLarge = const TextStyle(
      fontSize: 50,
      height: 1,
      fontWeight: FontWeight.w500,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.numeralMedium = const TextStyle(
      fontSize: 40,
      height: 1,
      fontWeight: FontWeight.w500,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.numeralSmall = const TextStyle(
      fontSize: 30,
      height: 1,
      fontWeight: FontWeight.w500,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.displayLarge = const TextStyle(
      fontSize: 40,
      height: 46 / 40,
      fontWeight: FontWeight.w500,
    ),
    this.displayMedium = const TextStyle(
      fontSize: 30,
      height: 36 / 30,
      fontWeight: FontWeight.w500,
    ),
    this.displaySmall = const TextStyle(
      fontSize: 24,
      height: 28 / 24,
      fontWeight: FontWeight.w500,
    ),
    this.titleLarge = const TextStyle(
      fontSize: 20,
      height: 24 / 20,
      fontWeight: FontWeight.w500,
    ),
    this.titleMedium = const TextStyle(
      fontSize: 16,
      height: 20 / 16,
      fontWeight: FontWeight.w500,
    ),
    this.titleSmall = const TextStyle(
      fontSize: 14,
      height: 18 / 14,
      fontWeight: FontWeight.w500,
    ),
    this.labelLarge = const TextStyle(
      fontSize: 20,
      height: 24 / 20,
      fontWeight: FontWeight.w500,
    ),
    this.labelMedium = const TextStyle(
      fontSize: 15,
      height: 18 / 15,
      fontWeight: FontWeight.w500,
    ),
    this.labelSmall = const TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w500,
    ),
    this.bodyLarge = const TextStyle(
      fontSize: 16,
      height: 20 / 16,
      fontWeight: FontWeight.w400,
    ),
    this.bodyMedium = const TextStyle(
      fontSize: 14,
      height: 18 / 14,
      fontWeight: FontWeight.w400,
    ),
    this.bodySmall = const TextStyle(
      fontSize: 13,
      height: 16 / 13,
      fontWeight: FontWeight.w400,
    ),
    this.bodyExtraSmall = const TextStyle(
      fontSize: 12,
      height: 14 / 12,
      fontWeight: FontWeight.w400,
    ),
  });

  factory _fromList(List<TextStyle> s) {
    return ExpressiveTypography(
      numeralLarge: s[0],
      numeralMedium: s[1],
      numeralSmall: s[2],
      displayLarge: s[3],
      displayMedium: s[4],
      displaySmall: s[5],
      titleLarge: s[6],
      titleMedium: s[7],
      titleSmall: s[8],
      labelLarge: s[9],
      labelMedium: s[10],
      labelSmall: s[11],
      bodyLarge: s[12],
      bodyMedium: s[13],
      bodySmall: s[14],
      bodyExtraSmall: s[15],
    );
  }

  /// Large numbers, e.g. a timer.
  final TextStyle numeralLarge;

  /// Medium numbers, e.g. values inside data cards.
  final TextStyle numeralMedium;

  /// Small numbers, e.g. values inside compact data cards.
  final TextStyle numeralSmall;

  /// The largest display text.
  final TextStyle displayLarge;

  /// Medium display text.
  final TextStyle displayMedium;

  /// Small display text, e.g. the value of a graph data card.
  final TextStyle displaySmall;

  /// Large titles, e.g. text buttons.
  final TextStyle titleLarge;

  /// Medium titles, e.g. card titles and bottom label values.
  final TextStyle titleMedium;

  /// Small titles, e.g. the tile header title.
  final TextStyle titleSmall;

  /// Large labels.
  final TextStyle labelLarge;

  /// Medium labels, e.g. button labels.
  final TextStyle labelMedium;

  /// Small labels, e.g. data card titles.
  final TextStyle labelSmall;

  /// Large body text.
  final TextStyle bodyLarge;

  /// Medium body text.
  final TextStyle bodyMedium;

  /// Small body text, e.g. secondary labels.
  final TextStyle bodySmall;

  /// Extra small body text, e.g. captions and chart labels.
  final TextStyle bodyExtraSmall;

  List<TextStyle> get _styles => [
    numeralLarge,
    numeralMedium,
    numeralSmall,
    displayLarge,
    displayMedium,
    displaySmall,
    titleLarge,
    titleMedium,
    titleSmall,
    labelLarge,
    labelMedium,
    labelSmall,
    bodyLarge,
    bodyMedium,
    bodySmall,
    bodyExtraSmall,
  ];

  /// Fills in the font family of each style from [textTheme] when the style
  /// does not define one, so the app font is inherited automatically.
  ExpressiveTypography inheritFrom(TextTheme textTheme) {
    final base = textTheme.bodyMedium;
    if (base == null) return this;
    return ExpressiveTypography._fromList([
      for (final style in _styles)
        if (style.fontFamily == null)
          style.copyWith(
            fontFamily: base.fontFamily,
            fontFamilyFallback: base.fontFamilyFallback,
          )
        else
          style,
    ]);
  }

  /// Returns a copy of this scale with the given styles replaced.
  ExpressiveTypography copyWith({
    TextStyle? numeralLarge,
    TextStyle? numeralMedium,
    TextStyle? numeralSmall,
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? bodyExtraSmall,
  }) {
    return ExpressiveTypography(
      numeralLarge: numeralLarge ?? this.numeralLarge,
      numeralMedium: numeralMedium ?? this.numeralMedium,
      numeralSmall: numeralSmall ?? this.numeralSmall,
      displayLarge: displayLarge ?? this.displayLarge,
      displayMedium: displayMedium ?? this.displayMedium,
      displaySmall: displaySmall ?? this.displaySmall,
      titleLarge: titleLarge ?? this.titleLarge,
      titleMedium: titleMedium ?? this.titleMedium,
      titleSmall: titleSmall ?? this.titleSmall,
      labelLarge: labelLarge ?? this.labelLarge,
      labelMedium: labelMedium ?? this.labelMedium,
      labelSmall: labelSmall ?? this.labelSmall,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodySmall: bodySmall ?? this.bodySmall,
      bodyExtraSmall: bodyExtraSmall ?? this.bodyExtraSmall,
    );
  }

  /// Linearly interpolates between two type scales.
  // Follows Flutter's static `lerp` convention.
  // ignore: prefer_constructors_over_static_methods
  static ExpressiveTypography lerp(
    ExpressiveTypography a,
    ExpressiveTypography b,
    double t,
  ) {
    final aStyles = a._styles;
    final bStyles = b._styles;
    return ExpressiveTypography._fromList([
      for (var i = 0; i < aStyles.length; i++)
        TextStyle.lerp(aStyles[i], bStyles[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (other is! ExpressiveTypography) return false;
    final a = _styles;
    final b = other._styles;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_styles);
}
