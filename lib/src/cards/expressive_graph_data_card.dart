import 'package:expressive_wear_os/src/charts/expressive_arc_progress_indicator.dart';
import 'package:expressive_wear_os/src/foundation/expressive_breakpoints.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Wide pill-shaped Wear OS data card showing a prominent [value] and optional
/// [subtitle] on the left, paired with an [ExpressiveArcProgressIndicator] and
/// centered icon on the right (e.g. `"8,234"` / `"1,766 left"` + walking gauge).
class ExpressiveGraphDataCard extends StatelessWidget {
  /// Creates an expressive graph data card.
  const new({
    required this.value,
    required this.progress,
    this.subtitle,
    this.icon,
    this.iconData,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.tonal,
    this.selected = false,
    this.enabled = true,
    this.onTap,
    this.onLongPress,
    this.height,
    this.padding,
    this.gaugeSize,
    this.gaugeStrokeWidth = 6,
    this.backgroundColor,
    this.foregroundColor,
    this.subtitleColor,
    this.indicatorColor,
    this.trackColor,
    this.borderSide,
    this.valueStyle,
    this.subtitleStyle,
    this.radius,
    this.pressedRadius,
    this.animateProgress = true,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Primary metric value (e.g. `"8,234"`).
  final String value;

  /// Progress fraction in `[0.0, 1.0]` rendered by the arc gauge.
  final double progress;

  /// Optional secondary caption displayed below [value] (e.g. `"1,766 left"`).
  final String? subtitle;

  /// Optional custom widget centered inside the arc gauge.
  final Widget? icon;

  /// Optional icon centered inside the arc gauge.
  final IconData? iconData;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Visual emphasis variant. Defaults to [ExpressiveVariant.tonal].
  final ExpressiveVariant variant;

  /// Whether the card is selected.
  final bool selected;

  /// Whether the card is enabled when interactive.
  final bool enabled;

  /// Optional tap callback.
  final VoidCallback? onTap;

  /// Optional long-press callback.
  final VoidCallback? onLongPress;

  /// Optional fixed height.
  final double? height;

  /// Overrides inner padding.
  final EdgeInsetsGeometry? padding;

  /// Diameter of the progress arc. Defaults to `52` (small) or `62` (large).
  final double? gaugeSize;

  /// Stroke width of the progress arc. Defaults to `6`.
  final double gaugeStrokeWidth;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved primary value color.
  final Color? foregroundColor;

  /// Overrides the resolved subtitle color.
  final Color? subtitleColor;

  /// Overrides the active arc color.
  final Color? indicatorColor;

  /// Overrides the inactive arc track color.
  final Color? trackColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the value text style.
  final TextStyle? valueStyle;

  /// Overrides the subtitle text style.
  final TextStyle? subtitleStyle;

  /// Overrides the resting corner radius. Defaults to [ExpressiveShapes.full].
  final double? radius;

  /// Overrides the pressed corner radius. Defaults to `shapes.large`.
  final double? pressedRadius;

  /// Whether progress changes animate with a spring.
  final bool animateProgress;

  /// Optional accessibility label.
  final String? semanticLabel;

  /// Overrides [ExpressiveWearTheme.hapticFeedback].
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final isLarge = ExpressiveBreakpoints.isLarge(context);
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: variant,
      enabled: enabled,
      selected: selected,
    );

    final fg = foregroundColor ?? colors.content;
    final subFg = subtitleColor ?? colors.secondaryContent;
    final activeArc = indicatorColor ?? colors.accent;
    final effectiveGaugeSize = gaugeSize ?? (isLarge ? 62.0 : 52.0);

    return ExpressiveInteractiveSurface(
      backgroundColor: backgroundColor ?? colors.container,
      foregroundColor: fg,
      radius: radius ?? ExpressiveShapes.full,
      pressedRadius: pressedRadius ?? tokens.shapes.large,
      borderSide: borderSide ?? colors.border,
      onTap: onTap,
      onLongPress: onLongPress,
      enabled: enabled,
      selected: selected,
      isButton: onTap != null || onLongPress != null,
      semanticLabel:
          semanticLabel ??
          '$value${subtitle != null ? ', $subtitle' : ''}, '
              '${(progress.clamp(0.0, 1.0) * 100).round()}%',
      height: height,
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: isLarge ? 18 : 14,
            vertical: isLarge ? 12 : 10,
          ),
      hapticFeedback: hapticFeedback,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: (valueStyle ?? tokens.typography.displaySmall)
                        .copyWith(color: fg),
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (subtitleStyle ?? tokens.typography.bodyExtraSmall)
                        .copyWith(color: subFg),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          ExpressiveArcProgressIndicator(
            progress: progress,
            size: effectiveGaugeSize,
            strokeWidth: gaugeStrokeWidth,
            role: role,
            indicatorColor: activeArc,
            trackColor: trackColor ?? activeArc.withValues(alpha: 0.22),
            iconColor: activeArc,
            iconData: iconData,
            animate: animateProgress,
            child: icon,
          ),
        ],
      ),
    );
  }
}
