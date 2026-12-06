import 'package:expressive_wear_os/src/cards/expressive_card.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Layout variants for [ExpressiveTitleCard] matching Figma `Title Card 1`,
/// `Title Card 2`, and `Title Card 3`.
enum ExpressiveTitleCardLayout {
  /// Title Card 1: optional time on top, title, subtitle/body below.
  standard,

  /// Title Card 2: title + body, with timestamp anchored at the bottom.
  timeAtBottom,

  /// Title Card 3: title and timestamp inline on the first row, body below.
  inlineTime,
}

/// Content card highlighting a headline [title] and optional [icon]/[iconData]
/// (`Title Card + Icon`), [subtitle], [time], [backgroundImage], and embedded
/// [mediaImages] (`Image`, `Gallery 1`, `Gallery 2`).
class ExpressiveTitleCard extends StatelessWidget {
  /// Creates an expressive title card.
  const new({
    required this.title,
    this.subtitle,
    this.time,
    this.icon,
    this.iconData,
    this.layout = ExpressiveTitleCardLayout.standard,
    this.backgroundImage,
    this.mediaImages,
    this.galleryLayout = ExpressiveCardGalleryLayout.single,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.tonal,
    this.enabled = true,
    this.onTap,
    this.onLongPress,
    this.width,
    this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.backgroundColor,
    this.foregroundColor,
    this.subtitleColor,
    this.scrimColor,
    this.borderSide,
    this.titleStyle,
    this.subtitleStyle,
    this.timeStyle,
    this.titleMaxLines = 3,
    this.subtitleMaxLines = 2,
    this.textAlign,
    this.radius,
    this.pressedRadius,
    this.imageFit = BoxFit.cover,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         icon == null || iconData == null,
         'Provide either icon or iconData, not both.',
       );

  /// Main headline text.
  final String title;

  /// Optional source or secondary line below [title] (e.g. `"Nature News"`).
  final String? subtitle;

  /// Optional timestamp label (e.g. `"2m"` or `"Now"`).
  final String? time;

  /// Optional leading custom icon widget (`Title Card + Icon`).
  final Widget? icon;

  /// Optional leading icon data (`Title Card + Icon`).
  final IconData? iconData;

  /// Arrangement of [title], [subtitle], and [time].
  final ExpressiveTitleCardLayout layout;

  /// Optional background image with a dark gradient scrim for legibility.
  final ImageProvider? backgroundImage;

  /// Optional embedded images rendered below the text (`Image`, `Gallery 1`,
  /// `Gallery 2`).
  final List<ImageProvider>? mediaImages;

  /// Layout used when [mediaImages] is provided.
  final ExpressiveCardGalleryLayout galleryLayout;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Visual emphasis variant when [backgroundImage] is null.
  final ExpressiveVariant variant;

  /// Whether the card responds to touch when [onTap] or [onLongPress] is set.
  final bool enabled;

  /// Optional tap callback.
  final VoidCallback? onTap;

  /// Optional long-press callback.
  final VoidCallback? onLongPress;

  /// Optional fixed width.
  final double? width;

  /// Optional fixed height.
  final double? height;

  /// Inner padding around the text content.
  final EdgeInsetsGeometry padding;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved title text color.
  final Color? foregroundColor;

  /// Overrides the resolved subtitle color.
  final Color? subtitleColor;

  /// Overrides the scrim color painted over [backgroundImage].
  final Color? scrimColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the title text style.
  final TextStyle? titleStyle;

  /// Overrides the subtitle text style.
  final TextStyle? subtitleStyle;

  /// Overrides the timestamp text style.
  final TextStyle? timeStyle;

  /// Maximum lines for [title]. Defaults to `3`.
  final int titleMaxLines;

  /// Maximum lines for [subtitle]. Defaults to `1`.
  final int subtitleMaxLines;

  /// Text alignment. Defaults to [TextAlign.center] when [backgroundImage] is
  /// provided and [TextAlign.start] otherwise.
  final TextAlign? textAlign;

  /// Overrides the resting corner radius. Defaults to `shapes.large`.
  final double? radius;

  /// Overrides the pressed corner radius. Defaults to `shapes.medium`.
  final double? pressedRadius;

  /// How [backgroundImage] is fitted. Defaults to [BoxFit.cover].
  final BoxFit imageFit;

  /// Optional accessibility label.
  final String? semanticLabel;

  /// Overrides [ExpressiveWearTheme.hapticFeedback].
  final bool? hapticFeedback;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final colors = ExpressiveColors.of(
      context,
      role: role,
      variant: variant,
      enabled: enabled,
    );

    final hasImage = backgroundImage != null;
    final fg = foregroundColor ?? (hasImage ? Colors.white : colors.content);
    final subFg =
        subtitleColor ??
        (hasImage
            ? Colors.white.withValues(alpha: 0.82)
            : colors.secondaryContent);
    final effectiveAlign =
        textAlign ?? (hasImage ? TextAlign.center : TextAlign.start);
    final crossAxis = effectiveAlign == TextAlign.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final effectiveScrim = scrimColor ?? scheme.scrim;

    final hasIcon = icon != null || iconData != null;
    final hasTime = time != null && time!.isNotEmpty;
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final hasMedia = mediaImages != null && mediaImages!.isNotEmpty;

    final timeWidget = hasTime
        ? Text(
            time!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: effectiveAlign,
            style: (timeStyle ?? tokens.typography.bodySmall).copyWith(
              color: subFg,
            ),
          )
        : null;

    final titleWidget = Text(
      title,
      maxLines: titleMaxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: effectiveAlign,
      style: (titleStyle ?? tokens.typography.titleMedium).copyWith(color: fg),
    );

    final body = Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: crossAxis,
        children: [
          if (hasIcon) ...[
            Row(
              children: [
                IconTheme.merge(
                  data: IconThemeData(
                    color: hasImage ? fg : colors.accent,
                    size: 18,
                  ),
                  child: icon ?? Icon(iconData),
                ),
                const Spacer(),
                if (hasTime && layout == ExpressiveTitleCardLayout.standard)
                  timeWidget!,
              ],
            ),
            const SizedBox(height: 6),
          ] else if (hasTime &&
              layout == ExpressiveTitleCardLayout.standard) ...[
            timeWidget!,
            const SizedBox(height: 2),
          ],
          if (layout == ExpressiveTitleCardLayout.inlineTime && hasTime)
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: titleWidget),
                const SizedBox(width: 6),
                timeWidget!,
              ],
            )
          else
            titleWidget,
          if (hasSubtitle) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: subtitleMaxLines,
              overflow: TextOverflow.ellipsis,
              textAlign: effectiveAlign,
              style: (subtitleStyle ?? tokens.typography.bodySmall).copyWith(
                color: subFg,
              ),
            ),
          ],
          if (hasMedia) ...[
            const SizedBox(height: 8),
            ExpressiveCardMedia(images: mediaImages!, layout: galleryLayout),
          ],
          if (hasTime && layout == ExpressiveTitleCardLayout.timeAtBottom) ...[
            const SizedBox(height: 6),
            timeWidget!,
          ],
        ],
      ),
    );

    return ExpressiveInteractiveSurface(
      backgroundColor: backgroundColor ?? colors.container,
      foregroundColor: fg,
      radius: radius ?? tokens.shapes.large,
      pressedRadius: pressedRadius ?? tokens.shapes.medium,
      borderSide: borderSide ?? colors.border,
      onTap: onTap,
      onLongPress: onLongPress,
      enabled: enabled,
      isButton: onTap != null || onLongPress != null,
      semanticLabel: semanticLabel ?? title,
      width: width,
      height: height,
      hapticFeedback: hapticFeedback,
      child: hasImage
          ? Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: Image(image: backgroundImage!, fit: imageFit),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          effectiveScrim.withValues(alpha: 0.35),
                          effectiveScrim.withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(child: body),
              ],
            )
          : Center(child: body),
    );
  }
}

