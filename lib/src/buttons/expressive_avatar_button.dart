import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Contact/profile button displaying either a photo [image] or monogram
/// [initials] (e.g. `"AB"`, `"CD"`) inside an expressive circle or pill.
class ExpressiveAvatarButton extends StatelessWidget {
  /// Creates an expressive avatar button.
  const new({
    this.image,
    this.initials,
    this.onPressed,
    this.onLongPress,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.tonal,
    this.selected = false,
    this.enabled = true,
    this.size,
    this.radius,
    this.pressedRadius,
    this.backgroundColor,
    this.foregroundColor,
    this.initialsStyle,
    this.borderSide,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         image != null || initials != null,
         'Provide at least image or initials.',
       );

  /// Optional avatar photo. When provided, it fills the button surface.
  final ImageProvider? image;

  /// Optional monogram initials (e.g. `"AB"`), displayed when [image] is null.
  final String? initials;

  /// Called when tapped.
  final VoidCallback? onPressed;

  /// Called when long-pressed.
  final VoidCallback? onLongPress;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Visual emphasis variant for the monogram surface.
  final ExpressiveVariant variant;

  /// Whether the avatar is selected.
  final bool selected;

  /// Whether the button is enabled.
  final bool enabled;

  /// Optional fixed diameter/size. When omitted, fills parent constraints.
  final double? size;

  /// Overrides the resting corner radius. Defaults to [ExpressiveShapes.full].
  final double? radius;

  /// Overrides the pressed corner radius. Defaults to `shapes.medium`.
  final double? pressedRadius;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved initials text color.
  final Color? foregroundColor;

  /// Overrides the initials text style.
  final TextStyle? initialsStyle;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// How [image] is inscribed into the avatar bounds. Defaults to
  /// [BoxFit.cover].
  final BoxFit fit;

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
      semanticLabel: semanticLabel ?? initials,
      width: size,
      height: size,
      constraints: size == null
          ? const BoxConstraints(minWidth: 44, minHeight: 44)
          : null,
      hapticFeedback: hapticFeedback,
      child: image != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                Image(image: image!, fit: fit),
                if (!enabled)
                  ColoredBox(
                    color: Theme.of(context).colorScheme.surface
                        .withValues(alpha: 0.5),
                  ),
              ],
            )
          : Center(
              child: Text(
                initials!,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: (initialsStyle ?? tokens.typography.titleMedium)
                    .copyWith(color: fg),
              ),
            ),
    );
  }
}
