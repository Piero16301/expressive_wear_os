import 'dart:async';
import 'dart:math' as math;

import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:expressive_wear_os/src/l10n/expressive_localizations_helper.dart';
import 'package:expressive_wear_os/src/text/expressive_time_text.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Confirmation overlay presets matching the official Wear OS Figma
/// `Confirmation-Overlay` component (`Type=Success / Failed / Generic / Latency / Long text`).
enum ExpressiveConfirmationType {
  /// Positive checkmark confirmation.
  success,

  /// Error / failure confirmation.
  failed,

  /// Custom generic icon + optional curved text.
  generic,

  /// Waiting / latency confirmation with animated ring.
  latency,

  /// Multi-line centered confirmation message (`Type=Long text`).
  longText,
}

/// Full-screen Wear OS confirmation overlay (`Confirmation-Overlay` in Figma).
class ExpressiveConfirmationOverlay extends StatefulWidget {
  const new({
    this.type = ExpressiveConfirmationType.success,
    this.text,
    this.icon,
    this.iconData,
    this.autoDismissDuration = const Duration(seconds: 2),
    this.onDismissed,
    this.backgroundColor,
    this.accentColor,
    this.foregroundColor,
    super.key,
  });

  final ExpressiveConfirmationType type;
  final String? text;
  final Widget? icon;
  final IconData? iconData;

  /// Automatically calls [onDismissed] after this duration when non-null.
  final Duration? autoDismissDuration;
  final VoidCallback? onDismissed;
  final Color? backgroundColor;
  final Color? accentColor;
  final Color? foregroundColor;

  @override
  State<ExpressiveConfirmationOverlay> createState() =>
      _ExpressiveConfirmationOverlayState();
}

class _ExpressiveConfirmationOverlayState
    extends State<ExpressiveConfirmationOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _spinController;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: ExpressiveMotion.defaultDuration,
    )..forward();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.type == ExpressiveConfirmationType.latency) {
      _spinController.repeat();
    }
    if (widget.autoDismissDuration != null && widget.onDismissed != null) {
      _dismissTimer = Timer(widget.autoDismissDuration!, () {
        if (mounted) widget.onDismissed?.call();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (widget.type) {
        case ExpressiveConfirmationType.failed:
          unawaited(ExpressiveHaptics.reject(context));
        case ExpressiveConfirmationType.latency:
          unawaited(ExpressiveHaptics.tap(context));
        case ExpressiveConfirmationType.success:
        case ExpressiveConfirmationType.generic:
        case ExpressiveConfirmationType.longText:
          unawaited(ExpressiveHaptics.confirm(context));
      }
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _enterController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  List<List<dynamic>> get _defaultIcon => switch (widget.type) {
    ExpressiveConfirmationType.success => HugeIcons.strokeRoundedTick01,
    ExpressiveConfirmationType.failed => HugeIcons.strokeRoundedCancel01,
    ExpressiveConfirmationType.generic => HugeIcons.strokeRoundedTick02,
    ExpressiveConfirmationType.latency => HugeIcons.strokeRoundedHourglass,
    ExpressiveConfirmationType.longText => HugeIcons.strokeRoundedTick01,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final semantic = ExpressiveWearColorTokens.fromScheme(scheme);

    final badgeBg =
        widget.accentColor ??
        switch (widget.type) {
          ExpressiveConfirmationType.success => semantic.semanticGreen,
          ExpressiveConfirmationType.failed => scheme.error,
          ExpressiveConfirmationType.generic => scheme.primaryContainer,
          ExpressiveConfirmationType.latency => scheme.primaryContainer,
          ExpressiveConfirmationType.longText => scheme.primaryContainer,
        };

    final iconFg =
        widget.foregroundColor ??
        switch (widget.type) {
          ExpressiveConfirmationType.success => semantic.onSemanticGreen,
          ExpressiveConfirmationType.failed => scheme.onError,
          _ => scheme.onPrimaryContainer,
        };

    final hasText = widget.text != null && widget.text!.isNotEmpty;
    final isLongText = widget.type == ExpressiveConfirmationType.longText;

    final badge = ScaleTransition(
      scale: CurvedAnimation(
        parent: _enterController,
        curve: ExpressiveSpringCurve(tokens.motion.defaultSpatial),
      ),
      child: SizedBox(
        width: 84,
        height: 84,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: badgeBg, shape: BoxShape.circle),
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(color: iconFg, size: 40),
                  child:
                      widget.icon ??
                      (widget.iconData != null
                          ? Icon(widget.iconData)
                          : HugeIcon(icon: _defaultIcon)),
                ),
              ),
            ),
            if (widget.type == ExpressiveConfirmationType.latency)
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _spinController,
                  builder: (context, _) {
                    return CustomPaint(
                      size: const Size.square(84),
                      painter: _ConfirmationRingPainter(
                        color: scheme.primary,
                        angle: _spinController.value * 2 * math.pi,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );

    return ColoredBox(
      color: widget.backgroundColor ?? Colors.black.withValues(alpha: 0.92),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (isLongText)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: FittedBox(child: badge),
                  ),
                  if (hasText) ...[
                    const SizedBox(height: 10),
                    Text(
                      widget.text!,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.titleSmall.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ],
              ),
            )
          else ...[
            Center(child: badge),
            if (hasText)
              ExpressiveCurvedText(
                text: widget.text!,
                placement: ExpressiveCurvedTextPlacement.bottom,
                style: tokens.typography.arcMediumBottom,
                color: scheme.onSurface,
                inset: 14,
              ),
          ],
        ],
      ),
    );
  }
}

