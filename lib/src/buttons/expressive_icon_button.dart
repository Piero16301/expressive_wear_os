import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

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
    this.iconSize = 24,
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

  /// Optional explicit diameter/size. When omitted, adapts to parent
  /// constraints (e.g. inside `ExpressiveButtonGroup`).
  final double? size;

  /// Size of [iconData]. Defaults to `24`.
  final double iconSize;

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

    final resolvedWidth = size;
    final resolvedHeight =
        shape == ExpressiveIconButtonShape.verticalPill && size != null
        ? size! * 1.45
        : size;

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
      constraints: size == null
          ? const BoxConstraints(minWidth: 44, minHeight: 44)
          : null,
      hapticFeedback: hapticFeedback,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: foregroundColor ?? colors.content,
            size: iconSize,
          ),
          child: icon ?? Icon(iconData),
        ),
      ),
    );
  }
}
