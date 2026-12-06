import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Gallery layout styles for embedded card media matching the official Wear OS
/// Figma `Card` component (`Content type=Image / Gallery 1 / Gallery 2`).
enum ExpressiveCardGalleryLayout {
  /// Single full-width rounded image (`Content type=Image`).
  single,

  /// Two equal rounded thumbnails side by side (`Content type=Gallery 1`).
  twoColumns,

  /// One wide thumbnail + two smaller thumbnails (`Content type=Gallery 2`).
  mosaic,
}

/// Generic Material 3 Expressive Wear OS card supporting `tonal`, `outlined`,
/// and `backgroundImage` styles with arbitrary [child] content.
class ExpressiveCard extends StatelessWidget {
  const new({
    required this.child,
    this.backgroundImage,
    this.role = ExpressiveColorRole.primary,
    this.variant = ExpressiveVariant.tonal,
    this.enabled = true,
    this.onTap,
    this.onLongPress,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(12),
    this.backgroundColor,
    this.foregroundColor,
    this.scrimColor,
    this.borderSide,
    this.radius,
    this.pressedRadius,
    this.imageFit = BoxFit.cover,
    this.semanticLabel,
    this.hapticFeedback,
    super.key,
  });

  final Widget child;
  final ImageProvider? backgroundImage;
  final ExpressiveColorRole role;
  final ExpressiveVariant variant;
  final bool enabled;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? scrimColor;
  final BorderSide? borderSide;
  final double? radius;
  final double? pressedRadius;
  final BoxFit imageFit;
  final String? semanticLabel;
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
    final hasBg = backgroundImage != null;
    final fg = foregroundColor ?? (hasBg ? Colors.white : colors.content);
    final effectiveScrim = scrimColor ?? scheme.scrim;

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
      semanticLabel: semanticLabel,
      width: width,
      height: height,
      hapticFeedback: hapticFeedback,
      child: hasBg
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
                Padding(padding: padding, child: child),
              ],
            )
          : Padding(padding: padding, child: child),
    );
  }
}

/// Renders embedded image or gallery thumbnails inside Wear OS cards.
class ExpressiveCardMedia extends StatelessWidget {
  const new({
    required this.images,
    this.layout = ExpressiveCardGalleryLayout.single,
    this.height = 56,
    this.borderRadius = 12,
    this.spacing = 4,
    super.key,
  });

  final List<ImageProvider> images;
  final ExpressiveCardGalleryLayout layout;
  final double height;
  final double borderRadius;
  final double spacing;

  Widget _tile(ImageProvider image) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image(image: image, fit: BoxFit.cover),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    if (layout == ExpressiveCardGalleryLayout.single || images.length == 1) {
      return SizedBox(
        height: height,
        width: double.infinity,
        child: _tile(images.first),
      );
    }

    if (layout == ExpressiveCardGalleryLayout.twoColumns ||
        images.length == 2) {
      return SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _tile(images[0])),
            SizedBox(width: spacing),
            Expanded(child: _tile(images[1])),
          ],
        ),
      );
    }

    // Mosaic (Gallery 2): 1 primary left + 2 stacked right
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: _tile(images[0])),
          SizedBox(width: spacing),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _tile(images[1])),
                SizedBox(height: spacing),
                Expanded(child: _tile(images[2])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
