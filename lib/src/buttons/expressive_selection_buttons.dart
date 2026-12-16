import 'dart:async';

import 'package:expressive_wear_os/src/buttons/expressive_selection_controls.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

class _SelectionButtonShell extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.control,
    required this.onToggle,
    this.secondaryLabel,
    this.icon,
    this.iconData,
    this.onSplitTap,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.height = 52,
    this.semanticLabel,
    this.hapticFeedback,
  });

  final String label;
  final String? secondaryLabel;
  final Widget? icon;
  final IconData? iconData;
  final bool selected;
  final Widget control;
  final VoidCallback? onToggle;
  final VoidCallback? onSplitTap;
  final bool enabled;
  final ExpressiveColorRole role;
  final double height;
  final String? semanticLabel;
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: selected
          ? ExpressiveVariant.filledVariant
          : ExpressiveVariant.tonal,
      enabled: enabled,
    );
    final hasIcon = icon != null || iconData != null;
    final hasSub = secondaryLabel != null && secondaryLabel!.isNotEmpty;
    final isSplit = onSplitTap != null;

    final labelSection = Row(
      children: [
        if (hasIcon) ...[
          IconTheme.merge(
            data: IconThemeData(color: colors.accent, size: 22),
            child: icon ?? Icon(iconData),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: hasSub ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: tokens.typography.labelMedium.copyWith(
                  color: colors.content,
                ),
              ),
              if (hasSub)
                Text(
                  secondaryLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.bodySmall.copyWith(
                    color: colors.secondaryContent,
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    if (!isSplit) {
      return ExpressiveInteractiveSurface(
        backgroundColor: colors.container,
        foregroundColor: colors.content,
        radius: tokens.shapes.large,
        pressedRadius: tokens.shapes.medium,
        onTap: onToggle,
        enabled: enabled,
        selected: selected,
        semanticLabel: semanticLabel ?? label,
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        hapticFeedback: hapticFeedback,
        child: Row(
          children: [
            Expanded(child: labelSection),
            const SizedBox(width: 8),
            control,
          ],
        ),
      );
    }

    // Split two-tap-target layout matching Figma `Split (2 tap targets)=Yes`
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.shapes.large),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ExpressiveInteractiveSurface(
                backgroundColor: colors.container,
                foregroundColor: colors.content,
                radius: 0,
                onTap: onSplitTap,
                enabled: enabled,
                semanticLabel: semanticLabel ?? label,
                constraints: BoxConstraints(minHeight: height),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                hapticFeedback: hapticFeedback,
                child: labelSection,
              ),
            ),
            Container(width: 2, color: scheme.surface),
            ExpressiveInteractiveSurface(
              backgroundColor: colors.container,
              foregroundColor: colors.content,
              radius: 0,
              onTap: onToggle,
              enabled: enabled,
              selected: selected,
              constraints: BoxConstraints(minHeight: height, minWidth: 52),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              hapticFeedback: hapticFeedback,
              child: Center(child: control),
            ),
          ],
        ),
      ),
    );
  }
}

abstract class _ToggleSelectionButton extends StatelessWidget {
  const new({
    required this.label,
    required this.checked,
    required this.onCheckedChange,
    this.secondaryLabel,
    this.icon,
    this.iconData,
    this.onSplitTap,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.height = 52,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  });

  final String label;
  final String? secondaryLabel;
  final Widget? icon;
  final IconData? iconData;
  final bool checked;
  final ValueChanged<bool>? onCheckedChange;
  final VoidCallback? onSplitTap;
  final bool enabled;
  final ExpressiveColorRole role;
  final double height;
  final String? semanticLabel;
  final bool? hapticFeedback;

  Widget _buildControl();

  @override
  Widget build(BuildContext context) {
    return _SelectionButtonShell(
      label: label,
      secondaryLabel: secondaryLabel,
      icon: icon,
      iconData: iconData,
      selected: checked,
      onToggle: enabled && onCheckedChange != null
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
      onSplitTap: onSplitTap,
      enabled: enabled,
      role: role,
      height: height,
      semanticLabel: semanticLabel,
      hapticFeedback: false,
      control: _buildControl(),
    );
  }
}

/// Wear OS toggle button with a trailing [ExpressiveSwitch]
/// (`Toggle+Selection-Buttons` — `Type=Switch` in Figma).
///
/// Provide [onSplitTap] to enable the official 2-tap-target split layout.
class ExpressiveSwitchButton extends _ToggleSelectionButton {
  const new({
    required super.label,
    required super.checked,
    required super.onCheckedChange,
    super.secondaryLabel,
    super.icon,
    super.iconData,
    super.onSplitTap,
    super.enabled,
    super.role,
    super.height,
    super.semanticLabel,
    super.hapticFeedback,
    super.key,
  });

  @override
  Widget _buildControl() =>
      ExpressiveSwitch(checked: checked, enabled: enabled);
}

/// Wear OS selection button with a trailing [ExpressiveCheckbox]
/// (`Toggle+Selection-Buttons` — `Type=Checkbox` in Figma).
class ExpressiveCheckboxButton extends _ToggleSelectionButton {
  const new({
    required super.label,
    required super.checked,
    required super.onCheckedChange,
    super.secondaryLabel,
    super.icon,
    super.iconData,
    super.onSplitTap,
    super.enabled,
    super.role,
    super.height,
    super.semanticLabel,
    super.hapticFeedback,
    super.key,
  });

  @override
  Widget _buildControl() =>
      ExpressiveCheckbox(checked: checked, enabled: enabled);
}

/// Wear OS selection button with a trailing [ExpressiveRadio]
/// (`Toggle+Selection-Buttons` — `Type=Radio` in Figma).
class ExpressiveRadioButton extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.secondaryLabel,
    this.icon,
    this.iconData,
    this.onSplitTap,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.height = 52,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  });

  final String label;
  final String? secondaryLabel;
  final Widget? icon;
  final IconData? iconData;
  final bool selected;
  final VoidCallback? onSelected;
  final VoidCallback? onSplitTap;
  final bool enabled;
  final ExpressiveColorRole role;
  final double height;
  final String? semanticLabel;
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    return _SelectionButtonShell(
      label: label,
      secondaryLabel: secondaryLabel,
      icon: icon,
      iconData: iconData,
      selected: selected,
      onToggle: enabled
          ? () {
              final emitHaptic =
                  hapticFeedback ??
                  ExpressiveWearTheme.of(context).hapticFeedback;
              if (!selected && emitHaptic) {
                unawaited(ExpressiveHaptics.contextClick(context));
              }
              onSelected?.call();
            }
          : null,
      onSplitTap: onSplitTap,
      enabled: enabled,
      role: role,
      height: height,
      semanticLabel: semanticLabel,
      hapticFeedback: false,
      control: ExpressiveRadio(selected: selected, enabled: enabled),
    );
  }
}
