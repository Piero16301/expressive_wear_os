import 'dart:async';

import 'package:expressive_wear_os/src/buttons/expressive_icon_button.dart';
import 'package:expressive_wear_os/src/buttons/expressive_text_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Visual style presets for [ExpressiveIconToggleButton] and
/// [ExpressiveTextToggleButton] matching the official Wear OS Figma kit.
enum ExpressiveToggleButtonStyle {
  /// Primary accent when checked, surfaceContainer when unchecked.
  filled,

  /// Secondary container when checked, surfaceContainer when unchecked.
  secondary,

  /// Tonal container when checked, surfaceContainer when unchecked.
  tonal,
}

/// Interactive icon toggle button (`Icon-ToggleButton` in Figma) that morphs
/// smoothly between circular (unchecked) and rounded-square (18 dp, checked)
/// with spring physics.
class ExpressiveIconToggleButton extends StatelessWidget {
  const new({
    required this.checked,
    required this.onCheckedChange,
    this.icon,
    this.iconData,
    this.checkedIcon,
    this.checkedIconData,
    this.style = ExpressiveToggleButtonStyle.filled,
    this.sizePreset = ExpressiveIconButtonSize.standard,
    this.size,
    this.iconSize,
    this.enabled = true,
    this.morphOnCheck = true,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         icon != null || iconData != null,
         'Provide either icon or iconData.',
       );

  final bool checked;
  final ValueChanged<bool>? onCheckedChange;
  final Widget? icon;
  final IconData? iconData;
  final Widget? checkedIcon;
  final IconData? checkedIconData;
  final ExpressiveToggleButtonStyle style;
  final ExpressiveIconButtonSize sizePreset;
  final double? size;
  final double? iconSize;
  final bool enabled;
  final bool morphOnCheck;
  final String? semanticLabel;
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final role = switch (style) {
      ExpressiveToggleButtonStyle.filled => ExpressiveColorRole.primary,
      ExpressiveToggleButtonStyle.secondary => ExpressiveColorRole.secondary,
      ExpressiveToggleButtonStyle.tonal => ExpressiveColorRole.primary,
    };
    final variant = switch (style) {
      ExpressiveToggleButtonStyle.filled =>
        checked ? ExpressiveVariant.filled : ExpressiveVariant.tonal,
      ExpressiveToggleButtonStyle.secondary =>
        checked ? ExpressiveVariant.filledVariant : ExpressiveVariant.tonal,
      ExpressiveToggleButtonStyle.tonal =>
        checked ? ExpressiveVariant.filledVariant : ExpressiveVariant.tonal,
    };

    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: variant,
      enabled: enabled,
    );

    final diameter = size ?? sizePreset.diameter;
    final resolvedIconSize = iconSize ?? sizePreset.iconSize;
    final activeIcon = checked
        ? (checkedIcon ??
              (checkedIconData != null
                  ? Icon(checkedIconData)
                  : icon ?? Icon(iconData)))
        : (icon ?? Icon(iconData));

    return ExpressiveInteractiveSurface(
      backgroundColor: colors.container,
      foregroundColor: colors.content,
      radius: (checked && morphOnCheck)
          ? tokens.shapes.medium
          : ExpressiveShapes.full,
      pressedRadius: tokens.shapes.small,
      onTap: enabled && onCheckedChange != null
          ? () {
              final emitHaptic =
                  hapticFeedback ??
                  ExpressiveWearTheme.of(context).hapticFeedback;
              if (emitHaptic) {
                unawaited(ExpressiveHaptics.toggle(context, checked: !checked));
              }
              onCheckedChange!(!checked);
            }
          : null,
      enabled: enabled,
      selected: checked,
      semanticLabel: semanticLabel,
      width: diameter,
      height: diameter,
      hapticFeedback: false,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(color: colors.content, size: resolvedIconSize),
          child: activeIcon,
        ),
      ),
    );
  }
}

/// Interactive text toggle button (`Text-ToggleButton` in Figma) supporting
/// circular/standard radius morphing and optional fixed width.
class ExpressiveTextToggleButton extends StatelessWidget {
  const new({
    required this.label,
    required this.checked,
    required this.onCheckedChange,
    this.style = ExpressiveToggleButtonStyle.filled,
    this.sizePreset = ExpressiveTextButtonSize.standard,
    this.fixedWidth = true,
    this.width,
    this.height,
    this.enabled = true,
    this.morphOnCheck = true,
    this.labelStyle,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool>? onCheckedChange;
  final ExpressiveToggleButtonStyle style;
  final ExpressiveTextButtonSize sizePreset;
  final bool fixedWidth;
  final double? width;
  final double? height;
  final bool enabled;
  final bool morphOnCheck;
  final TextStyle? labelStyle;
  final String? semanticLabel;
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final role = style == ExpressiveToggleButtonStyle.secondary
        ? ExpressiveColorRole.secondary
        : ExpressiveColorRole.primary;
    final variant = switch (style) {
      ExpressiveToggleButtonStyle.filled =>
        checked ? ExpressiveVariant.filled : ExpressiveVariant.tonal,
      ExpressiveToggleButtonStyle.secondary =>
        checked ? ExpressiveVariant.filledVariant : ExpressiveVariant.tonal,
      ExpressiveToggleButtonStyle.tonal =>
        checked ? ExpressiveVariant.filledVariant : ExpressiveVariant.tonal,
    };

    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: variant,
      enabled: enabled,
    );

    final resolvedHeight = height ?? sizePreset.diameter;
    final resolvedWidth = width ?? (fixedWidth ? sizePreset.diameter : null);

    return ExpressiveInteractiveSurface(
      backgroundColor: colors.container,
      foregroundColor: colors.content,
      radius: (checked && morphOnCheck)
          ? tokens.shapes.medium
          : ExpressiveShapes.full,
      pressedRadius: tokens.shapes.small,
      onTap: enabled && onCheckedChange != null
          ? () {
              final emitHaptic =
                  hapticFeedback ??
                  ExpressiveWearTheme.of(context).hapticFeedback;
              if (emitHaptic) {
                unawaited(ExpressiveHaptics.toggle(context, checked: !checked));
              }
              onCheckedChange!(!checked);
            }
          : null,
      enabled: enabled,
      selected: checked,
      semanticLabel: semanticLabel ?? label,
      width: resolvedWidth,
      height: resolvedHeight,
      constraints: resolvedWidth == null
          ? BoxConstraints(minWidth: sizePreset.diameter)
          : null,
      padding: EdgeInsets.symmetric(horizontal: fixedWidth ? 6 : 14),
      hapticFeedback: false,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (labelStyle ?? tokens.typography.labelMedium).copyWith(
            color: colors.content,
          ),
        ),
      ),
    );
  }
}
