import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Size presets for [ExpressiveIconButton] matching the official Wear OS
/// Material 3 Expressive Figma Design Kit (`Icon-Button` / `Icon-ToggleButton`).
enum ExpressiveIconButtonSize {
  /// Extra-small icon button (32 dp visual diameter, 48 dp touch target).
  extraSmall(32, 18),

  /// Small icon button (48 dp diameter, 24 dp icon).
  small(48, 24),

  /// Standard/Default icon button (52 dp diameter, 26 dp icon).
  standard(52, 26),

  /// Large icon button (60 dp diameter, 30 dp icon).
  large(60, 30),

  /// Extra-large icon button (72 dp diameter, 36 dp icon).
  extraLarge(72, 36);

  new(this.diameter, this.iconSize);

  /// Visual button diameter in logical pixels.
  final double diameter;

  /// Default icon size for this preset.
  final double iconSize;
}

/// Shape presets for [ExpressiveIconButton].
enum ExpressiveIconButtonShape {
  /// Fully rounded circle or stadium pill (adapts to aspect ratio).
  circle,

  /// Rounded square using `ExpressiveShapes.medium`.
  roundedSquare,

  /// Tall vertical stadium pill.
  verticalPill,
}

/// Icon-only expressive Wear OS button supporting circle, vertical pill, and
/// rounded-square shapes with spring shape-morphing on press and selection.
class ExpressiveIconButton extends StatelessWidget {
  /// Creates an expressive icon button.
  const new({
    this.icon,
    this.iconData,
    this.onPressed,
    this.onLongPress,
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.shape = ExpressiveIconButtonShape.circle,
    this.selected = false,
    this.enabled = true,
    this.size,
    this.sizePreset,
    this.iconSize,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    this.radius,
    this.pressedRadius,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         icon != null || iconData != null,
         'Provide either icon or iconData.',
       ),
       assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Custom icon widget.
  final Widget? icon;

  /// Icon data rendered at the center.
  final IconData? iconData;

  /// Called when tapped.
  final VoidCallback? onPressed;

  /// Called when long-pressed.
  final VoidCallback? onLongPress;

  /// Visual emphasis variant. Defaults to [ExpressiveVariant.tonal].
  final ExpressiveVariant variant;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Resting shape preset.
  final ExpressiveIconButtonShape shape;

  /// Whether the button is selected. When `true` and [radius] is omitted,
  /// circular/pill buttons morph to a rounded square for expressive emphasis.
  final bool selected;

  /// Whether the button is enabled.
  final bool enabled;

  /// Optional explicit diameter/size. When omitted, uses [sizePreset] if
  /// provided or adapts to parent constraints (e.g. inside
  /// `ExpressiveButtonGroup`).
  final double? size;

  /// Optional Figma size preset (`extraSmall`, `small`, `standard`, `large`,
  /// `extraLarge`). Ignored when [size] is explicitly set.
  final ExpressiveIconButtonSize? sizePreset;

  /// Size of [iconData]. Defaults to [sizePreset]'s icon size or `24`.
  final double? iconSize;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved icon color.
  final Color? foregroundColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the resting corner radius.
  final double? radius;

  /// Overrides the pressed corner radius.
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

    final defaultRadius = switch (shape) {
      ExpressiveIconButtonShape.circle =>
        selected ? tokens.shapes.medium : ExpressiveShapes.full,
      ExpressiveIconButtonShape.verticalPill =>
        selected ? tokens.shapes.medium : ExpressiveShapes.full,
      ExpressiveIconButtonShape.roundedSquare =>
        selected ? ExpressiveShapes.full : tokens.shapes.medium,
    };

    final defaultPressedRadius = defaultRadius == ExpressiveShapes.full
        ? tokens.shapes.medium
        : tokens.shapes.small;

    final resolvedDiameter = size ?? sizePreset?.diameter;
    final resolvedIconSize = iconSize ?? sizePreset?.iconSize ?? 24;
    final resolvedWidth = resolvedDiameter;
    final resolvedHeight =
        shape == ExpressiveIconButtonShape.verticalPill &&
            resolvedDiameter != null
        ? resolvedDiameter * 1.45
        : resolvedDiameter;

    return ExpressiveInteractiveSurface(
      backgroundColor: backgroundColor ?? colors.container,
      foregroundColor: foregroundColor ?? colors.content,
      radius: radius ?? defaultRadius,
      pressedRadius: pressedRadius ?? defaultPressedRadius,
      borderSide: borderSide ?? colors.border,
      onTap: onPressed,
      onLongPress: onLongPress,
      enabled: enabled,
      selected: selected,
      semanticLabel: semanticLabel,
      width: resolvedWidth,
      height: resolvedHeight,
      constraints: resolvedDiameter == null
          ? const BoxConstraints(minWidth: 44, minHeight: 44)
          : null,
      hapticFeedback: hapticFeedback,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: foregroundColor ?? colors.content,
            size: resolvedIconSize,
          ),
          child: icon ?? Icon(iconData),
        ),
      ),
    );
  }
}