/// Full-screen "Open on phone" confirmation overlay (`OpenOnPhone-Overlay` in
/// the official Wear OS Figma kit).
class ExpressiveOpenOnPhoneOverlay extends StatefulWidget {
  const new({
    this.text,
    this.showText = true,
    this.autoDismissDuration = const Duration(seconds: 3),
    this.onDismissed,
    this.backgroundColor,
    this.accentColor,
    super.key,
  });

  final String? text;
  final bool showText;
  final Duration? autoDismissDuration;
  final VoidCallback? onDismissed;
  final Color? backgroundColor;
  final Color? accentColor;

  @override
  State<ExpressiveOpenOnPhoneOverlay> createState() =>
      _ExpressiveOpenOnPhoneOverlayState();
}

class _ExpressiveOpenOnPhoneOverlayState
    extends State<ExpressiveOpenOnPhoneOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    if (widget.autoDismissDuration != null && widget.onDismissed != null) {
      _dismissTimer = Timer(widget.autoDismissDuration!, () {
        if (mounted) widget.onDismissed?.call();
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ExpressiveHaptics.confirm(context));
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final accent = widget.accentColor ?? scheme.primary;

    return ColoredBox(
      color: widget.backgroundColor ?? Colors.black.withValues(alpha: 0.92),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: SizedBox(
              width: 88,
              height: 88,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedSmartPhone01,
                        size: 38,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _spinController,
                      builder: (context, _) {
                        return CustomPaint(
                          size: const Size.square(88),
                          painter: _ConfirmationRingPainter(
                            color: accent,
                            angle: _spinController.value * 2 * math.pi,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.showText)
            Builder(
              builder: (context) {
                final resolvedText =
                    widget.text ??
                    resolveExpressiveLocalizations(context).openOnPhone;
                if (resolvedText.isEmpty) return const SizedBox.shrink();
                return ExpressiveCurvedText(
                  text: resolvedText,
                  placement: ExpressiveCurvedTextPlacement.bottom,
                  style: tokens.typography.arcMediumBottom,
                  color: scheme.onSurface,
                  inset: 14,
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ConfirmationRingPainter extends CustomPainter {
  const new({required this.color, required this.angle});

  final Color color;
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.5;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawOval(rect, trackPaint);

    final activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      angle - math.pi / 2,
      math.pi * 0.8,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ConfirmationRingPainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.color != color;
  }
}

/// Shows an [ExpressiveConfirmationOverlay] as a modal route.
Future<void> showExpressiveConfirmation(
  BuildContext context, {
  ExpressiveConfirmationType type = ExpressiveConfirmationType.success,
  String? text,
  IconData? iconData,
  Duration duration = const Duration(seconds: 2),
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: resolveExpressiveLocalizations(context)
        .confirmationBarrierLabel,
    barrierColor: Colors.transparent,
    pageBuilder: (dialogContext, _, _) {
      return GestureDetector(
        onTap: () => Navigator.of(dialogContext).maybePop(),
        child: ExpressiveConfirmationOverlay(
          type: type,
          text: text,
          iconData: iconData,
          autoDismissDuration: duration,
          onDismissed: () => Navigator.of(dialogContext).maybePop(),
        ),
      );
    },
  );
}

/// Shows an [ExpressiveOpenOnPhoneOverlay] as a modal route.
Future<void> showExpressiveOpenOnPhone(
  BuildContext context, {
  String? text,
  bool showText = true,
  Duration duration = const Duration(seconds: 3),
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: resolveExpressiveLocalizations(context).openOnPhone,
    barrierColor: Colors.transparent,
    pageBuilder: (dialogContext, _, _) {
      return GestureDetector(
        onTap: () => Navigator.of(dialogContext).maybePop(),
        child: ExpressiveOpenOnPhoneOverlay(
          text: text,
          showText: showText,
          autoDismissDuration: duration,
          onDismissed: () => Navigator.of(dialogContext).maybePop(),
        ),
      );
    },
  );
}
