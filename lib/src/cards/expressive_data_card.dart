import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Density presets for [ExpressiveDataCard].
enum ExpressiveDataCardSize {
  /// Compact card suited for 2–3 column grids (e.g. weather hourly or speed/distance).
  compact,

  /// Large card suited for focal single or paired metrics (e.g. alarm time).
  large,
}

/// Compact or large metric card displaying an optional icon or [title], a
/// prominent [value], and an optional [unit] / subtitle (e.g. `"Max spd"` /
/// `"46.5"` / `"mph"` or `"69°"` / `"NOW"`).
class ExpressiveDataCard extends StatelessWidget {
  /// Creates an expressive data card.
  const new({
    required this.value,
    this.title,
    this.unit,
    this.icon,
    this.iconData,
    this.size = ExpressiveDataCardSize.compact,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.tonal,
    this.selected = false,
    this.enabled = true,
    this.onTap,
    this.onLongPress,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.secondaryColor,
    this.iconColor,
    this.borderSide,
    this.titleStyle,
    this.valueStyle,
    this.unitStyle,
    this.iconSize,
    this.radius,
    this.pressedRadius,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Primary metric value (e.g. `"46.5"`, `"69°"`, `"9"`).
  final String value;

  /// Optional top label (e.g. `"Max spd"`, `"Distance"`).
  final String? title;

  /// Optional bottom unit or caption (e.g. `"mph"`, `"NOW"`, `"miles"`).
  final String? unit;

  /// Optional custom top icon widget.
  final Widget? icon;

  /// Optional top icon data.
  final IconData? iconData;

  /// Density preset ([ExpressiveDataCardSize.compact] or
  /// [ExpressiveDataCardSize.large]).
  final ExpressiveDataCardSize size;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Visual emphasis variant. Defaults to [ExpressiveVariant.tonal].
  final ExpressiveVariant variant;

  /// Whether the card is selected.
  final bool selected;

  /// Whether the card responds to touch when [onTap] or [onLongPress] is set.
  final bool enabled;

  /// Optional tap callback.
  final VoidCallback? onTap;

  /// Optional long-press callback.
  final VoidCallback? onLongPress;

  /// Optional explicit width.
  final double? width;

  /// Optional explicit height.
  final double? height;

  /// Overrides inner padding.
  final EdgeInsetsGeometry? padding;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved primary value color.
  final Color? foregroundColor;

  /// Overrides the resolved title and unit color.
  final Color? secondaryColor;

  /// Overrides the resolved icon color.
  final Color? iconColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the title text style.
  final TextStyle? titleStyle;

  /// Overrides the value text style.
  final TextStyle? valueStyle;

  /// Overrides the unit text style.
  final TextStyle? unitStyle;

  /// Size of [iconData]. Defaults to `18` (compact) or `22` (large).
  final double? iconSize;

  /// Overrides the resting corner radius. Defaults to `shapes.large` (compact)
  /// or `shapes.extraLarge` (large).
  final double? radius;

  /// Overrides the pressed corner radius. Defaults to `shapes.medium`.
  final double? pressedRadius;

  /// Optional accessibility label.
  final String? semanticLabel;

  /// Overrides [ExpressiveWearTheme.hapticFeedback].
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: variant,
      enabled: enabled,
      selected: selected,
    );

    final isLarge = size == ExpressiveDataCardSize.large;
    final fg = foregroundColor ?? colors.content;
    final subFg = secondaryColor ?? colors.secondaryContent;
    final effectiveIconColor = iconColor ?? colors.accent;
    final hasIcon = icon != null || iconData != null;
    final hasTitle = title != null && title!.isNotEmpty;
    final hasUnit = unit != null && unit!.isNotEmpty;

    final defaultValueStyle = isLarge
        ? tokens.typography.numeralMedium
        : tokens.typography.titleLarge;

    final defaultRadius = selected
        ? tokens.shapes.medium
        : (isLarge ? tokens.shapes.large : ExpressiveShapes.full);

    return ExpressiveInteractiveSurface(
      backgroundColor: backgroundColor ?? colors.container,
      foregroundColor: fg,
      radius: radius ?? defaultRadius,
      pressedRadius: pressedRadius ?? tokens.shapes.medium,
      borderSide: borderSide ?? colors.border,
      onTap: onTap,
      onLongPress: onLongPress,
      enabled: enabled,
      selected: selected,
      isButton: onTap != null || onLongPress != null,
      semanticLabel:
          semanticLabel ??
          [if (hasTitle) title!, value, if (hasUnit) unit!].join(' '),
      width: width,
      height: height,
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: isLarge ? 12 : 8,
            vertical: isLarge ? 10 : 8,
          ),
      hapticFeedback: hapticFeedback,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hasIcon) ...[
              IconTheme.merge(
                data: IconThemeData(
                  color: effectiveIconColor,
                  size: iconSize ?? (isLarge ? 22 : 18),
                ),
                child: icon ?? Icon(iconData),
              ),
              const SizedBox(height: 4),
            ],
            if (hasTitle) ...[
              Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: (titleStyle ?? tokens.typography.bodyExtraSmall)
                    .copyWith(color: subFg),
              ),
              const SizedBox(height: 2),
            ],
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: (valueStyle ?? defaultValueStyle).copyWith(color: fg),
              ),
            ),
            if (hasUnit) ...[
              const SizedBox(height: 2),
              Text(
                unit!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: (unitStyle ?? tokens.typography.bodyExtraSmall).copyWith(
                  color: subFg,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
