import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Placement of the icon inside [ExpressiveCompactButton].
enum ExpressiveCompactIconPosition {
  /// Icon before the label (default).
  leading,

  /// Icon after the label.
  trailing,
}

/// Compact 32 dp Wear OS button (`Button-Compact` in the official Figma kit)
/// with optional icon (leading, trailing, or icon-only) and label across all 5
/// Material 3 Expressive button styles.
class ExpressiveCompactButton extends StatelessWidget {
  const new({
    this.label,
    this.icon,
    this.iconData,
    this.iconPosition = ExpressiveCompactIconPosition.leading,
    this.onPressed,
    this.onLongPress,
    this.variant = ExpressiveVariant.tonal,
    this.role = ExpressiveColorRole.primary,
    this.enabled = true,
    this.height = 32,
    this.iconSize = 18,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    this.radius,
    this.selected = false,
    this.labelStyle,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         label != null || icon != null || iconData != null,
         'Provide at least label, icon, or iconData.',
       ),
       assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  final String? label;
  final Widget? icon;
  final IconData? iconData;
  final ExpressiveCompactIconPosition iconPosition;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final ExpressiveVariant variant;
  final ExpressiveColorRole role;
  final bool enabled;
  final double height;
  final double iconSize;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderSide? borderSide;
  final double? radius;
  final bool selected;
  final TextStyle? labelStyle;
  final String? semanticLabel;
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: variant,
      enabled: enabled,
    );

    final fg = foregroundColor ?? colors.content;
    final hasIcon = icon != null || iconData != null;
    final hasLabel = label != null && label!.isNotEmpty;

    final iconWidget = hasIcon
        ? IconTheme.merge(
            data: IconThemeData(color: colors.accent, size: iconSize),
            child: icon ?? Icon(iconData),
          )
        : null;

    final labelWidget = hasLabel
        ? Flexible(
            child: Text(
              label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (labelStyle ?? tokens.typography.labelSmall).copyWith(
                color: fg,
              ),
            ),
          )
        : null;

    final resolvedPadding =
        padding ??
        EdgeInsets.symmetric(horizontal: hasLabel ? 12 : 14, vertical: 4);

    return ExpressiveInteractiveSurface(
      backgroundColor: backgroundColor ?? colors.container,
      foregroundColor: fg,
      radius: radius ?? ExpressiveShapes.full,
      pressedRadius: tokens.shapes.small,
      borderSide: borderSide ?? colors.border,
      onTap: onPressed,
      onLongPress: onLongPress,
      enabled: enabled,
      selected: selected,
      semanticLabel: semanticLabel ?? label,
      constraints: BoxConstraints(
        minHeight: height,
        minWidth: hasLabel ? 64 : 52,
      ),
      height: height,
      padding: resolvedPadding,
      hapticFeedback: hapticFeedback,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (iconWidget != null &&
              iconPosition == ExpressiveCompactIconPosition.leading) ...[
            iconWidget,
            if (labelWidget != null) const SizedBox(width: 6),
          ],
          ?labelWidget,
          if (iconWidget != null &&
              iconPosition == ExpressiveCompactIconPosition.trailing) ...[
            if (labelWidget != null) const SizedBox(width: 6),
            iconWidget,
          ],
        ],
      ),
    );
  }
}