/// Structured notification or message card displaying an optional app icon,
/// [appName], [time], [title], and multi-line [body] text on a themed surface.
class ExpressiveAppCard extends StatelessWidget {
  /// Creates an expressive app card.
  const new({
    required this.title,
    this.body,
    this.appName,
    this.time,
    this.appIcon,
    this.appIconData,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.surface,
    this.enabled = true,
    this.onTap,
    this.onLongPress,
    this.width,
    this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.backgroundColor,
    this.foregroundColor,
    this.secondaryColor,
    this.iconColor,
    this.borderSide,
    this.appNameStyle,
    this.timeStyle,
    this.titleStyle,
    this.bodyStyle,
    this.bodyMaxLines = 3,
    this.radius,
    this.pressedRadius,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  }) : assert(
         appIcon == null || appIconData == null,
         'Provide either appIcon or appIconData, not both.',
       );

  /// Primary title or sender name.
  final String title;

  /// Optional message or description body.
  final String? body;

  /// Optional app or category label shown in the top row.
  final String? appName;

  /// Optional timestamp aligned to the trailing edge of the top row.
  final String? time;

  /// Optional custom leading app icon widget.
  final Widget? appIcon;

  /// Optional leading app icon data.
  final IconData? appIconData;

  /// Color role resolved from the ambient [ColorScheme].
  final ExpressiveColorRole role;

