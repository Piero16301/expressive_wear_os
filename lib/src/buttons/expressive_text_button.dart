import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Size presets for [ExpressiveTextButton] matching the official Wear OS
/// Material 3 Expressive Figma Design Kit (`Text-Button` / `Text-ToggleButton`).
enum ExpressiveTextButtonSize {
  /// Small circular text button (48 dp).
  small(48),

  /// Default circular text button (52 dp).
  standard(52),

  /// Large circular text button (60 dp).
  large(60),

  /// Extra-large circular text button (72 dp).
  extraLarge(72);

  new(this.diameter);

  /// Target diameter in logical pixels.
  final double diameter;
}

/// Compact round or pill button displaying short text or numerals (e.g.
/// `"05"`, `"1:00"`, `"45"`, `"32m"`), with an optional leading icon or
/// caption.
class ExpressiveTextButton extends StatelessWidget {
  /// Creates an expressive text button.
  const new({
    required this.label,
    this.secondaryLabel,
    this.icon,
    this.iconData,
    this.onPressed,
    this.onLongPress,
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.selected = false,
    this.enabled = true,
    this.sizePreset,
    this.width,
    this.height,
    this.iconSize = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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

  /// Short primary text or numeral.
  final String label;

  /// Optional caption rendered below [label] (e.g. `"Min"`).
  final String? secondaryLabel;

  /// Optional custom leading/top widget.
  final Widget? icon;

  /// Optional icon rendered beside [label] (or above when [secondaryLabel] is
  /// also provided).
  final IconData? iconData;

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

  /// Optional Figma size preset (`small` 48, `standard` 52, `large` 60,
  /// `extraLarge` 72). Ignored when [width] or [height] are explicitly set.
  final ExpressiveTextButtonSize? sizePreset;

  /// Optional explicit width.
  final double? width;

  /// Optional explicit height.
  final double? height;

  /// Size of [iconData]. Defaults to `18`.
  final double iconSize;

  /// Inner padding of the button.
  final EdgeInsetsGeometry padding;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved text and icon color.
  final Color? foregroundColor;

  /// Overrides the resolved secondary caption color.
  final Color? secondaryColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the label text style.
  final TextStyle? labelStyle;

  /// Overrides the secondary caption style.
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

    final fg = foregroundColor ?? colors.content;
    final subFg = secondaryColor ?? colors.secondaryContent;
    final hasIcon = icon != null || iconData != null;
    final hasSub = secondaryLabel != null && secondaryLabel!.isNotEmpty;

    Widget content;
    if (hasIcon && !hasSub) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconTheme.merge(
            data: IconThemeData(color: fg, size: iconSize),
            child: icon ?? Icon(iconData),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (labelStyle ?? tokens.typography.labelMedium).copyWith(
                color: fg,
              ),
            ),
          ),
        ],
      );
    } else {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (hasIcon) ...[
            IconTheme.merge(
              data: IconThemeData(color: fg, size: iconSize),
              child: icon ?? Icon(iconData),
            ),
            const SizedBox(height: 2),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: (labelStyle ?? tokens.typography.titleMedium).copyWith(
              color: fg,
            ),
          ),
          if (hasSub)
            Text(
              secondaryLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: (secondaryLabelStyle ?? tokens.typography.bodyExtraSmall)
                  .copyWith(color: subFg),
            ),
        ],
      );
    }

    final resolvedWidth = width ?? sizePreset?.diameter;
    final resolvedHeight = height ?? sizePreset?.diameter;

    return ExpressiveInteractiveSurface(
      backgroundColor: backgroundColor ?? colors.container,
      foregroundColor: fg,
      radius:
          radius ?? (selected ? tokens.shapes.medium : ExpressiveShapes.full),
      pressedRadius: pressedRadius ?? tokens.shapes.medium,
      borderSide: borderSide ?? colors.border,
      onTap: onPressed,
      onLongPress: onLongPress,
      enabled: enabled,
      selected: selected,
      semanticLabel: semanticLabel ?? label,
      width: resolvedWidth,
      height: resolvedHeight,
      constraints: resolvedWidth == null && resolvedHeight == null
          ? const BoxConstraints(minWidth: 44, minHeight: 44)
          : null,
      padding: padding,
      hapticFeedback: hapticFeedback,
      child: Center(child: content),
    );
  }
}
