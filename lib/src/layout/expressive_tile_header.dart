import 'package:expressive_wear_os/src/foundation/expressive_breakpoints.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Top header for a Wear OS tile layout with an app icon badge and an optional
/// title underneath.
///
/// Colors are resolved from the ambient [ColorScheme] using [role] unless
/// overridden via [badgeColor], [iconColor], or [titleColor].
class ExpressiveTileHeader extends StatelessWidget {
  /// Creates a tile header.
  const new({
    this.title,
    this.icon,
    this.iconData,
    this.role = ExpressiveColorRole.primary,
    this.badgeColor,
    this.iconColor,
    this.titleColor,
    this.titleStyle,
    this.badgeSize,
    this.iconSize,
    this.spacing = 4,
    this.showTitleOnSmallScreen = true,
    this.maxLines = 1,
    super.key,
  }) : assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Optional title displayed beneath the badge icon.
  final String? title;

  /// Optional custom widget rendered inside the circular app badge.
  final Widget? icon;

  /// Optional icon rendered inside the circular app badge.
  final IconData? iconData;

  /// Color role used to resolve the badge colors from [ColorScheme].
  final ExpressiveColorRole role;

  /// Overrides the circular badge background color.
  final Color? badgeColor;

  /// Overrides the icon color inside the badge.
  final Color? iconColor;

  /// Overrides the title text color. Defaults to [ColorScheme.onSurface].
  final Color? titleColor;

  /// Overrides the title text style. Defaults to
  /// `ExpressiveTypography.titleSmall`.
  final TextStyle? titleStyle;

  /// Diameter of the circular badge. Defaults to `18` on small screens and
  /// `20` on large screens.
  final double? badgeSize;

  /// Size of [iconData]. Defaults to 65% of [badgeSize].
  final double? iconSize;

  /// Vertical gap between the badge and [title].
  final double spacing;

  /// Whether [title] is shown on screens narrower than
  /// [ExpressiveBreakpoints.largeScreenThreshold].
  final bool showTitleOnSmallScreen;

  /// Maximum lines for [title].
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final isLarge = ExpressiveBreakpoints.isLarge(context);
    final colors = ExpressiveColors.of(context, role: role);

    final effectiveBadgeSize = badgeSize ?? (isLarge ? 20.0 : 18.0);
    final effectiveIconSize = iconSize ?? (effectiveBadgeSize * 0.65);
    final effectiveBadgeColor = badgeColor ?? colors.container;
    final effectiveIconColor = iconColor ?? colors.content;
    final effectiveTitleColor = titleColor ?? scheme.onSurface;
    final shouldShowTitle =
        title != null &&
        title!.isNotEmpty &&
        (isLarge || showTitleOnSmallScreen);

    final hasBadge = icon != null || iconData != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasBadge)
          Container(
            width: effectiveBadgeSize,
            height: effectiveBadgeSize,
            decoration: BoxDecoration(
              color: effectiveBadgeColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: IconTheme.merge(
              data: IconThemeData(
                color: effectiveIconColor,
                size: effectiveIconSize,
              ),
              child: icon ?? Icon(iconData),
            ),
          ),
        if (hasBadge && shouldShowTitle) SizedBox(height: spacing),
        if (shouldShowTitle)
          Text(
            title!,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: (titleStyle ?? tokens.typography.titleSmall).copyWith(
              color: effectiveTitleColor,
            ),
          ),
      ],
    );
  }
}
