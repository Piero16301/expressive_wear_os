import 'dart:async';
import 'dart:math' as math;

import 'package:expressive_wear_os/src/buttons/expressive_icon_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_breakpoints.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_placeholder.dart';
import 'package:expressive_wear_os/src/foundation/expressive_rotary_input.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:expressive_wear_os/src/indicators/expressive_level_indicator.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Header section of [ExpressiveMediaPlayer] (`.Base / Media / Header` in
/// Figma) supporting title, artist, optional leading circular app badge icon,
/// and loading placeholder state.
class ExpressiveMediaHeader extends StatelessWidget {
  const new({
    required this.title,
    this.artist,
    this.icon,
    this.iconData,
    this.loading = false,
    this.ambientMode = false,
    this.textAlign = TextAlign.center,
    super.key,
  });

  final String title;
  final String? artist;
  final Widget? icon;
  final IconData? iconData;
  final bool loading;
  final bool ambientMode;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);

    if (loading) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressivePlaceholder(width: 110, height: 14, radius: 7),
          SizedBox(height: 6),
          ExpressivePlaceholder(width: 76, height: 11, radius: 6),
        ],
      );
    }

    final hasIcon = icon != null || iconData != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: textAlign == TextAlign.center
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            if (hasIcon) ...[
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(color: scheme.onPrimary, size: 12),
                    child: icon ?? Icon(iconData),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: textAlign,
                style: tokens.typography.titleMedium.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        if (artist != null && artist!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            artist!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
            style: tokens.typography.bodySmall.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Central Play/Pause control (`.Base / Media / Main Control` in Figma) that
/// smoothly morphs its sinusoidal wave amplitude between a soft **10-lobe
/// Scalloped** shape when playing and a **Circle** when paused, surrounded by
/// a matching scalloped progress ring (`ScallopProgress`) with clear spacing,
/// in both normal and Always-On Display ([ambientMode]).
class ExpressiveMediaPlayButton extends StatelessWidget {
  const new({
    required this.isPlaying,
    required this.onPressed,
    this.progress = 0,
    this.ambientMode = false,
    this.enabled = true,
    this.size,
    this.role = ExpressiveColorRole.primary,
    super.key,
  });

  final bool isPlaying;
  final VoidCallback? onPressed;
  final double progress;
  final bool ambientMode;
  final bool enabled;
  final double? size;
  final ExpressiveColorRole role;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final isLarge = ExpressiveBreakpoints.isLarge(context);
    final outerSize = size ?? (isLarge ? 84.0 : 72.0);
    final colors = ExpressiveColors.of(context, role: role, enabled: enabled);
    final springCurve = ExpressiveSpringCurve(tokens.motion.defaultSpatial);

    return TweenAnimationBuilder<double>(
      tween: Tween(end: isPlaying ? 1.0 : 0.0),
      duration: springCurve.duration,
      curve: springCurve,
      builder: (context, morph, _) {
        final clampedMorph = morph.clamp(0.0, 1.0);
        // Matches Figma Main Control: slightly wider when scalloped so the
        // visual area stays balanced against the 4 dp progress contour.
        final innerSize = ambientMode
            ? outerSize - 4
            : outerSize - (19.0 - 3.0 * clampedMorph);
        final shape = _ScallopMorphBorder(
          morph: clampedMorph,
          side: ambientMode
              ? BorderSide(color: scheme.primary, width: 1.5)
              : BorderSide.none,
        );

        return SizedBox(
          width: outerSize,
          height: outerSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (!ambientMode)
                RepaintBoundary(
                  child: CustomPaint(
                    size: Size.square(outerSize),
                    painter: _ScallopProgressRingPainter(
                      progress: progress.clamp(0.0, 1.0),
                      morph: clampedMorph,
                      activeColor: colors.container,
                      trackColor: scheme.onSurface.withValues(alpha: 0.24),
                    ),
                  ),
                ),
              SizedBox(
                width: innerSize,
                height: innerSize,
                child: Material(
                  animationDuration: Duration.zero,
                  color: ambientMode ? Colors.transparent : colors.container,
                  shape: shape,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: enabled && onPressed != null
                        ? () {
                            unawaited(
                              ExpressiveHaptics.toggle(
                                context,
                                checked: !isPlaying,
                              ),
                            );
                            onPressed!();
                          }
                        : null,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: HugeIcon(
                          icon: isPlaying
                              ? HugeIcons.strokeRoundedPause
                              : HugeIcons.strokeRoundedPlay,
                          key: ValueKey(isPlaying),
                          size: isLarge ? 32 : 26,
                          color: ambientMode ? scheme.primary : colors.content,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Builds a gentle, organic 10-lobe scalloped path whose wave amplitude
/// smoothly interpolates from a circle (`morph == 0`) to a soft scallop
/// (`morph == 1`).
Path _buildSoftScallopPath(
  Rect rect, {
  required double morph,
  required double maxWaveDepth,
}) {
  const lobes = 10;
  const steps = lobes * 20;
  final innerRatio = 1.0 - (maxWaveDepth * morph);
  final amp = (1.0 - innerRatio) / 2.0;
  final mid = (1.0 + innerRatio) / 2.0;
  final cx = rect.center.dx;
  final cy = rect.center.dy;
  final rx = rect.width / 2;
  final ry = rect.height / 2;
  // Subtle phase rotation while morphing so the curves glide organically.
  final phase = (1.0 - morph) * (math.pi / lobes);
  final path = Path();
  for (var i = 0; i <= steps; i++) {
    final theta = (2 * math.pi * i) / steps - math.pi / 2;
    final scale = mid + amp * math.cos(lobes * (theta + phase));
    final x = cx + rx * scale * math.cos(theta);
    final y = cy + ry * scale * math.sin(theta);
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  return path;
}

class _ScallopMorphBorder extends OutlinedBorder {
  const new({required this.morph, super.side});

  final double morph;

  @override
  _ScallopMorphBorder copyWith({BorderSide? side, double? morph}) {
    return _ScallopMorphBorder(
      morph: morph ?? this.morph,
      side: side ?? this.side,
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return _buildSoftScallopPath(
      rect.deflate(side.strokeInset),
      morph: morph,
      maxWaveDepth: 0.085,
    );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return _buildSoftScallopPath(rect, morph: morph, maxWaveDepth: 0.085);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final path = _buildSoftScallopPath(
      rect.deflate(side.strokeInset / 2),
      morph: morph,
      maxWaveDepth: 0.085,
    );
    canvas.drawPath(path, side.toPaint());
  }

  @override
  ShapeBorder scale(double t) =>
      _ScallopMorphBorder(morph: morph, side: side.scale(t));

  @override
  bool operator ==(Object other) {
    return other is _ScallopMorphBorder &&
        other.morph == morph &&
        other.side == side;
  }

  @override
  int get hashCode => Object.hash(morph, side);
}

class _ScallopProgressRingPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.morph,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final double morph;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 4.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final contour = _buildSoftScallopPath(
      rect,
      morph: morph,
      maxWaveDepth: 0.075,
    );
    final metrics = contour.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final totalLen = metric.length;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    if (progress <= 0) {
      canvas.drawPath(contour, trackPaint);
      return;
    }
    if (progress >= 1) {
      canvas.drawPath(contour, activePaint);
      return;
    }

    const gapPx = 8.0;
    final activeLen = (totalLen * progress).clamp(0.0, totalLen);
    canvas.drawPath(metric.extractPath(0, activeLen), activePaint);

    final trackStart = activeLen + gapPx;
    final trackEnd = totalLen - gapPx;
    if (trackEnd > trackStart) {
      canvas.drawPath(metric.extractPath(trackStart, trackEnd), trackPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScallopProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.morph != morph ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Complete Wear OS Media Player (`Media-Player` in the official Figma kit)
/// with optional album artwork background, header with app badge, filled/AOD
/// prev/next controls, scalloped Play/Pause + scalloped progress ring, footer
/// pills, optional left-edge volume [ExpressiveLevelIndicator], and
/// Always-On Display ([ambientMode]).
class ExpressiveMediaPlayer extends StatelessWidget {
  const new({
    required this.title,
    required this.isPlaying,
    required this.onPlayPause,
    this.artist,
    this.appIcon,
    this.appIconData,
    this.progress = 0,
    this.volume,
    this.onVolumeChanged,
    this.volumeStep = 0.08,
    this.enableRotaryVolume = true,
    this.invertRotaryVolume = false,
    this.rotaryStepThreshold = 24.0,
    this.albumArtwork,
    this.onPrevious,
    this.onNext,
    this.footerActions = const [],
    this.ambientMode = false,
    this.loading = false,
    this.enabled = true,
    this.role = ExpressiveColorRole.primary,
    super.key,
  });

  final String title;
  final String? artist;
  final Widget? appIcon;
  final IconData? appIconData;
  final bool isPlaying;
  final double progress;

  /// Optional volume level in `0.0..1.0` rendered as a left-edge
  /// [ExpressiveLevelIndicator] when not in [ambientMode].
  final double? volume;

  /// Called when the user adjusts [volume] via the Wear OS rotary crown (RSB).
  final ValueChanged<double>? onVolumeChanged;

  /// Volume delta per rotary step. Defaults to `0.08`.
  final double volumeStep;

  /// Whether the Wear OS rotary crown adjusts [volume] when [onVolumeChanged]
  /// is provided and [ambientMode] is false.
  final bool enableRotaryVolume;

  /// When true, reverses the rotary crown volume direction.
  final bool invertRotaryVolume;

  /// Rotary delta threshold in pixels per volume step.
  final double rotaryStepThreshold;
  final ImageProvider? albumArtwork;
  final VoidCallback? onPlayPause;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final List<Widget> footerActions;
  final bool ambientMode;
  final bool loading;
  final bool enabled;
  final ExpressiveColorRole role;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLarge = ExpressiveBreakpoints.isLarge(context);
    final sideBtnSize = isLarge ? 52.0 : 46.0;
    final dim = ExpressiveWearColorTokens.fromScheme(scheme);

    final canAdjustVolume =
        enabled &&
        !ambientMode &&
        enableRotaryVolume &&
        volume != null &&
        onVolumeChanged != null;

    return ExpressiveRotaryListener(
      enabled: canAdjustVolume,
      stepThreshold: rotaryStepThreshold,
      onStep: (dir) {
        final signedDir = invertRotaryVolume ? -dir : dir;
        final next = (volume! + signedDir * volumeStep).clamp(0.0, 1.0);
        if (next != volume) {
          unawaited(ExpressiveRotaryInput.performHaptic(context));
          onVolumeChanged!(next);
        } else {
          unawaited(
            ExpressiveRotaryInput.performHaptic(
              context,
              type: ExpressiveRotaryHapticType.limit,
            ),
          );
        }
      },
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (albumArtwork != null && !ambientMode) ...[
              Image(image: albumArtwork!, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.35),
                      Colors.black.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
            ],
            if (volume != null && !ambientMode)
              ExpressiveLevelIndicator(
                value: volume!,
                onLeftEdge: true,
                role: role,
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                10,
                isLarge ? 30 : 26,
                10,
                isLarge ? 20 : 16,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ExpressiveMediaHeader(
                      title: title,
                      artist: artist,
                      icon: appIcon,
                      iconData: appIconData,
                      loading: loading,
                      ambientMode: ambientMode,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ExpressiveIconButton(
                        icon: const HugeIcon(
                          icon: HugeIcons.strokeRoundedPrevious,
                        ),
                        size: sideBtnSize,
                        iconSize: 22,
                        variant: ambientMode
                            ? ExpressiveVariant.outlined
                            : ExpressiveVariant.filled,
                        backgroundColor: ambientMode
                            ? Colors.transparent
                            : dim.primaryDim,
                        foregroundColor: ambientMode
                            ? scheme.onSurface
                            : scheme.onPrimary,
                        borderSide: ambientMode
                            ? BorderSide(
                                color: scheme.primary.withValues(alpha: 0.65),
                              )
                            : null,
                        enabled: enabled && onPrevious != null,
                        hapticFeedback: true,
                        onPressed: onPrevious,
                      ),
                      ExpressiveMediaPlayButton(
                        isPlaying: isPlaying,
                        progress: progress,
                        ambientMode: ambientMode,
                        enabled: enabled,
                        role: role,
                        onPressed: onPlayPause,
                      ),
                      ExpressiveIconButton(
                        icon: const HugeIcon(icon: HugeIcons.strokeRoundedNext),
                        size: sideBtnSize,
                        iconSize: 22,
                        variant: ambientMode
                            ? ExpressiveVariant.outlined
                            : ExpressiveVariant.filled,
                        backgroundColor: ambientMode
                            ? Colors.transparent
                            : dim.primaryDim,
                        foregroundColor: ambientMode
                            ? scheme.onSurface
                            : scheme.onPrimary,
                        borderSide: ambientMode
                            ? BorderSide(
                                color: scheme.primary.withValues(alpha: 0.65),
                              )
                            : null,
                        enabled: enabled && onNext != null,
                        hapticFeedback: true,
                        onPressed: onNext,
                      ),
                    ],
                  ),
                  if (footerActions.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < footerActions.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          footerActions[i],
                        ],
                      ],
                    )
                  else
                    const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
