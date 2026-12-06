import 'dart:async';

import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:material_ui/material_ui.dart';

/// Shared access point to the Wear OS rotary side button (RSB) broadcast
/// stream (`expressive_wear_os/rotary`) and native rotary haptic feedback.
///
/// All widgets in `expressive_wear_os` subscribe through this utility so the
/// underlying native `EventChannel` is never duplicated.
abstract final class ExpressiveRotaryInput {
  /// Broadcast stream of rotary scroll deltas in logical pixels.
  ///
  /// Positive values correspond to scrolling down / clockwise; negative values
  /// correspond to scrolling up / counter-clockwise.
  static Stream<double> get events =>
      ExpressiveWearOsPlatform.instance.rotaryScrollEvents;

  /// Triggers a native Wear OS rotary haptic detent when haptic feedback is
  /// enabled in [ExpressiveWearTheme].
  static Future<void> performHaptic(
    BuildContext context, {
    ExpressiveRotaryHapticType type = ExpressiveRotaryHapticType.tick,
  }) async {
    if (!ExpressiveWearTheme.of(context).hapticFeedback) return;
    await ExpressiveWearOsPlatform.instance.performRotaryHaptic(type: type);
  }
}

/// Reusable widget that subscribes to [ExpressiveRotaryInput.events] only when
/// [enabled] is true, the enclosing [ModalRoute] is active (when
/// [onlyWhenCurrentRoute] is true), and [focusNode] has focus (if provided).
///
/// Supports both continuous deltas via [onRotaryDelta] and discrete detented
/// steps (`+1` / `-1`) via [onStep] + [stepThreshold].
class ExpressiveRotaryListener extends StatefulWidget {
  const new({
    required this.child,
    this.onRotaryDelta,
    this.onStep,
    this.enabled = true,
    this.onlyWhenCurrentRoute = true,
    this.focusNode,
    this.stepThreshold = 28.0,
    super.key,
  }) : assert(stepThreshold > 0, 'stepThreshold must be greater than 0');

  final Widget child;

  /// Invoked with raw rotary pixel deltas.
  final ValueChanged<double>? onRotaryDelta;

  /// Invoked with `+1` or `-1` each time accumulated rotary deltas cross
  /// [stepThreshold].
  final ValueChanged<int>? onStep;

  /// Whether rotary events are currently handled.
  final bool enabled;

  /// When true, ignores rotary events while another route is pushed on top.
  final bool onlyWhenCurrentRoute;

  /// Optional focus node. When provided, rotary events are only processed while
  /// `focusNode.hasFocus` is true.
  final FocusNode? focusNode;

  /// Accumulated delta required before emitting a discrete step to [onStep].
  final double stepThreshold;

  @override
  State<ExpressiveRotaryListener> createState() =>
      _ExpressiveRotaryListenerState();
}

class _ExpressiveRotaryListenerState extends State<ExpressiveRotaryListener> {
  StreamSubscription<double>? _subscription;
  double _accumulator = 0;

  @override
  void initState() {
    super.initState();
    _syncSubscription();
  }

  @override
  void didUpdateWidget(covariant ExpressiveRotaryListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      _accumulator = 0;
      _syncSubscription();
    }
  }

  void _syncSubscription() {
    if (widget.enabled && _subscription == null) {
      _subscription = ExpressiveRotaryInput.events.listen(_handleEvent);
    } else if (!widget.enabled && _subscription != null) {
      unawaited(_subscription!.cancel());
      _subscription = null;
    }
  }

  bool get _isRouteActive {
    if (!widget.onlyWhenCurrentRoute) return true;
    final route = ModalRoute.of(context);
    return route == null || route.isCurrent;
  }

  bool get _hasFocus => widget.focusNode?.hasFocus ?? true;

  void _handleEvent(double delta) {
    if (!mounted || !widget.enabled || !_isRouteActive || !_hasFocus) return;
    widget.onRotaryDelta?.call(delta);

    final onStep = widget.onStep;
    if (onStep != null) {
      _accumulator += delta;
      while (_accumulator.abs() >= widget.stepThreshold) {
        final dir = _accumulator > 0 ? 1 : -1;
        _accumulator -= dir * widget.stepThreshold;
        onStep(dir);
      }
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
