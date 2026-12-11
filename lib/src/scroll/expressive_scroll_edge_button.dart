import 'package:expressive_wear_os/src/buttons/expressive_edge_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A scroll-driven [ExpressiveEdgeButton] that starts small/hidden and expands
/// smoothly as the user approaches the bottom of [controller], matching native
/// Wear OS Material 3 Expressive lists.
class ExpressiveScrollEdgeButton extends StatefulWidget {
  /// Creates a scroll-revealed [ExpressiveEdgeButton].
  ///
  /// Place this widget pinned to the bottom of a [Stack] over a scrollable
  /// list whose bottom padding is at least `size.height + gap` (e.g. `56 dp`
  /// for [ExpressiveEdgeButtonSize.small], or `80–84 dp` for
  /// [ExpressiveEdgeButtonSize.large]). As the last item scrolls upward
  /// and opens space below it, the button grows linearly from `0` to `1.0`
  /// anchored at the bottom edge of the screen without overlapping list items.
  const new({
    required this.controller,
    this.label,
    this.icon,
    this.iconData,
    this.onPressed,
    this.onLongPress,
    this.revealDistance,
    this.variant = ExpressiveVariant.filled,
    this.role = ExpressiveColorRole.primary,
    this.size = ExpressiveEdgeButtonSize.small,
    this.direction = Axis.horizontal,
    this.width,
    this.enabled = true,
    this.backgroundColor,
    this.foregroundColor,
    this.borderSide,
    this.labelStyle,
    this.iconSize,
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
       ),
       assert(
         revealDistance == null || revealDistance > 0,
         'revealDistance must be positive.',
       );

  /// Scroll controller driving the reveal and scale expansion.
  final ScrollController controller;

  /// Distance in logical pixels before the end of the scroll where the button
  /// grows from `0` to `1.0`. Defaults to `size.height` so the button height
  /// matches the space opening below the last list item pixel-for-pixel.
  final double? revealDistance;

  /// Optional text label.
  final String? label;

  /// Optional custom icon widget.
  final Widget? icon;

  /// Optional icon data.
  final IconData? iconData;

  /// Called when the button is tapped.
  final VoidCallback? onPressed;

  /// Called when the button is long-pressed.
  final VoidCallback? onLongPress;

  /// Visual emphasis variant. Defaults to [ExpressiveVariant.filled].
  final ExpressiveVariant variant;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Target height preset once fully expanded.
  final ExpressiveEdgeButtonSize size;

  /// Layout direction for [label] and [icon]/[iconData].
  ///
  /// Defaults to [Axis.horizontal]. Use [Axis.vertical] for native Wear OS
  /// tall edge buttons with [label] centered above the icon.
  final Axis direction;

  /// Optional explicit width.
  final double? width;

  /// Whether the button is enabled.
  final bool enabled;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved content color.
  final Color? foregroundColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the label text style.
  final TextStyle? labelStyle;

  /// Size of the icon. Defaults to `18` when [direction] is [Axis.vertical]
  /// and `20` when [direction] is [Axis.horizontal].
  final double? iconSize;

  /// Optional accessibility label.
  final String? semanticLabel;

  /// Overrides [ExpressiveWearTheme.hapticFeedback].
  final bool? hapticFeedback;

  @override
  State<ExpressiveScrollEdgeButton> createState() =>
      _ExpressiveScrollEdgeButtonState();
}

class _ExpressiveScrollEdgeButtonState
    extends State<ExpressiveScrollEdgeButton> {
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_updateProgress);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateProgress());
  }

  @override
  void didUpdateWidget(covariant ExpressiveScrollEdgeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller.removeListener(_updateProgress);
      widget.controller.addListener(_updateProgress);
      _updateProgress();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateProgress);
    _progress.dispose();
    super.dispose();
  }

  void _updateProgress() {
    if (!mounted || !widget.controller.hasClients) return;
    final position = widget.controller.position;
    final double next;
    if (position.maxScrollExtent <= position.minScrollExtent) {
      next = 1.0;
    } else {
      final extentAfter = (position.maxScrollExtent - position.pixels).clamp(
        0.0,
        double.infinity,
      );
      final distance = widget.revealDistance ?? widget.size.height;
      next = (1.0 - (extentAfter / distance)).clamp(0.0, 1.0);
    }

    if ((next - _progress.value).abs() > 0.002) {
      _progress.value = next;
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedForeground =
        widget.foregroundColor ??
        ExpressiveColors.of(
          context,
          role: widget.role,
          variant: widget.variant,
          enabled: widget.enabled,
        ).content;

    return RepaintBoundary(
      child: ValueListenableBuilder<double>(
        valueListenable: _progress,
        builder: (context, progress, _) {
          if (progress <= 0.02) {
            return const SizedBox.shrink();
          }

          // Linear scale so the button's rendered height
          // (`size.height * scale`) matches the exact space opening beneath the
          // last list item.
          final scale = progress;
          // Hide label/icon while very small; fade it in as the button grows
          // while keeping the button container 100% opaque.
          final contentOpacity = ((scale - 0.45) / 0.30).clamp(0.0, 1.0);
          final isInteractive = progress > 0.3;

          final Widget? effectiveIcon;
          if (widget.icon == null) {
            effectiveIcon = null;
          } else if (contentOpacity >= 1.0) {
            effectiveIcon = widget.icon;
          } else {
            effectiveIcon = FadeTransition(
              opacity: AlwaysStoppedAnimation<double>(contentOpacity),
              child: widget.icon,
            );
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: IgnorePointer(
                ignoring: !isInteractive,
                child: Transform.scale(
                  scale: scale,
                  alignment: Alignment.bottomCenter,
                  child: ExpressiveEdgeButton(
                    label: widget.label,
                    icon: effectiveIcon,
                    iconData: widget.icon == null ? widget.iconData : null,
                    onPressed: widget.onPressed,
                    onLongPress: widget.onLongPress,
                    variant: widget.variant,
                    role: widget.role,
                    size: widget.size,
                    direction: widget.direction,
                    width: widget.width,
                    enabled: widget.enabled,
                    backgroundColor: widget.backgroundColor,
                    foregroundColor: resolvedForeground.withValues(
                      alpha: contentOpacity,
                    ),
                    borderSide: widget.borderSide,
                    labelStyle: widget.labelStyle,
                    iconSize: widget.iconSize,
                    semanticLabel: widget.semanticLabel,
                    hapticFeedback: widget.hapticFeedback,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
