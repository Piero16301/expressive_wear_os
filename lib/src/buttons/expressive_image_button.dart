import 'package:expressive_wear_os/src/buttons/expressive_icon_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Media button displaying a full-bleed [image] clipped to an expressive Wear
/// OS pill or rounded shape (`Button-ImageBackground` and
/// `Button-ImageBackground-Round` in Figma), with optional scrim, overlay
/// [label], [secondaryLabel], and icon.
class ExpressiveImageButton extends StatelessWidget {
  /// Creates an expressive image button.
  const new({
    required this.image,
    this.label,
    this.secondaryLabel,
    this.icon,
    this.iconData,
    this.onPressed,
    this.onLongPress,
    this.role = ExpressiveColorRole.primary,
    this.selected = false,
    this.enabled = true,
    this.sizePreset,
    this.width,
    this.height,
    this.radius,
    this.pressedRadius,
    this.fit = BoxFit.cover,
    this.showScrim,
    this.scrimColor,
    this.foregroundColor,
    this.secondaryColor,
    this.labelStyle,
    this.secondaryLabelStyle,
    this.iconSize = 20,
    this.borderSide,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Creates a circular `Button-ImageBackground-Round` using Figma's size
  /// presets (`small` 48, `standard` 52, `large` 60).
  const new round({
    required this.image,
    this.sizePreset = ExpressiveIconButtonSize.standard,
    this.icon,
    this.iconData,
    this.label,
    this.onPressed,
    this.onLongPress,
    this.role = ExpressiveColorRole.primary,
    this.selected = false,
    this.enabled = true,
    this.fit = BoxFit.cover,
    this.showScrim,
    this.scrimColor,
    this.foregroundColor,
    this.labelStyle,
    this.iconSize = 24,
    this.borderSide,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : secondaryLabel = null,
       secondaryColor = null,
       secondaryLabelStyle = null,
       width = null,
       height = null,
       radius = ExpressiveShapes.full,
       pressedRadius = null,
       assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Background image rendered inside the button.
  final ImageProvider image;

  /// Optional overlay label rendered over the image.
  final String? label;

  /// Optional secondary overlay label rendered beneath [label].
  final String? secondaryLabel;

  /// Optional custom overlay icon widget.
  final Widget? icon;

  /// Optional overlay icon data.
  final IconData? iconData;

  /// Called when tapped.
  final VoidCallback? onPressed;

  /// Called when long-pressed.
  final VoidCallback? onLongPress;

  /// Color role used for fallback container and splash tint.
  final ExpressiveColorRole role;

  /// Whether the button is selected.
  final bool selected;

  /// Whether the button is enabled.
  final bool enabled;

  /// Optional circular size preset (`small` 48, `standard` 52, `large` 60).
  final ExpressiveIconButtonSize? sizePreset;

  /// Optional explicit width.
  final double? width;

  /// Optional explicit height.
  final double? height;

  /// Overrides the resting corner radius. Defaults to [ExpressiveShapes.full].
  final double? radius;

  /// Overrides the pressed corner radius. Defaults to `shapes.medium`.
  final double? pressedRadius;

  /// How [image] is fitted inside the button bounds. Defaults to
  /// [BoxFit.cover].
  final BoxFit fit;

  /// Whether a dark gradient scrim is painted over [image]. Defaults to `true`
  /// when [label], [icon], or [iconData] is present, and `false` otherwise.
  final bool? showScrim;

  /// Overrides the scrim color. Defaults to [ColorScheme.scrim].
  final Color? scrimColor;

  /// Overrides the overlay text and icon color. Defaults to [Colors.white].
  final Color? foregroundColor;

  /// Overrides the secondary label color.
  final Color? secondaryColor;

  /// Overrides the overlay label text style.
  final TextStyle? labelStyle;

  /// Overrides the secondary label text style.
  final TextStyle? secondaryLabelStyle;

  /// Size of [iconData]. Defaults to `20`.
  final double iconSize;

  /// Optional outline border.
  final BorderSide? borderSide;

  /// Optional accessibility label.
  final String? semanticLabel;

  /// Overrides [ExpressiveWearTheme.hapticFeedback].
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: ExpressiveVariant.tonal,
      enabled: enabled,
      selected: selected,
    );

    final hasIcon = icon != null || iconData != null;
    final hasLabel = label != null && label!.isNotEmpty;
    final hasSecondary = secondaryLabel != null && secondaryLabel!.isNotEmpty;
    final hasOverlay = hasIcon || hasLabel || hasSecondary;
    final paintScrim = showScrim ?? hasOverlay;
    final effectiveScrim = scrimColor ?? scheme.scrim;
    final fg = foregroundColor ?? Colors.white;
    final subFg = secondaryColor ?? fg.withValues(alpha: 0.82);
    final resolvedWidth = width ?? sizePreset?.diameter;
    final resolvedHeight = height ?? sizePreset?.diameter;

    return ExpressiveInteractiveSurface(
      backgroundColor: colors.container,
      foregroundColor: fg,
      radius:
          radius ?? (selected ? tokens.shapes.medium : ExpressiveShapes.full),
      pressedRadius: pressedRadius ?? tokens.shapes.medium,
      borderSide: borderSide,
      onTap: onPressed,
      onLongPress: onLongPress,
      enabled: enabled,
      selected: selected,
      semanticLabel: semanticLabel ?? label,
      width: resolvedWidth,
      height: resolvedHeight,
      constraints: resolvedWidth == null && resolvedHeight == null
          ? const BoxConstraints(minWidth: 48, minHeight: 52)
          : null,
      hapticFeedback: hapticFeedback,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(image: image, fit: fit),
          if (paintScrim)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    effectiveScrim.withValues(alpha: 0.15),
                    effectiveScrim.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
          if (!enabled)
            ColoredBox(color: scheme.surface.withValues(alpha: 0.5)),
          if (hasOverlay)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (hasIcon)
                    IconTheme.merge(
                      data: IconThemeData(color: fg, size: iconSize),
                      child: icon ?? Icon(iconData),
                    ),
                  if (hasIcon && hasLabel) const SizedBox(height: 2),
                  if (hasLabel)
                    Text(
                      label!,
                      maxLines: hasSecondary ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: (labelStyle ?? tokens.typography.labelMedium)
                          .copyWith(color: fg),
                    ),
                  if (hasSecondary)
                    Text(
                      secondaryLabel!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style:
                          (secondaryLabelStyle ?? tokens.typography.bodySmall)
                              .copyWith(color: subFg),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
