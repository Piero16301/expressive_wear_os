import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 Expressive Wear OS toggle switch (`Base / SelectionControl / Switch`).
class ExpressiveSwitch extends StatelessWidget {
  const new({
    required this.checked,
    this.onCheckedChange,
    this.enabled = true,
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.activeThumbColor,
    this.inactiveThumbColor,
    super.key,
  });

  final bool checked;
  final ValueChanged<bool>? onCheckedChange;
  final bool enabled;
  final Color? activeTrackColor;
  final Color? inactiveTrackColor;
  final Color? activeThumbColor;
  final Color? inactiveThumbColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = ExpressiveWearTheme.of(context).motion;

    final trackColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.12)
        : checked
        ? (activeTrackColor ?? scheme.primary)
        : (inactiveTrackColor ?? scheme.surfaceContainerHighest);

    final thumbColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : checked
        ? (activeThumbColor ?? scheme.onPrimary)
        : (inactiveThumbColor ?? scheme.outline);

    final borderColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.20)
        : checked
        ? Colors.transparent
        : scheme.outline;

    final control = AnimatedContainer(
      duration: ExpressiveMotion.fastDuration,
      curve: ExpressiveSpringCurve(motion.fastSpatial),
      width: 34,
      height: 20,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: checked ? 0 : 1.5),
      ),
      child: AnimatedAlign(
        duration: ExpressiveMotion.fastDuration,
        curve: ExpressiveSpringCurve(motion.fastSpatial),
        alignment: checked ? Alignment.centerRight : Alignment.centerLeft,
        child: AnimatedContainer(
          duration: ExpressiveMotion.fastDuration,
          width: checked ? 14 : 11,
          height: checked ? 14 : 11,
          decoration: BoxDecoration(color: thumbColor, shape: BoxShape.circle),
          child: checked
              ? HugeIcon(
                  icon: HugeIcons.strokeRoundedTick01,
                  size: 10,
                  color: enabled ? trackColor : scheme.surface,
                )
              : null,
        ),
      ),
    );

    if (onCheckedChange == null) return control;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => onCheckedChange!(!checked) : null,
      child: Padding(padding: const EdgeInsets.all(4), child: control),
    );
  }
}

/// Material 3 Expressive Wear OS checkbox (`Base / SelectionControl / Checkbox`).
class ExpressiveCheckbox extends StatelessWidget {
  const new({
    required this.checked,
    this.onCheckedChange,
    this.enabled = true,
    this.activeColor,
    this.checkColor,
    super.key,
  });

  final bool checked;
  final ValueChanged<bool>? onCheckedChange;
  final bool enabled;
  final Color? activeColor;
  final Color? checkColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = ExpressiveWearTheme.of(context).motion;

    final fillColor = !enabled
        ? (checked
              ? scheme.onSurface.withValues(alpha: 0.38)
              : Colors.transparent)
        : checked
        ? (activeColor ?? scheme.primary)
        : Colors.transparent;

    final borderColor = !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : checked
        ? fillColor
        : scheme.onSurfaceVariant;

    final control = AnimatedContainer(
      duration: ExpressiveMotion.fastDuration,
      curve: ExpressiveSpringCurve(motion.fastSpatial),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: borderColor, width: 1.8),
      ),
      child: AnimatedScale(
        scale: checked ? 1 : 0,
        duration: ExpressiveMotion.fastDuration,
        curve: ExpressiveSpringCurve(motion.fastSpatial),
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedTick01,
          size: 14,
          color: !enabled ? scheme.surface : (checkColor ?? scheme.onPrimary),
        ),
      ),
    );

    if (onCheckedChange == null) return control;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => onCheckedChange!(!checked) : null,
      child: Padding(padding: const EdgeInsets.all(4), child: control),
    );
  }
}

/// Material 3 Expressive Wear OS radio indicator (`Base / SelectionControl / Radio`).
class ExpressiveRadio extends StatelessWidget {
  const new({
    required this.selected,
    this.onSelected,
    this.enabled = true,
    this.activeColor,
    super.key,
  });

  final bool selected;
  final VoidCallback? onSelected;
  final bool enabled;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final motion = ExpressiveWearTheme.of(context).motion;

    final color = !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : selected
        ? (activeColor ?? scheme.primary)
        : scheme.onSurfaceVariant;

    final control = AnimatedContainer(
      duration: ExpressiveMotion.fastDuration,
      curve: ExpressiveSpringCurve(motion.fastSpatial),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: Center(
        child: AnimatedScale(
          scale: selected ? 1 : 0,
          duration: ExpressiveMotion.fastDuration,
          curve: ExpressiveSpringCurve(motion.fastSpatial),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );

    if (onSelected == null) return control;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onSelected : null,
      child: Padding(padding: const EdgeInsets.all(4), child: control),
    );
  }
}
