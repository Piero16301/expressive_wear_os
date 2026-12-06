import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Icon size presets matching the official Wear OS Figma `Button` component.
enum ExpressiveButtonIconSize {
  /// Default icon size (26 dp).
  standard(26),

  /// Large icon size (32 dp).
  large(32),

  /// Extra-large icon size (36 dp).
  extraLarge(36);

  new(this.size);

  /// Icon diameter in logical pixels.
  final double size;
}

/// Content alignment options for [ExpressiveButton].
enum ExpressiveButtonAlignment {
  /// Aligns icon and text to the start (left in LTR).
  start,

  /// Centers the label (when no leading icon is present, or centered layout).
  center,
}

/// Full-width pill-shaped Wear OS button with an optional leading icon,
/// primary [label], optional [secondaryLabel], and optional [trailing] widget
/// (e.g. `"Cycle · 45 min • High"` or `"Home · 30 Waterloo Road..."`).
class ExpressiveButton extends StatelessWidget {
  /// Creates an expressive pill button.
  const new({
    required this.label,
    this.secondaryLabel,
    this.icon,
    this.iconData,
    this.trailing,
    this.onPressed,
    this.onLongPress,
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.selected = false,
    this.enabled = true,
    this.height = 52,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.iconSize,
    this.iconSizePreset = ExpressiveButtonIconSize.standard,
    this.alignment,
    this.backgroundColor,
    this.foregroundColor,
    this.secondaryColor,
    this.borderSide,
    this.labelStyle,
    this.secondaryLabelStyle,
    this.radius,
    this.pressedRadius,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Primary text label.
  final String label;

  /// Optional subtitle displayed below [label].
  final String? secondaryLabel;

  /// Optional custom leading widget.
  final Widget? icon;

  /// Optional leading icon.
  final IconData? iconData;

  /// Optional trailing widget (e.g. chevron, status badge, or toggle).
  final Widget? trailing;

  /// Called when tapped.
  final VoidCallback? onPressed;

  /// Called when long-pressed.
  final VoidCallback? onLongPress;

  /// Visual emphasis variant. Defaults to [ExpressiveVariant.tonal].
  final ExpressiveVariant variant;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Whether the button is selected.
  final bool selected;

  /// Whether the button is enabled.
  final bool enabled;

  /// Minimum height of the button. Defaults to `52`.
  final double height;

  /// Inner padding of the button.
  final EdgeInsetsGeometry padding;

  /// Explicit override for [iconData] size. When null, [iconSizePreset] is
  /// used (default `26` dp matching Figma).
  final double? iconSize;

  /// Preset size for [iconData] (`26`, `32`, or `36` dp).
  final ExpressiveButtonIconSize iconSizePreset;

  /// Optional horizontal alignment of the text block. Defaults to
  /// [ExpressiveButtonAlignment.start] when an icon is provided and
  /// [ExpressiveButtonAlignment.center] otherwise.
  final ExpressiveButtonAlignment? alignment;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved primary foreground color.
  final Color? foregroundColor;

  /// Overrides the resolved secondary label color.
  final Color? secondaryColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the label text style.
  final TextStyle? labelStyle;

  /// Overrides the secondary label text style.
  final TextStyle? secondaryLabelStyle;

  /// Overrides the resting corner radius. Defaults to [ExpressiveShapes.full].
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

    final bg = backgroundColor ?? colors.container;
    final fg = foregroundColor ?? colors.content;
    final subFg = secondaryColor ?? colors.secondaryContent;
    final hasIcon = icon != null || iconData != null;
    final hasSubtitle = secondaryLabel != null && secondaryLabel!.isNotEmpty;
    final resolvedIconSize = iconSize ?? iconSizePreset.size;
    final effectiveAlignment =
        alignment ??
        (hasIcon
            ? ExpressiveButtonAlignment.start
            : ExpressiveButtonAlignment.center);
    final isCentered = effectiveAlignment == ExpressiveButtonAlignment.center;

    return ExpressiveInteractiveSurface(
      backgroundColor: bg,
      foregroundColor: fg,
      radius:
          radius ?? (selected ? tokens.shapes.large : ExpressiveShapes.full),
      pressedRadius: pressedRadius ?? tokens.shapes.medium,
      borderSide: borderSide ?? colors.border,
      onTap: onPressed,
      onLongPress: onLongPress,
      enabled: enabled,
      selected: selected,
      semanticLabel: semanticLabel ?? label,
      constraints: BoxConstraints(minHeight: height),
      padding: padding,
      hapticFeedback: hapticFeedback,
      child: Row(
        children: [
          if (hasIcon) ...[
            IconTheme.merge(
              data: IconThemeData(color: colors.accent, size: resolvedIconSize),
              child: icon ?? Icon(iconData),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: isCentered
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: hasSubtitle ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: isCentered ? TextAlign.center : TextAlign.start,
                  style: (labelStyle ?? tokens.typography.labelMedium).copyWith(
                    color: fg,
                  ),
                ),
                if (hasSubtitle)
                  Text(
                    secondaryLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: isCentered ? TextAlign.center : TextAlign.start,
                    style: (secondaryLabelStyle ?? tokens.typography.bodySmall)
                        .copyWith(color: subFg),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
