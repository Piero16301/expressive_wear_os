import 'dart:async';

import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_rotary_input.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Wear OS Material 3 Expressive inline slider (`Slider` in the official Figma
/// kit — `172×52`, segmented 3–7 increments or continuous percentage, enabled
/// and disabled states).
class ExpressiveSlider extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.segments,
    this.step,
    this.decreaseIcon = HugeIcons.strokeRoundedRemove01,
    this.increaseIcon = HugeIcons.strokeRoundedAdd01,
    this.enableRotary = false,
    this.invertRotary = false,
    this.focusNode,
    this.rotaryStepThreshold = 28.0,
    this.enabled = true,
    this.height = 52,
    this.role = ExpressiveColorRole.primary,
    this.semanticLabel,
    super.key,
  }) : assert(max > min, 'max must be greater than min'),
       assert(
         segments == null || segments >= 2,
         'segments must be null or >= 2',
       );

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;

  /// When provided (e.g. `3`..`7`), renders discrete segments matching Figma
  /// `Increments=Three..Seven`. When null, renders a continuous percentage bar.
  final int? segments;

  /// Step delta applied by the − / + buttons. Defaults to `(max - min) / (segments ?? 10)`.
  final double? step;
  final List<List<dynamic>> decreaseIcon;
  final List<List<dynamic>> increaseIcon;

  /// Enables Wear OS rotary crown control for this slider. Defaults to `false`
  /// so inline sliders inside scrollable lists don't conflict with
  /// `ExpressiveScrollbar` unless explicitly enabled or focused via
  /// [focusNode].
  final bool enableRotary;

  /// When true, reverses the rotary crown direction.
  final bool invertRotary;

  /// Optional focus node gating rotary control when [enableRotary] is true.
  final FocusNode? focusNode;

  /// Rotary delta threshold in pixels per step.
  final double rotaryStepThreshold;
  final bool enabled;
  final double height;
  final ExpressiveColorRole role;
  final String? semanticLabel;

  double get _effectiveStep => step ?? (max - min) / (segments ?? 10);

  void _update(BuildContext context, double next, {bool fromRotary = false}) {
    if (!enabled || onChanged == null) return;
    final clamped = next.clamp(min, max);
    if (clamped != value) {
      if (fromRotary) {
        unawaited(ExpressiveRotaryInput.performHaptic(context));
      } else if (clamped > min && clamped < max) {
        unawaited(ExpressiveHaptics.segmentTick(context));
      } else {
        unawaited(ExpressiveHaptics.gestureEnd(context));
      }
      onChanged!(clamped);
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
    final scheme = Theme.of(context).colorScheme;
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: ExpressiveVariant.tonal,
      enabled: enabled,
    );
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final activeBarColor = enabled
        ? colors.accent
        : scheme.onSurface.withValues(alpha: 0.38);
    final inactiveBarColor = enabled
        ? scheme.surfaceContainerHigh
        : scheme.onSurface.withValues(alpha: 0.12);
    final buttonFg = enabled
        ? scheme.onSurface
        : scheme.onSurface.withValues(alpha: 0.38);

    return ExpressiveRotaryListener(
      enabled: enabled && enableRotary,
      focusNode: focusNode,
      stepThreshold: rotaryStepThreshold,
      onStep: (dir) {
        final signedDir = invertRotary ? -dir : dir;
        _update(context, value + signedDir * _effectiveStep, fromRotary: true);
      },
      child: Semantics(
        label: semanticLabel,
        value: '${(fraction * 100).round()}%',
        child: SizedBox(
          height: height,
          child: Material(
            color: colors.container,
            borderRadius: BorderRadius.circular(height / 2),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                _SliderStepButton(
                  icon: decreaseIcon,
                  color: buttonFg,
                  enabled: enabled && value > min,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(height / 2),
                  ),
                  onTap: () => _update(context, value - _effectiveStep),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      void handleHorizontal(double dx) {
                        if (!enabled || constraints.maxWidth <= 0) return;
                        final ratio = (dx / constraints.maxWidth).clamp(
                          0.0,
                          1.0,
                        );
                        var next = min + ratio * (max - min);
                        if (segments != null) {
                          final s = (max - min) / segments!;
                          next = min + (next - min) ~/ s * s;
                        }
                        _update(context, next);
                      }

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => handleHorizontal(d.localPosition.dx),
                        onHorizontalDragUpdate: (d) =>
                            handleHorizontal(d.localPosition.dx),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: RepaintBoundary(
                            child: CustomPaint(
                              size: Size(constraints.maxWidth, 16),
                              painter: _SliderTrackPainter(
                                fraction: fraction,
                                segments: segments,
                                activeColor: activeBarColor,
                                inactiveColor: inactiveBarColor,
                                dividerColor: colors.container,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                _SliderStepButton(
                  icon: increaseIcon,
                  color: buttonFg,
                  enabled: enabled && value < max,
                  borderRadius: BorderRadius.horizontal(
                    right: Radius.circular(height / 2),
                  ),
                  onTap: () => _update(context, value + _effectiveStep),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SliderStepButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.enabled,
    required this.borderRadius,
    required this.onTap,
  });

  final List<List<dynamic>> icon;
  final Color color;
  final bool enabled;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: borderRadius,
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 44,
        height: double.infinity,
        child: Center(
          child: HugeIcon(
            icon: icon,
            size: 20,
            color: enabled ? color : color.withValues(alpha: 0.38),
          ),
        ),
      ),
    );
  }
}

class _SliderTrackPainter extends CustomPainter {
  const new({
    required this.fraction,
    required this.segments,
    required this.activeColor,
    required this.inactiveColor,
    required this.dividerColor,
  });

  final double fraction;
  final int? segments;
  final Color activeColor;
  final Color inactiveColor;
  final Color dividerColor;

  @override
  void paint(Canvas canvas, Size size) {
    const h = 6.0;
    final top = (size.height - h) / 2;
    const r = Radius.circular(h / 2);

    final inactivePaint = Paint()..color = inactiveColor;
    final activePaint = Paint()..color = activeColor;

    if (segments == null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, top, size.width, h), r),
        inactivePaint,
      );
      final activeW = size.width * fraction;
      if (activeW > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0, top, activeW, h), r),
          activePaint,
        );
      }
      return;
    }

    const gap = 3.0;
    final count = segments!;
    final segW = (size.width - gap * (count - 1)) / count;
    if (segW <= 0) return;
    final filledCount = (fraction * count).round();

    for (var i = 0; i < count; i++) {
      final left = i * (segW + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(left, top, segW, h), r),
        i < filledCount ? activePaint : inactivePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SliderTrackPainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.segments != segments ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor;
  }
}