  /// Visual emphasis variant. Defaults to [ExpressiveVariant.surface].
  final ExpressiveVariant variant;

  /// Whether the card is enabled when interactive.
  final bool enabled;

  /// Optional tap callback.
  final VoidCallback? onTap;

  /// Optional long-press callback.
  final VoidCallback? onLongPress;

  /// Optional fixed width.
  final double? width;

  /// Optional fixed height.
  final double? height;

  /// Inner padding around the card content.
  final EdgeInsetsGeometry padding;

  /// Overrides the resolved container color.
  final Color? backgroundColor;

  /// Overrides the resolved primary text color.
  final Color? foregroundColor;

  /// Overrides the resolved secondary text color.
  final Color? secondaryColor;

  /// Overrides the resolved app icon color.
  final Color? iconColor;

  /// Overrides the resolved outline border.
  final BorderSide? borderSide;

  /// Overrides the app name text style.
  final TextStyle? appNameStyle;

  /// Overrides the timestamp text style.
  final TextStyle? timeStyle;

  /// Overrides the title text style.
  final TextStyle? titleStyle;

  /// Overrides the body text style.
  final TextStyle? bodyStyle;

  /// Maximum lines for [body]. Defaults to `3`.
  final int bodyMaxLines;

  /// Overrides the resting corner radius. Defaults to `shapes.large`.
  final double? radius;

  /// Overrides the pressed corner radius. Defaults to `shapes.medium`.
  final double? pressedRadius;

  /// Optional accessibility label.
  final String? semanticLabel;

  /// Overrides [ExpressiveWearTheme.hapticFeedback].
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
    final subFg = secondaryColor ?? colors.secondaryContent;
    final accent = iconColor ?? colors.accent;
    final hasIcon = appIcon != null || appIconData != null;
    final hasHeaderRow =
        hasIcon ||
        (appName != null && appName!.isNotEmpty) ||
        (time != null && time!.isNotEmpty);

    return ExpressiveInteractiveSurface(
      backgroundColor: backgroundColor ?? colors.container,
      foregroundColor: fg,
      radius: radius ?? tokens.shapes.large,
      pressedRadius: pressedRadius ?? tokens.shapes.medium,
      borderSide: borderSide ?? colors.border,
      onTap: onTap,
      onLongPress: onLongPress,
      enabled: enabled,
      isButton: onTap != null || onLongPress != null,
      semanticLabel: semanticLabel ?? title,
      width: width,
      height: height,
      padding: padding,
      hapticFeedback: hapticFeedback,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasHeaderRow) ...[
            Row(
              children: [
                if (hasIcon) ...[
                  IconTheme.merge(
                    data: IconThemeData(color: accent, size: 14),
                    child: appIcon ?? Icon(appIconData),
                  ),
                  const SizedBox(width: 6),
                ],
                if (appName != null && appName!.isNotEmpty)
                  Expanded(
                    child: Text(
                      appName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (appNameStyle ?? tokens.typography.bodyExtraSmall)
                          .copyWith(color: accent),
                    ),
                  )
                else
                  const Spacer(),
                if (time != null && time!.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Text(
                    time!,
                    maxLines: 1,
                    style: (timeStyle ?? tokens.typography.bodyExtraSmall)
                        .copyWith(color: subFg),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
          ],
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (titleStyle ?? tokens.typography.labelMedium).copyWith(
              color: fg,
            ),
          ),
          if (body != null && body!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              body!,
              maxLines: bodyMaxLines,
              overflow: TextOverflow.ellipsis,
              style: (bodyStyle ?? tokens.typography.bodyExtraSmall).copyWith(
                color: subFg,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
