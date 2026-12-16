import 'dart:async';

import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Action descriptor for [ExpressiveSwipeToReveal].
class ExpressiveSwipeToRevealAction {
  const new({
    required this.icon,
    required this.onPressed,
    this.label,
    this.role = ExpressiveColorRole.error,
    this.variant = ExpressiveVariant.filled,
  });

  final List<List<dynamic>> icon;
  final VoidCallback onPressed;

  /// Optional label shown during full-swipe (`Full swipe (icon + text)`).
  final String? label;
  final ExpressiveColorRole role;
  final ExpressiveVariant variant;
}

/// Wear OS Swipe-to-Reveal container (`STR-card` and `STR-button` in the
/// official Figma kit) supporting 1 or 2 revealed actions plus full-swipe
/// execution of the [primaryAction].
class ExpressiveSwipeToReveal extends StatefulWidget {
  const new({
    required this.child,
    required this.primaryAction,
    this.secondaryAction,
    this.enableFullSwipe = true,
    this.borderRadius = 26,
    this.actionWidth = 56,
    super.key,
  });

  /// The foreground card or button (`ExpressiveButton`,
  /// `ExpressiveTitleCard`, etc.).
  final Widget child;

  /// Primary swipe action (also triggered on full swipe when [enableFullSwipe]
  /// is true).
  final ExpressiveSwipeToRevealAction primaryAction;

  /// Optional secondary action revealed alongside [primaryAction].
  final ExpressiveSwipeToRevealAction? secondaryAction;

  /// Whether swiping past 65% of the width directly triggers [primaryAction].
  final bool enableFullSwipe;

  /// Corner radius for the revealed action pills.
  final double borderRadius;

  /// Width of each revealed action button.
  final double actionWidth;

  @override
  State<ExpressiveSwipeToReveal> createState() =>
      _ExpressiveSwipeToRevealState();
}

class _ExpressiveSwipeToRevealState extends State<ExpressiveSwipeToReveal>
    with SingleTickerProviderStateMixin {
  double _dragOffset = 0; // negative when swiped left
  bool _isDragging = false;
  bool _revealHapticFired = false;
  bool _fullSwipeHapticFired = false;

  double get _revealExtent {
    final count = widget.secondaryAction != null ? 2 : 1;
    return count * widget.actionWidth + (count * 6);
  }

  void _close() => setState(() {
    _dragOffset = 0;
    _revealHapticFired = false;
    _fullSwipeHapticFired = false;
  });

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 180.0;
        final fullSwipeThreshold = maxWidth * 0.62;
        final absOffset = _dragOffset.abs();
        final isFullSwipe =
            widget.enableFullSwipe && absOffset >= fullSwipeThreshold;

        return GestureDetector(
          onHorizontalDragStart: (_) => setState(() {
            _isDragging = true;
            if (_dragOffset == 0) {
              _revealHapticFired = false;
              _fullSwipeHapticFired = false;
            }
          }),
          onHorizontalDragUpdate: (details) {
            final next = _dragOffset + details.delta.dx;
            final limit = widget.enableFullSwipe
                ? maxWidth * 0.88
                : _revealExtent + 12;
            final clamped = next.clamp(-limit, 0.0);
            final nextAbs = clamped.abs();
            final crossedReveal = nextAbs > _revealExtent * 0.45;
            final crossedFullSwipe =
                widget.enableFullSwipe && nextAbs >= fullSwipeThreshold;

            if (crossedFullSwipe && !_fullSwipeHapticFired) {
              _fullSwipeHapticFired = true;
              _revealHapticFired = true;
              unawaited(ExpressiveHaptics.gestureThreshold(context));
            } else if (crossedReveal && !_revealHapticFired) {
              _revealHapticFired = true;
              unawaited(ExpressiveHaptics.gestureThreshold(context));
            } else if (!crossedReveal) {
              _revealHapticFired = false;
              _fullSwipeHapticFired = false;
            } else if (!crossedFullSwipe) {
              _fullSwipeHapticFired = false;
            }

            setState(() => _dragOffset = clamped);
          },
          onHorizontalDragEnd: (_) {
            setState(() => _isDragging = false);
            if (isFullSwipe) {
              if (!_fullSwipeHapticFired) {
                unawaited(ExpressiveHaptics.gestureThreshold(context));
              }
              widget.primaryAction.onPressed();
              _close();
            } else if (absOffset > _revealExtent * 0.45) {
              if (!_revealHapticFired) {
                unawaited(ExpressiveHaptics.gestureThreshold(context));
              }
              setState(() => _dragOffset = -_revealExtent);
            } else {
              _close();
            }
          },
          child: ClipRect(
            child: Stack(
              children: [
                if (absOffset > 12)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: AnimatedContainer(
                        duration: _isDragging
                            ? Duration.zero
                            : ExpressiveMotion.fastDuration,
                        width: absOffset.clamp(0.0, maxWidth),
                        padding: const EdgeInsets.only(left: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (widget.secondaryAction != null && !isFullSwipe)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: _buildActionButton(
                                    context,
                                    widget.secondaryAction!,
                                    showLabel: false,
                                    tokens: tokens,
                                  ),
                                ),
                              ),
                            Expanded(
                              child: _buildActionButton(
                                context,
                                widget.primaryAction,
                                showLabel:
                                    isFullSwipe &&
                                    widget.primaryAction.label != null,
                                tokens: tokens,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                AnimatedContainer(
                  duration: _isDragging
                      ? Duration.zero
                      : ExpressiveMotion.fastDuration,
                  curve: ExpressiveSpringCurve(tokens.motion.fastSpatial),
                  transform: Matrix4.translationValues(_dragOffset, 0, 0),
                  child: GestureDetector(
                    onTap: absOffset > 2 ? _close : null,
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    ExpressiveSwipeToRevealAction action, {
    required bool showLabel,
    required ExpressiveWearTheme tokens,
  }) {
    final colors = ExpressiveColors.of(
      context,
      role: action.role,
      variant: action.variant,
    );
    return Material(
      color: colors.container,
      borderRadius: BorderRadius.circular(widget.borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          action.onPressed();
          _close();
        },
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(icon: action.icon, color: colors.content, size: 22),
                  if (showLabel && action.label != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      action.label!,
                      maxLines: 1,
                      style: tokens.typography.labelMedium.copyWith(
                        color: colors.content,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
