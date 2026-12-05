import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom summary label displaying an optional caption above a highlighted
/// value and optional leading icon (e.g. `"Daily goal"` / `"10,000"` or
/// `"Current streak"` / `"⚡ 3 days"`).
class ExpressiveBottomLabel extends StatelessWidget {
  /// Creates a bottom summary label.
  const new({
    required this.value,
    this.label,
    this.icon,
    this.iconData,
    this.role = ExpressiveColorRole.primary,
    this.labelColor,
    this.valueColor,
    this.iconColor,
    this.labelStyle,
    this.valueStyle,
    this.iconSize = 14,
    this.spacing = 2,
    this.iconSpacing = 4,
    this.maxLines = 2,
    this.onTap,
    super.key,
  }) : assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Primary highlighted text (e.g. `"10,000"` or `"3 days"`).
  final String value;

  /// Optional secondary caption displayed above [value] (e.g. `"Daily goal"`).
  final String? label;

  /// Optional custom leading widget rendered beside [value].
  final Widget? icon;

  /// Optional leading icon rendered beside [value].
  final IconData? iconData;

  /// Color role used to resolve the accent color from [ColorScheme].
  final ExpressiveColorRole role;

  /// Overrides the color of [label]. Defaults to the role accent color.
  final Color? labelColor;

  /// Overrides the color of [value]. Defaults to [ColorScheme.onSurface].
  final Color? valueColor;

  /// Overrides the color of the leading icon. Defaults to the role accent.
  final Color? iconColor;

  /// Overrides the style of [label]. Defaults to
  /// `ExpressiveTypography.bodyExtraSmall`.
  final TextStyle? labelStyle;

  /// Overrides the style of [value]. Defaults to
  /// `ExpressiveTypography.labelMedium`.
  final TextStyle? valueStyle;

  /// Size of [iconData]. Defaults to `14`.
  final double iconSize;

  /// Vertical gap between [label] and [value].
  final double spacing;

  /// Horizontal gap between the icon and [value].
  final double iconSpacing;

  /// Maximum number of lines for [value].
  final int maxLines;

  /// Optional tap callback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final roleColors = ExpressiveColors.of(
      context,
      role: role,
      variant: ExpressiveVariant.surface,
    );

    final effectiveLabelColor = labelColor ?? roleColors.accent;
    final effectiveValueColor = valueColor ?? scheme.onSurface;
    final effectiveIconColor = iconColor ?? roleColors.accent;
    final hasIcon = icon != null || iconData != null;

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null && label!.isNotEmpty) ...[
          Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: (labelStyle ?? tokens.typography.bodyExtraSmall).copyWith(
              color: effectiveLabelColor,
            ),
          ),
          SizedBox(height: spacing),
        ],
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasIcon) ...[
              IconTheme.merge(
                data: IconThemeData(color: effectiveIconColor, size: iconSize),
                child: icon ?? Icon(iconData),
              ),
              SizedBox(width: iconSpacing),
            ],
            Flexible(
              child: Text(
                value,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: (valueStyle ?? tokens.typography.labelMedium).copyWith(
                  color: effectiveValueColor,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    if (onTap != null) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}
