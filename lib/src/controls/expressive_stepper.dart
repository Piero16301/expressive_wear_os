import 'dart:async';

import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_rotary_input.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:expressive_wear_os/src/indicators/expressive_level_indicator.dart';
import 'package:expressive_wear_os/src/l10n/expressive_localizations_helper.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen Wear OS stepper (`Stepper` in the official Figma kit —
/// `Button Fill=Yes/No`, `Icon=Yes/No`, `Disabled=No/Yes`) with top increase
/// button, center content/icon, bottom decrease button, and optional curved
/// [ExpressiveLevelIndicator].
class ExpressiveStepper extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.child,
    this.min = 0,
    this.max = 100,
    this.step = 10,
    this.increaseIcon = HugeIcons.strokeRoundedAdd01,
    this.decreaseIcon = HugeIcons.strokeRoundedRemove01,
    this.buttonFilled = false,
    this.showLevelIndicator = true,
    this.enableRotary = true,
    this.invertRotary = false,
    this.rotaryStepThreshold = 28.0,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    this.backgroundColor,
    super.key,
  }) : assert(max > min, 'max must be greater than min');

  final double value;
  final ValueChanged<double>? onChanged;

  /// Center content (e.g. text value, icon, or chip).
  final Widget child;
  final double min;
  final double max;
  final double step;
  final List<List<dynamic>> increaseIcon;
  final List<List<dynamic>> decreaseIcon;

  /// When true, renders tonal pill fills behind the + and − buttons
  /// (`Button Fill=Yes` in Figma).
  final bool buttonFilled;

  /// Whether to render a matching [ExpressiveLevelIndicator] on the right edge.
  final bool showLevelIndicator;

  /// Whether the Wear OS rotary crown adjusts this stepper.
  final bool enableRotary;

  /// When true, reverses the rotary crown direction.
  final bool invertRotary;

  /// Rotary delta threshold in pixels per step.
  final double rotaryStepThreshold;
  final bool enabled;
  final ExpressiveColorRole role;
  final Color? backgroundColor;

  void _stepBy(BuildContext context, double delta, {bool fromRotary = false}) {
    if (!enabled || onChanged == null) return;
    final next = (value + delta).clamp(min, max);
    if (next != value) {
      if (fromRotary) {
        unawaited(ExpressiveRotaryInput.performHaptic(context));
      } else if (next > min && next < max) {
        unawaited(ExpressiveHaptics.segmentTick(context));
      } else {
        unawaited(ExpressiveHaptics.gestureEnd(context));
      }
      onChanged!(next);
    } else if (fromRotary) {
      unawaited(
        ExpressiveRotaryInput.performHaptic(
          context,
          type: ExpressiveRotaryHapticType.limit,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final l10n = resolveExpressiveLocalizations(context);
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: buttonFilled ? ExpressiveVariant.tonal : ExpressiveVariant.child,
      enabled: enabled,
    );
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);

    Widget buildButton({
      required List<List<dynamic>> icon,
      required bool active,
      required VoidCallback onTap,
      required String label,
    }) {
      return ExpressiveInteractiveSurface(
        backgroundColor: buttonFilled ? colors.container : Colors.transparent,
        foregroundColor: active
            ? colors.content
            : colors.content.withValues(alpha: 0.38),
        radius: ExpressiveShapes.full,
        pressedRadius: tokens.shapes.medium,
        onTap: active ? onTap : null,
        enabled: active,
        semanticLabel: label,
        width: 84,
        height: 44,
        child: Center(
          child: HugeIcon(
            icon: icon,
            size: 24,
            color: active
                ? colors.content
                : colors.content.withValues(alpha: 0.38),
          ),
        ),
      );
    }

    return ExpressiveRotaryListener(
      enabled: enabled && enableRotary,
      stepThreshold: rotaryStepThreshold,
      onStep: (dir) {
        final signedDir = invertRotary ? -dir : dir;
        _stepBy(context, signedDir * step, fromRotary: true);
      },
      child: ColoredBox(
        color: backgroundColor ?? Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: Column(
                children: [
                  buildButton(
                    icon: increaseIcon,
                    active: enabled && value < max,
                    onTap: () => _stepBy(context, step),
                    label: l10n.stepperIncrease,
                  ),
                  Expanded(child: Center(child: child)),
                  buildButton(
                    icon: decreaseIcon,
                    active: enabled && value > min,
                    onTap: () => _stepBy(context, -step),
                    label: l10n.stepperDecrease,
                  ),
                ],
              ),
            ),
            if (showLevelIndicator)
              ExpressiveLevelIndicator(
                value: fraction,
                enabled: enabled,
                role: role,
              ),
          ],
        ),
      ),
    );
  }
}
