import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_placeholder.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Non-interactive Wear OS avatar (`Avatars` page in the official Figma kit)
/// supporting image, icon, monogram/initial, and placeholder states.
class ExpressiveAvatar extends StatelessWidget {
  const new({
    this.image,
    this.icon,
    this.iconData,
    this.initials,
    this.isPlaceholder = false,
    this.size = 40,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.filledVariant,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    this.fit = BoxFit.cover,
    super.key,
  });

  /// Photo avatar (`Avatar-Image`).
  const new image({
    required ImageProvider this.image,
    this.size = 40,
    this.borderSide,
    this.fit = BoxFit.cover,
    super.key,
  }) : icon = null,
       iconData = null,
       initials = null,
       isPlaceholder = false,
       role = ExpressiveColorRole.primary,
       variant = ExpressiveVariant.filledVariant,
       backgroundColor = null,
       foregroundColor = null;

  /// Icon avatar (`Avatar-Icon`).
  const new icon({
    this.icon,
    this.iconData,
    this.size = 40,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.filledVariant,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    super.key,
  }) : image = null,
       initials = null,
       isPlaceholder = false,
       fit = BoxFit.cover;

  /// Monogram / initial avatar (`Avatar-Monogram` / `Avatar-Initial`).
  const new monogram({
    required String this.initials,
    this.size = 40,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.filledVariant,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    super.key,
  }) : image = null,
       icon = null,
       iconData = null,
       isPlaceholder = false,
       fit = BoxFit.cover;

  /// Skeleton placeholder avatar (`Avatar-Placeholder`).
  const new placeholder({
    this.size = 40,
    this.role = ExpressiveColorRole.primary,
    super.key,
  }) : image = null,
       icon = null,
       iconData = null,
       initials = null,
       isPlaceholder = true,
       variant = ExpressiveVariant.tonal,
       backgroundColor = null,
       foregroundColor = null,
       borderSide = null,
       fit = BoxFit.cover;

  final ImageProvider? image;
  final Widget? icon;
  final IconData? iconData;
  final String? initials;
  final bool isPlaceholder;
  final double size;
  final ExpressiveColorRole role;
  final ExpressiveVariant variant;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderSide? borderSide;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (isPlaceholder) {
      return ExpressivePlaceholder(
        width: size,
        height: size,
        radius: size / 2,
        role: role,
      );
    }

    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(context, role: role, variant: variant);
    final bg = backgroundColor ?? colors.container;
    final fg = foregroundColor ?? colors.content;

    Widget content;
    if (image != null) {
      content = Image(image: image!, fit: fit, width: size, height: size);
    } else if (icon != null || iconData != null) {
      content = Center(
        child: IconTheme.merge(
          data: IconThemeData(color: fg, size: size * 0.55),
          child: icon ?? Icon(iconData),
        ),
      );
    } else {
      content = Center(
        child: Text(
          initials ?? '',
          maxLines: 1,
          style: tokens.typography.titleSmall.copyWith(
            color: fg,
            fontSize: size * 0.38,
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: borderSide != null ? Border.fromBorderSide(borderSide!) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
