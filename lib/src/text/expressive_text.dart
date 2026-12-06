import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Placement of [ExpressiveListHeader] matching Figma `Type=Page-Top / Page-Mid`.
enum ExpressiveListHeaderPlacement {
  /// Top of a scrollable screen (extra top breathing room below TimeText).
  pageTop,

  /// Section divider mid-list.
  pageMid,
}

/// Section header for Wear OS lists (`Text-ListHeader` in the official Figma
/// kit).
class ExpressiveListHeader extends StatelessWidget {
  const new({
    required this.text,
    this.placement = ExpressiveListHeaderPlacement.pageTop,
    this.textAlign = TextAlign.center,
    this.color,
    this.style,
    this.maxLines = 2,
    this.padding,
    super.key,
  });

  final String text;
  final ExpressiveListHeaderPlacement placement;
  final TextAlign textAlign;
  final Color? color;
  final TextStyle? style;
  final int maxLines;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final defaultPadding = placement == ExpressiveListHeaderPlacement.pageTop
        ? const EdgeInsets.fromLTRB(16, 16, 16, 10)
        : const EdgeInsets.fromLTRB(16, 14, 16, 8);

    return Padding(
      padding: padding ?? defaultPadding,
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: (style ?? tokens.typography.titleMedium).copyWith(
            color: color ?? scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Sub-header for Wear OS lists with optional leading icon
/// (`Text-ListHeader-Sub` in the official Figma kit).
class ExpressiveListSubHeader extends StatelessWidget {
  const new({
    required this.text,
    this.icon,
    this.iconData,
    this.textAlign = TextAlign.start,
    this.color,
    this.iconColor,
    this.style,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 6),
    super.key,
  }) : assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  final String text;
  final Widget? icon;
  final IconData? iconData;
  final TextAlign textAlign;
  final Color? color;
  final Color? iconColor;
  final TextStyle? style;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final fg = color ?? scheme.onSurfaceVariant;
    final hasIcon = icon != null || iconData != null;

    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: textAlign == TextAlign.center
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          if (hasIcon) ...[
            IconTheme.merge(
              data: IconThemeData(color: iconColor ?? fg, size: 16),
              child: icon ?? Icon(iconData),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: (style ?? tokens.typography.titleSmall).copyWith(
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Standard Wear OS body paragraph text (`Text-Body` in Figma).
class ExpressiveBodyText extends StatelessWidget {
  const new(
    this.text, {
    this.textAlign = TextAlign.start,
    this.color,
    this.style,
    this.maxLines,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    super.key,
  });

  final String text;
  final TextAlign textAlign;
  final Color? color;
  final TextStyle? style;
  final int? maxLines;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    return Padding(
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null,
          textAlign: textAlign,
          style: (style ?? tokens.typography.bodyMedium).copyWith(
            color: color ?? scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Secondary caption text (`Text-Caption` in Figma).
class ExpressiveCaptionText extends StatelessWidget {
  const new(
    this.text, {
    this.textAlign = TextAlign.start,
    this.color,
    this.style,
    this.maxLines,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    super.key,
  });

  final String text;
  final TextAlign textAlign;
  final Color? color;
  final TextStyle? style;
  final int? maxLines;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    return Padding(
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        child: Text(
          text,
          maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null,
          textAlign: textAlign,
          style: (style ?? tokens.typography.bodySmall).copyWith(
            color: color ?? scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
