import 'package:material_ui/material_ui.dart';

/// The type scale of Material 3 Expressive for Wear OS (Roboto Flex tokens).
///
/// The styles only define size, height, weight, letter spacing and font
/// features. The font family is inherited from the ambient
/// [ThemeData.textTheme] (see [ExpressiveTypography.inheritFrom]) and colors
/// are applied by each component from the active [ColorScheme].
@immutable
class ExpressiveTypography {
  /// Creates a type scale matching the official Wear OS M3 Expressive tokens.
  const new({
    this.numeralExtraLarge = const TextStyle(
      fontSize: 60,
      height: 1,
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.numeralLarge = const TextStyle(
      fontSize: 50,
      height: 1,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.numeralMedium = const TextStyle(
      fontSize: 40,
      height: 1,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.numeralSmall = const TextStyle(
      fontSize: 30,
      height: 1,
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.numeralExtraSmall = const TextStyle(
      fontSize: 24,
      height: 1,
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.displayLarge = const TextStyle(
      fontSize: 40,
      height: 44 / 40,
      letterSpacing: 0.2,
      fontWeight: FontWeight.w500,
    ),
    this.displayMedium = const TextStyle(
      fontSize: 30,
      height: 34 / 30,
      letterSpacing: 0.2,
      fontWeight: FontWeight.w500,
    ),
    this.displaySmall = const TextStyle(
      fontSize: 24,
      height: 26 / 24,
      letterSpacing: 0.2,
      fontWeight: FontWeight.w500,
    ),
    this.titleLarge = const TextStyle(
      fontSize: 18,
      height: 20 / 18,
      letterSpacing: 0.2,
      fontWeight: FontWeight.w500,
    ),
    this.titleMedium = const TextStyle(
      fontSize: 16,
      height: 18 / 16,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w600,
    ),
    this.titleSmall = const TextStyle(
      fontSize: 14,
      height: 16 / 14,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w500,
    ),
    this.labelLarge = const TextStyle(
      fontSize: 20,
      height: 22 / 20,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w500,
    ),
    this.labelMedium = const TextStyle(
      fontSize: 15,
      height: 18 / 15,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w500,
    ),
    this.labelSmall = const TextStyle(
      fontSize: 13,
      height: 16 / 13,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w500,
    ),
    this.bodyLarge = const TextStyle(
      fontSize: 16,
      height: 18 / 16,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w400,
    ),
    this.bodyMedium = const TextStyle(
      fontSize: 14,
      height: 16 / 14,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w400,
    ),
    this.bodySmall = const TextStyle(
      fontSize: 12,
      height: 14 / 12,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w500,
    ),
    this.bodyExtraSmall = const TextStyle(
      fontSize: 10,
      height: 12 / 10,
      letterSpacing: 0.2,
      fontWeight: FontWeight.w500,
    ),
    this.arcLarge = const TextStyle(
      fontSize: 18,
      height: 22 / 18,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.arcMedium = const TextStyle(
      fontSize: 15,
      height: 18 / 15,
      letterSpacing: 0.6,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.arcSmall = const TextStyle(
      fontSize: 14,
      height: 16 / 14,
      letterSpacing: 0.6,
      fontWeight: FontWeight.w500,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.arcLargeBottom = const TextStyle(
      fontSize: 18,
      height: 22 / 18,
      letterSpacing: 1.6,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.arcMediumBottom = const TextStyle(
      fontSize: 15,
      height: 18 / 15,
      letterSpacing: 1.4,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.arcSmallBottom = const TextStyle(
      fontSize: 14,
      height: 16 / 14,
      letterSpacing: 1.4,
      fontWeight: FontWeight.w500,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
  });

  factory _fromList(List<TextStyle> s) {
    return ExpressiveTypography(
      numeralExtraLarge: s[0],
      numeralLarge: s[1],
      numeralMedium: s[2],
      numeralSmall: s[3],
      numeralExtraSmall: s[4],
      displayLarge: s[5],
      displayMedium: s[6],
      displaySmall: s[7],
      titleLarge: s[8],
      titleMedium: s[9],
      titleSmall: s[10],
      labelLarge: s[11],
      labelMedium: s[12],
      labelSmall: s[13],
      bodyLarge: s[14],
      bodyMedium: s[15],
      bodySmall: s[16],
      bodyExtraSmall: s[17],
      arcLarge: s[18],
      arcMedium: s[19],
      arcSmall: s[20],
      arcLargeBottom: s[21],
      arcMediumBottom: s[22],
      arcSmallBottom: s[23],
    );
  }

  /// Extra-large numbers (60 sp).
  final TextStyle numeralExtraLarge;

  /// Large numbers (50 sp), e.g. a timer.
  final TextStyle numeralLarge;

  /// Medium numbers (40 sp), e.g. values inside data cards.
  final TextStyle numeralMedium;

  /// Small numbers (30 sp), e.g. values inside compact data cards.
  final TextStyle numeralSmall;

  /// Extra-small numbers (24 sp), e.g. picker values.
  final TextStyle numeralExtraSmall;

  /// The largest display text (40 / 44).
  final TextStyle displayLarge;

  /// Medium display text (30 / 34).
  final TextStyle displayMedium;

  /// Small display text (24 / 26).
  final TextStyle displaySmall;

  /// Large titles (18 / 20).
  final TextStyle titleLarge;

  /// Medium titles (16 / 18), e.g. card titles and list headers.
  final TextStyle titleMedium;

  /// Small titles (14 / 16), e.g. list subheaders.
  final TextStyle titleSmall;

  /// Large labels (20 / 22).
  final TextStyle labelLarge;

  /// Medium labels (15 / 18), e.g. button labels.
  final TextStyle labelMedium;

  /// Small labels (13 / 16), e.g. compact button labels.
  final TextStyle labelSmall;

  /// Large body text (16 / 18).
  final TextStyle bodyLarge;

  /// Medium body text (14 / 16).
  final TextStyle bodyMedium;

  /// Small body text (12 / 14), e.g. secondary labels.
  final TextStyle bodySmall;

  /// Extra small body text (10 / 12), e.g. captions and chart labels.
  final TextStyle bodyExtraSmall;

  /// Large curved text along the top arc (18 / 22, +0.4).
  final TextStyle arcLarge;

  /// Medium curved text along the top arc (15 / 18, +0.6), e.g. `TimeText`.
  final TextStyle arcMedium;

  /// Small curved text along the top arc (14 / 16, +0.6).
  final TextStyle arcSmall;

  /// Large curved text along the bottom arc (18 / 22, +1.6).
  final TextStyle arcLargeBottom;

  /// Medium curved text along the bottom arc (15 / 18, +1.4).
  final TextStyle arcMediumBottom;

  /// Small curved text along the bottom arc (14 / 16, +1.4).
  final TextStyle arcSmallBottom;

  List<TextStyle> get _styles => [
    numeralExtraLarge,
    numeralLarge,
    numeralMedium,
    numeralSmall,
    numeralExtraSmall,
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
    arcLarge,
    arcMedium,
    arcSmall,
    arcLargeBottom,
    arcMediumBottom,
    arcSmallBottom,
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
    TextStyle? numeralExtraLarge,
    TextStyle? numeralLarge,
    TextStyle? numeralMedium,
    TextStyle? numeralSmall,
    TextStyle? numeralExtraSmall,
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
    TextStyle? arcLarge,
    TextStyle? arcMedium,
    TextStyle? arcSmall,
    TextStyle? arcLargeBottom,
    TextStyle? arcMediumBottom,
    TextStyle? arcSmallBottom,
  }) {
    return ExpressiveTypography(
      numeralExtraLarge: numeralExtraLarge ?? this.numeralExtraLarge,
      numeralLarge: numeralLarge ?? this.numeralLarge,
      numeralMedium: numeralMedium ?? this.numeralMedium,
      numeralSmall: numeralSmall ?? this.numeralSmall,
      numeralExtraSmall: numeralExtraSmall ?? this.numeralExtraSmall,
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
      arcLarge: arcLarge ?? this.arcLarge,
      arcMedium: arcMedium ?? this.arcMedium,
      arcSmall: arcSmall ?? this.arcSmall,
      arcLargeBottom: arcLargeBottom ?? this.arcLargeBottom,
      arcMediumBottom: arcMediumBottom ?? this.arcMediumBottom,
      arcSmallBottom: arcSmallBottom ?? this.arcSmallBottom,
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
