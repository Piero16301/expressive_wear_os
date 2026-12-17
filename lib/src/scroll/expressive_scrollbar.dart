import 'dart:async';
import 'dart:math';

import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_rotary_input.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Specifies the type of haptic feedback played during rotary scrolling.
enum ExpressiveHapticFeedback {
  /// Native subtle rotary crown tick (corresponds to Wear OS
  /// `ROTARY_SCROLL_TICK`).
  ///
  /// Recommended for Wear OS devices to provide crisp, tactile detent clicks
  /// without harsh motor vibration.
  rotaryTick,

  /// Standard vibration.
  vibrate,

  /// Light impact.
  lightImpact,

  /// Medium impact.
  mediumImpact,

  /// Heavy impact.
  heavyImpact,

  /// Selection click.
  selectionClick,

  /// No haptic feedback.
  none,
}

/// A circular scrollbar indicator and rotary crown controller tailored for
/// Wear OS screens.
///
/// Automatically inherits its indicator and track colors from the active
/// [ColorScheme] via [role] unless [indicatorColor] or [backgroundColor] are
/// explicitly provided.
class ExpressiveScrollbar extends StatefulWidget {
  /// Creates an [ExpressiveScrollbar].
  const new({
    required this.controller,
    required this.child,
    this.hapticScrollThreshold = defaultHapticScrollThreshold,
    this.hapticFeedback = ExpressiveHapticFeedback.rotaryTick,
    this.enableLimitHaptic = true,
    this.rotarySensitivity = 1.0,
    this.enableSmoothScroll = true,
    this.enableFling = true,
    this.flingFactor = defaultFlingScaleFactor,
    this.isLowRes = false,
    this.role = ExpressiveColorRole.primary,
    this.indicatorColor,
    this.backgroundColor,
    this.strokeWidth,
    this.marginRight = defaultEdgePadding,
    this.totalAngle,
    this.minThumbFraction = 0.30,
    this.maxThumbFraction = 0.70,
    this.hideIndicator = false,
    this.onlyWhenCurrentRoute = true,
    this.indicatorGap,
    super.key,
  }) : assert(
         totalAngle == null || (totalAngle >= 10 && totalAngle <= 90),
         'totalAngle must be between 10 and 90 degrees if provided',
       ),
       assert(
         minThumbFraction > 0 &&
             maxThumbFraction <= 1.0 &&
             minThumbFraction <= maxThumbFraction,
         'minThumbFraction/maxThumbFraction must be valid fractions in (0, 1]',
       ),
       assert(
         marginRight >= 0 && marginRight <= 50,
         'marginRight must be between 0 and 50',
       ),
       assert(
         strokeWidth == null || (strokeWidth >= 1 && strokeWidth <= 10),
         'strokeWidth must be between 1 and 10 if provided',
       ),
       assert(
         rotarySensitivity > 0 && rotarySensitivity <= 2.0,
         'rotarySensitivity must be between 0 and 2.0',
       ),
       assert(
         flingFactor > 0 && flingFactor <= 2.0,
         'flingFactor must be between 0 and 2.0',
       ),
       assert(
         indicatorGap == null || (indicatorGap >= 0 && indicatorGap <= 20),
         'indicatorGap must be between 0 and 20 if provided',
       );

  /// Official Wear OS Material 3 Expressive scroll indicator chord height
  /// (`ScrollIndicatorDefaults.indicatorHeight = 50.dp`).
  static const double defaultIndicatorHeight = 50;

  /// Official Wear OS Material 3 Expressive scroll indicator stroke width on
  /// large screens (`>= 225.dp`, `ScrollIndicatorDefaults.indicatorWidth`).
  static const double defaultIndicatorWidthLarge = 6;

  /// Official Wear OS Material 3 Expressive scroll indicator stroke width on
  /// smaller screens (`< 225.dp`, `ScrollIndicatorDefaults.indicatorWidth`).
  static const double defaultIndicatorWidthSmall = 5;

  /// Wear OS Material 3 breakpoint for large circular displays
  /// (`isLargeScreen()` at `screenWidthDp >= 225`).
  static const double largeScreenBreakpoint = 225;

  /// Official Wear OS Material 3 Expressive gap between active thumb and track
  /// (`ScrollIndicatorDefaults.gapHeight = 3.dp`).
  static const double defaultIndicatorGap = 3;

  /// Official Wear OS Material 3 Expressive edge padding
  /// (`PaddingDefaults.edgePadding = 2.dp`).
  static const double defaultEdgePadding = 2;

  /// Official Wear OS Material 3 Expressive overscroll thumb shrink fraction
  /// (`ScrollIndicatorDefaults.overscrollShrinkSizeFraction = 0.1f`).
  static const double defaultOverscrollShrinkFraction = 0.10;

  /// Official Wear OS Material 3 Expressive idle delay before hiding the
  /// scroll indicator (`Scaffold.IDLE_DELAY = 2000L`).
  static const Duration defaultIdleHideDelay = Duration(milliseconds: 2000);

  /// Official Wear OS Compose rotary smooth-scroll spring stiffness
  /// (`Spring.StiffnessMedium` used by `RotaryScrollHandler`).
  static const double defaultRotarySpringStiffness = 1500;

  /// Official Wear OS Compose rotary smooth-scroll spring damping ratio
  /// (`Spring.DampingRatioNoBouncy`).
  static const double defaultRotarySpringDampingRatio = 1;

  /// Official Wear OS Compose fling detection window for high-resolution
  /// rotary crowns (`RotaryScrollableDefaults.HighResFlingTimeframe = 30L`).
  static const Duration defaultHighResFlingTimeframe = Duration(
    milliseconds: 30,
  );

  /// Official Wear OS Compose fling detection window for low-resolution
  /// rotating bezels (`RotaryScrollableDefaults.LowResFlingTimeframe = 100L`).
  static const Duration defaultLowResFlingTimeframe = Duration(
    milliseconds: 100,
  );

  /// Official Wear OS Compose rotary fling velocity scale factor
  /// (`RotaryFlingHandler.flingScaleFactor = 0.7f`).
  static const double defaultFlingScaleFactor = 0.7;

  /// Official Android/Wear OS minimum rotary fling velocity in dp/s
  /// (`ViewConfiguration.MINIMUM_FLING_VELOCITY = 50`).
  static const double defaultMinFlingVelocity = 50;

  /// Official Android/Wear OS maximum rotary fling velocity in dp/s
  /// (`ViewConfiguration.MAXIMUM_FLING_VELOCITY = 8000`).
  static const double defaultMaxFlingVelocity = 8000;

  /// Official Wear OS Compose gesture boundary threshold
  /// (`BaseRotaryScrollableBehavior.gestureThresholdTime = 200L`).
  static const Duration defaultGestureThreshold = Duration(milliseconds: 200);

  /// Official Wear OS Compose rotary haptic scroll threshold in logical dp
  /// (`Haptics.hapticsThresholdPx = 50px` at 2.0x Wear OS density).
  static const double defaultHapticScrollThreshold = 25;

  /// Official Wear OS Compose rotary haptic throttle window
  /// (`Haptics.throttleThresholdMs = 30L`).
  static const Duration defaultHapticThrottle = Duration(milliseconds: 30);

  /// Official Android `ViewConfiguration.getScrollFriction()` constant
  /// (`0.015f`).
  static const double defaultScrollFriction = 0.015;

  /// Computes the Wear OS Material 3 Expressive track sweep angle in radians
  /// for a circular screen of [diameter] and edge inset [marginRight],
  /// matching `androidx.wear.compose.material3.ScrollIndicator`'s
  /// `pixelsHeightToDegrees(50.dp, usableRadius)`.
  static double resolveDefaultSweepAngleRadians({
    required double diameter,
    double marginRight = 0.0,
  }) {
    final usableRadius = diameter / 2 - marginRight;
    if (usableRadius <= 0) return 0;
    final ratio = (defaultIndicatorHeight / 2 / usableRadius).clamp(0.0, 1.0);
    return 2 * asin(ratio);
  }

  /// The scroll controller of the scrollable widget.
  final ScrollController controller;

  /// The scrollable widget below this widget in the tree.
  final Widget child;

  /// The scroll distance threshold that triggers haptic feedback.
  final double hapticScrollThreshold;

  /// The type of haptic feedback emitted during scrolling.
  final ExpressiveHapticFeedback hapticFeedback;

  /// Whether to trigger limit haptic feedback when scrolling hits a boundary.
  final bool enableLimitHaptic;

  /// Sensitivity multiplier applied to rotary input delta.
  final double rotarySensitivity;

  /// Whether to smoothly interpolate rotary scrolling with natural decay.
  final bool enableSmoothScroll;

  /// Whether to enable fling inertia physics when spinning the crown quickly.
  final bool enableFling;

  /// Scale multiplier applied to fling velocity.
  final double flingFactor;

  /// Whether the rotary input device is low-resolution (e.g. a rotating bezel)
  /// rather than a high-resolution rotary crown (e.g. Pixel Watch RSB).
  ///
  /// High-resolution crowns use a `30 ms` fling window and filter out
  /// opposite-sign sensor rebound deltas; low-resolution bezels use a `100 ms`
  /// fling window without rebound filtering.
  final bool isLowRes;

  /// Color role resolved from the ambient [ColorScheme] when [indicatorColor]
  /// is omitted.
  final ExpressiveColorRole role;

  /// Overrides the active scroll indicator color. Defaults to the role accent.
  final Color? indicatorColor;

  /// Overrides the scroll track color. Defaults to a translucent
  /// [ColorScheme.onSurface].
  final Color? backgroundColor;

  /// Width of the scrollbar arc stroke.
  ///
  /// When omitted (`null`), resolves adaptively to `6.0` on large circular
  /// screens (`>= 225 dp`) and `5.0` on smaller screens (`< 225 dp`), matching
  /// `ScrollIndicatorDefaults.indicatorWidth`.
  final double? strokeWidth;

  /// Right margin from the circular screen edge.
  final double marginRight;

  /// Total angular span in degrees of the scroll track.
  ///
  /// When omitted (`null`), the sweep angle is automatically computed from the
  /// official Wear OS Material 3 Expressive `50.dp` chord height
  /// (`2 * asin(50 / (2 * usableRadius))`), yielding `~30.2°` on 192 dp
  /// screens, `~25.7°` on 225 dp screens, and `~24.1°` on 240 dp screens.
  /// Passing an explicit value overrides the span in degrees.
  final double? totalAngle;

  /// Minimum thumb fraction of [totalAngle]. Defaults to `0.30` (`30% Min` in
  /// Figma).
  final double minThumbFraction;

  /// Maximum thumb fraction of [totalAngle]. Defaults to `0.70` (`70% Max` in
  /// Figma).
  final double maxThumbFraction;

  /// Whether to hide the visual scroll indicator while keeping rotary input.
  final bool hideIndicator;

  /// Whether rotary input is only handled when the enclosing [ModalRoute] is
  /// currently active.
  final bool onlyWhenCurrentRoute;

  /// Gap between the active indicator and the track. Defaults to
  /// `strokeWidth / 2`.
  final double? indicatorGap;

  @override
  State<ExpressiveScrollbar> createState() => _ExpressiveScrollbarState();
}

class _RotarySample {
  const new(this.timeMs, this.delta);
  final int timeMs;
  final double delta;
}

/// Differential impulse velocity tracker matching AOSP
/// `androidx.compose.ui.input.pointer.util.VelocityTracker1D`
/// (`isDataDifferential = true`, `Strategy.Impulse`).
class _RotaryVelocityTracker {
  static const int _horizonMs = 100;
  static const int _assumeStoppedMs = 40;
  static const int _historySize = 20;

  final List<_RotarySample> _samples = [];

  void start(int timeMs) {
    _samples
      ..clear()
      ..add(_RotarySample(timeMs, 0));
  }

  void move(int timeMs, double delta) {
    if (_samples.isNotEmpty && timeMs == _samples.last.timeMs) {
      _samples[_samples.length - 1] = _RotarySample(
        timeMs,
        _samples.last.delta + delta,
      );
      return;
    }
    _samples.add(_RotarySample(timeMs, delta));
    if (_samples.length > _historySize) {
      _samples.removeAt(0);
    }
  }

  void reset() {
    _samples.clear();
  }

  double calculateVelocity() {
    if (_samples.length < 2) return 0;

    final newest = _samples.last;
    var previousTimeMs = newest.timeMs;
    final window = <_RotarySample>[newest];

    for (var i = _samples.length - 2; i >= 0; i--) {
      final sample = _samples[i];
      final age = newest.timeMs - sample.timeMs;
      final deltaTime = previousTimeMs - sample.timeMs;
      if (age > _horizonMs || deltaTime > _assumeStoppedMs) {
        break;
      }
      window.add(sample);
      previousTimeMs = sample.timeMs;
      if (window.length >= _historySize) {
        break;
      }
    }

    if (window.length < 2) return 0;

    // `window` was collected newest-to-oldest; iterate oldest-to-newest.
    var work = 0.0;
    for (var i = window.length - 1; i >= 1; i--) {
      final curr = window[i - 1];
      final prev = window[i];
      final dt = (curr.timeMs - prev.timeMs) / 1000.0;
      if (dt <= 0) continue;
      final vCurr = curr.delta / dt;
      final vPrev = work == 0.0 ? 0.0 : (work.sign * sqrt(2.0 * work.abs()));
      work += (vCurr - vPrev) * vCurr.abs();
      if (i == window.length - 1) {
        work *= 0.5;
      }
    }

    return work.sign * sqrt(2.0 * work.abs());
  }
}

class _ExpressiveScrollbarState extends State<ExpressiveScrollbar>
    with TickerProviderStateMixin {
  static final SpringDescription _rotarySpring =
      SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: ExpressiveScrollbar.defaultRotarySpringStiffness,
      );

  StreamSubscription<double>? _rotarySubscription;
  double _accumulatedHapticScroll = 0;
  int _lastHapticTimeMs = 0;

  late final AnimationController _fadeController;
  Timer? _hideTimer;
  bool _hadScrollSinceTimerStart = false;

  late final Ticker _ticker;
  double _targetOffset = 0;
  Duration? _lastTickTime;
  bool _isRotaryDrivingScroll = false;

  bool _overscrollHapticTriggered = false;
  final _RotaryVelocityTracker _velocityTracker = _RotaryVelocityTracker();
  Timer? _flingTimer;
  Simulation? _activeSimulation;
  Duration? _simulationStartTime;
  SpringSimulation? _smoothSimulation;
  Duration? _smoothSimStartTime;

  int _lastEventTimeMs = 0;
  int _latestEventTimeMs = 0;
  int _flingTimestampMs = 0;
  double _rotaryScrollDistance = 0;
  double _previousVelocity = 0;
  double _flingVelocity = 0;

  int? _lastSamplingTimeMs;
  int? _lastWallTimeMs;
  int _logicalTimeMs = 0;

  int _nowMs() {
    final samplingMs = GestureBinding.instance.samplingClock
        .now()
        .millisecondsSinceEpoch;
    final wallMs = DateTime.now().millisecondsSinceEpoch;
    if (_lastSamplingTimeMs == null || _lastWallTimeMs == null) {
      _lastSamplingTimeMs = samplingMs;
      _lastWallTimeMs = wallMs;
      return _logicalTimeMs = samplingMs;
    }
    final samplingDelta = samplingMs - _lastSamplingTimeMs!;
    final wallDelta = wallMs - _lastWallTimeMs!;
    _lastSamplingTimeMs = samplingMs;
    _lastWallTimeMs = wallMs;
    return _logicalTimeMs += max(0, max(samplingDelta, wallDelta));
  }

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _ticker = createTicker(_onTick);
    widget.controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.controller.hasClients &&
          widget.controller.position.hasContentDimensions &&
          widget.controller.position.maxScrollExtent > 0) {
        _showIndicator();
      }
    });

    _rotarySubscription = ExpressiveRotaryInput.events.listen(_onRotaryEvent);
  }

  bool get _isRouteActive {
    if (!widget.onlyWhenCurrentRoute) return true;
    final modalRoute = ModalRoute.of(context);
    return modalRoute == null || modalRoute.isCurrent;
  }

  void _onRotaryEvent(double event) {
    if (!mounted || !_isRouteActive) {
      _stopTicker();
      return;
    }

    if (!widget.controller.hasClients) return;

    final position = widget.controller.position;
    final minScroll = position.minScrollExtent;
    final maxScroll = position.maxScrollExtent;

    if (maxScroll <= minScroll) {
      if (widget.enableLimitHaptic && !_overscrollHapticTriggered) {
        _triggerLimitHaptic();
        _overscrollHapticTriggered = true;
      }
      return;
    }

    final scrollDelta = event * widget.rotarySensitivity;
    final nowMs = _nowMs();

    if (!widget.enableSmoothScroll) {
      final currentOffset = widget.controller.offset;
      final newOffset = (currentOffset + scrollDelta).clamp(
        minScroll,
        maxScroll,
      );
      if (newOffset != currentOffset) {
        _overscrollHapticTriggered = false;
        widget.controller.jumpTo(newOffset);
        _checkHaptic(scrollDelta.abs(), nowMs);
      } else if (widget.enableLimitHaptic) {
        if (!_overscrollHapticTriggered) {
          _triggerLimitHaptic();
          _overscrollHapticTriggered = true;
        }
      }
      return;
    }

    // Preserve velocity across consecutive rotary events or interrupted flings
    // (mirrors AOSP `sequentialAnimation = (anim.velocity != 0f)`).
    var currentVel = 0.0;
    if (_activeSimulation != null) {
      final simTime = (_simulationStartTime != null && _lastTickTime != null)
          ? max<double>(
              0,
              (_lastTickTime! - _simulationStartTime!).inMicroseconds /
                  1000000.0,
            )
          : 0.0;
      final activeVel = _activeSimulation!.dx(simTime);
      currentVel = activeVel.sign == scrollDelta.sign ? activeVel : 0.0;
      _activeSimulation = null;
      _simulationStartTime = null;
    } else if (_smoothSimulation != null) {
      final simTime = (_smoothSimStartTime != null && _lastTickTime != null)
          ? max<double>(
              0,
              (_lastTickTime! - _smoothSimStartTime!).inMicroseconds /
                  1000000.0,
            )
          : 0.0;
      currentVel = _smoothSimulation!.dx(simTime);
    }

    if (!_isRotaryDrivingScroll) {
      _targetOffset = widget.controller.offset;
    }

    final isNewGesture =
        _lastEventTimeMs == 0 ||
        (nowMs - _lastEventTimeMs) >
            ExpressiveScrollbar.defaultGestureThreshold.inMilliseconds;

    if (isNewGesture) {
      _rotaryScrollDistance = 0.0;
      _previousVelocity = 0.0;
      _flingVelocity = 0.0;
      _flingTimestampMs = nowMs;
      _latestEventTimeMs = nowMs;
      if (widget.enableFling) {
        _velocityTracker.start(nowMs);
      }
    } else if (widget.enableFling) {
      final isOppositeRebound =
          _rotaryScrollDistance * scrollDelta < 0.0 &&
          scrollDelta.abs() < _rotaryScrollDistance.abs();
      if (widget.isLowRes || !isOppositeRebound) {
        _velocityTracker.move(nowMs, scrollDelta);
        _latestEventTimeMs = nowMs;
        final currentVelocity = _velocityTracker.calculateVelocity();
        if (currentVelocity.abs() >= _previousVelocity.abs()) {
          _flingTimestampMs = _latestEventTimeMs;
          _flingVelocity = currentVelocity * widget.flingFactor;
        }
        _previousVelocity = currentVelocity;
      }
    }

    _rotaryScrollDistance += scrollDelta;
    _lastEventTimeMs = nowMs;

    final prevTarget = _targetOffset;
    _targetOffset = (_targetOffset + scrollDelta).clamp(minScroll, maxScroll);

    if (_targetOffset == prevTarget && scrollDelta != 0) {
      if (widget.enableLimitHaptic && !_overscrollHapticTriggered) {
        _triggerLimitHaptic();
        _overscrollHapticTriggered = true;
      }
      _velocityTracker.reset();
      _flingVelocity = 0.0;
      _previousVelocity = 0.0;
      _flingTimer?.cancel();
    } else {
      _overscrollHapticTriggered = false;
      _checkHaptic(scrollDelta.abs(), nowMs);
      if (widget.enableFling) {
        _flingTimer?.cancel();
        final timeframe = widget.isLowRes
            ? ExpressiveScrollbar.defaultLowResFlingTimeframe
            : ExpressiveScrollbar.defaultHighResFlingTimeframe;
        _flingTimer = Timer(timeframe, _onFlingTimeout);
      }
    }

    final currentOffset = widget.controller.offset;
    final atEdge = currentOffset <= minScroll || currentOffset >= maxScroll;
    final tol = atEdge ? 0.3 : 0.01;
    _smoothSimulation = SpringSimulation(
      _rotarySpring,
      currentOffset,
      _targetOffset,
      currentVel,
      tolerance: Tolerance(distance: tol, velocity: tol),
    );
    _smoothSimStartTime = _ticker.isActive ? _lastTickTime : null;

    if (!_ticker.isActive) {
      _lastTickTime = null;
      _isRotaryDrivingScroll = true;
      _ticker.start();
    }
  }

  void _onFlingTimeout() {
    if (!mounted || !_isRouteActive || !widget.controller.hasClients) return;
    if (!widget.enableFling || !widget.enableSmoothScroll) return;

    final timeframeMs =
        (widget.isLowRes
                ? ExpressiveScrollbar.defaultLowResFlingTimeframe
                : ExpressiveScrollbar.defaultHighResFlingTimeframe)
            .inMilliseconds;
    final timeRangeToFlingMs = timeframeMs * 2;
    final velocity = _flingVelocity;
    final timeSinceLastPeakMs = _latestEventTimeMs - _flingTimestampMs;

    _velocityTracker.reset();
    _flingVelocity = 0.0;
    _previousVelocity = 0.0;

    if (timeSinceLastPeakMs >= timeRangeToFlingMs ||
        velocity.abs() <= ExpressiveScrollbar.defaultMinFlingVelocity) {
      return;
    }

    final currentOffset = widget.controller.offset;
    final position = widget.controller.position;
    final minScroll = position.minScrollExtent;
    final maxScroll = position.maxScrollExtent;

    if (velocity < 0 && currentOffset <= minScroll) return;
    if (velocity > 0 && currentOffset >= maxScroll) return;

    // `beforeFling`: clear active smooth-scroll spring and gesture distance.
    _smoothSimulation = null;
    _smoothSimStartTime = null;
    _rotaryScrollDistance = 0.0;

    final clampedVelocity = velocity.clamp(
      -ExpressiveScrollbar.defaultMaxFlingVelocity,
      ExpressiveScrollbar.defaultMaxFlingVelocity,
    );

    final sim =
        position.physics.createBallisticSimulation(position, clampedVelocity) ??
        ClampingScrollSimulation(
          position: currentOffset,
          velocity: clampedVelocity,
        );

    _activeSimulation = sim;
    _simulationStartTime = _ticker.isActive ? _lastTickTime : null;
    if (!_ticker.isActive) {
      _lastTickTime = null;
      _isRotaryDrivingScroll = true;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    if (!mounted || !_isRouteActive || !widget.controller.hasClients) {
      _stopTicker();
      return;
    }

    if (_lastTickTime == null) {
      _lastTickTime = elapsed;
      return;
    }

    _lastTickTime = elapsed;

    if (_activeSimulation != null) {
      _simulationStartTime ??= elapsed;
      final simTime = max<double>(
        0,
        (elapsed - _simulationStartTime!).inMicroseconds / 1000000.0,
      );
      final newOffset = _activeSimulation!.x(simTime);

      final position = widget.controller.position;
      final minScroll = position.minScrollExtent;
      final maxScroll = position.maxScrollExtent;

      final simVel = _activeSimulation!.dx(simTime);
      if (newOffset < minScroll || (newOffset == minScroll && simVel <= 0)) {
        widget.controller.jumpTo(minScroll);
        _targetOffset = minScroll;
        _activeSimulation = null;
        if (!_overscrollHapticTriggered && widget.enableLimitHaptic) {
          _triggerLimitHaptic();
          _overscrollHapticTriggered = true;
        }
        _stopTicker();
        return;
      } else if (newOffset > maxScroll ||
          (newOffset == maxScroll && simVel >= 0)) {
        widget.controller.jumpTo(maxScroll);
        _targetOffset = maxScroll;
        _activeSimulation = null;
        if (!_overscrollHapticTriggered && widget.enableLimitHaptic) {
          _triggerLimitHaptic();
          _overscrollHapticTriggered = true;
        }
        _stopTicker();
        return;
      } else {
        _overscrollHapticTriggered = false;
        widget.controller.jumpTo(newOffset);
        _targetOffset = newOffset;
        if (_activeSimulation!.isDone(simTime)) {
          _activeSimulation = null;
          _stopTicker();
          return;
        }
      }
      return;
    }

    final smoothSim = _smoothSimulation;
    if (smoothSim == null) {
      if (_flingTimer == null || !_flingTimer!.isActive) {
        _stopTicker();
      }
      return;
    }

    _smoothSimStartTime ??= elapsed;
    final simTime = max<double>(
      0,
      (elapsed - _smoothSimStartTime!).inMicroseconds / 1000000.0,
    );
    final position = widget.controller.position;
    final minScroll = position.minScrollExtent;
    final maxScroll = position.maxScrollExtent;

    if (smoothSim.isDone(simTime)) {
      final finalOffset = _targetOffset.clamp(minScroll, maxScroll);
      widget.controller.jumpTo(finalOffset);
      _smoothSimulation = null;
      _smoothSimStartTime = null;
      if (finalOffset <= minScroll || finalOffset >= maxScroll) {
        if (!_overscrollHapticTriggered && widget.enableLimitHaptic) {
          _triggerLimitHaptic();
          _overscrollHapticTriggered = true;
        }
      }
      if (_flingTimer == null || !_flingTimer!.isActive) {
        _stopTicker();
      }
      return;
    }

    final nextOffset = smoothSim.x(simTime).clamp(minScroll, maxScroll);
    widget.controller.jumpTo(nextOffset);
  }

  void _stopTicker() {
    if (_ticker.isActive) {
      _ticker.stop();
    }
    _lastTickTime = null;
    _activeSimulation = null;
    _simulationStartTime = null;
    _smoothSimulation = null;
    _smoothSimStartTime = null;
    _isRotaryDrivingScroll = false;
  }

  void _triggerLimitHaptic() {
    if (widget.hapticFeedback == ExpressiveHapticFeedback.rotaryTick) {
      unawaited(
        ExpressiveWearOsPlatform.instance.performRotaryHaptic(
          type: ExpressiveRotaryHapticType.limit,
        ),
      );
    } else if (widget.hapticFeedback != ExpressiveHapticFeedback.none) {
      _performHapticFeedback();
    }
  }

  void _checkHaptic(double delta, int nowMs) {
    _accumulatedHapticScroll += delta;
    if (_accumulatedHapticScroll >= widget.hapticScrollThreshold &&
        (nowMs - _lastHapticTimeMs) >=
            ExpressiveScrollbar.defaultHapticThrottle.inMilliseconds) {
      _accumulatedHapticScroll = 0.0;
      _lastHapticTimeMs = nowMs;
      _performHapticFeedback();
    }
  }

  void _performHapticFeedback() {
    switch (widget.hapticFeedback) {
      case ExpressiveHapticFeedback.rotaryTick:
        unawaited(ExpressiveWearOsPlatform.instance.performRotaryHaptic());
      case ExpressiveHapticFeedback.vibrate:
        unawaited(HapticFeedback.vibrate());
      case ExpressiveHapticFeedback.lightImpact:
        unawaited(HapticFeedback.lightImpact());
      case ExpressiveHapticFeedback.mediumImpact:
        unawaited(HapticFeedback.mediumImpact());
      case ExpressiveHapticFeedback.heavyImpact:
        unawaited(HapticFeedback.heavyImpact());
      case ExpressiveHapticFeedback.selectionClick:
        unawaited(HapticFeedback.selectionClick());
      case ExpressiveHapticFeedback.none:
        break;
    }
  }

  @override
  void didUpdateWidget(covariant ExpressiveScrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _stopTicker();
      _hideTimer?.cancel();
      _hideTimer = null;
      _hadScrollSinceTimerStart = false;
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
      if (widget.controller.hasClients &&
          widget.controller.position.hasContentDimensions &&
          widget.controller.position.maxScrollExtent > 0) {
        _showIndicator();
      }
    }
  }

  @override
  void dispose() {
    unawaited(_rotarySubscription?.cancel());
    widget.controller.removeListener(_onScroll);
    _hideTimer?.cancel();
    _flingTimer?.cancel();
    _fadeController.dispose();
    _ticker.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_isRotaryDrivingScroll && widget.controller.hasClients) {
      _targetOffset = widget.controller.offset;
      final position = widget.controller.position;
      if (position.pixels > position.minScrollExtent &&
          position.pixels < position.maxScrollExtent) {
        _overscrollHapticTriggered = false;
      }
    }
    _showIndicator();
  }

  void _showIndicator() {
    if (widget.hideIndicator || !_isRouteActive) return;
    if (!widget.controller.hasClients) return;
    final position = widget.controller.position;
    if (!position.hasContentDimensions || position.maxScrollExtent <= 0) {
      return;
    }

    if (_fadeController.status != AnimationStatus.forward &&
        _fadeController.value < 1.0) {
      _fadeController.forward();
    }

    if (_hideTimer == null) {
      _hadScrollSinceTimerStart = false;
      _hideTimer = Timer(
        ExpressiveScrollbar.defaultIdleHideDelay,
        _onHideTimer,
      );
    } else {
      _hadScrollSinceTimerStart = true;
    }
  }

  void _onHideTimer() {
    if (!mounted) {
      _hideTimer = null;
      return;
    }
    if (_hadScrollSinceTimerStart) {
      _hadScrollSinceTimerStart = false;
      _hideTimer = Timer(
        ExpressiveScrollbar.defaultIdleHideDelay,
        _onHideTimer,
      );
      return;
    }
    _hideTimer = null;
    _fadeController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final roleColors = ExpressiveColors.resolve(
      scheme,
      role: widget.role,
      variant: ExpressiveVariant.surface,
    );
    final resolvedIndicatorColor = widget.indicatorColor ?? roleColors.accent;
    final resolvedBackgroundColor =
        widget.backgroundColor ?? scheme.onSurface.withValues(alpha: 0.24);

    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification &&
                notification.dragDetails != null) {
              _flingTimer?.cancel();
              _stopTicker();
              if (widget.controller.hasClients) {
                _targetOffset = widget.controller.offset;
              }
            }
            return false;
          },
          child: widget.child,
        ),
        if (!widget.hideIndicator)
          Positioned.fill(
            child: IgnorePointer(
              child: FadeTransition(
                opacity: _fadeController,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _CircularScrollIndicatorPainter(
                      controller: widget.controller,
                      indicatorColor: resolvedIndicatorColor,
                      backgroundColor: resolvedBackgroundColor,
                      strokeWidth: widget.strokeWidth,
                      marginRight: widget.marginRight,
                      totalAngle: widget.totalAngle,
                      minThumbFraction: widget.minThumbFraction,
                      maxThumbFraction: widget.maxThumbFraction,
                      indicatorGap: widget.indicatorGap,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CircularScrollIndicatorPainter extends CustomPainter {
  const new({
    required this.controller,
    required this.indicatorColor,
    required this.backgroundColor,
    required this.strokeWidth,
    required this.marginRight,
    required this.totalAngle,
    required this.minThumbFraction,
    required this.maxThumbFraction,
    required this.indicatorGap,
  }) : super(repaint: controller);

  final ScrollController controller;
  final Color indicatorColor;
  final Color backgroundColor;
  final double? strokeWidth;
  final double marginRight;
  final double? totalAngle;
  final double minThumbFraction;
  final double maxThumbFraction;
  final double? indicatorGap;

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.positions.length != 1) return;
    final position = controller.position;
    if (!position.hasContentDimensions || !position.hasViewportDimension) {
      return;
    }

    final maxScrollExtent = position.maxScrollExtent;
    if (maxScrollExtent <= 0) return;

    final scrollPosition = position.pixels;
    final viewportDimension = position.viewportDimension;

    final diameter = min(size.width, size.height);
    final effectiveStrokeWidth =
        strokeWidth ??
        (diameter >= ExpressiveScrollbar.largeScreenBreakpoint
            ? ExpressiveScrollbar.defaultIndicatorWidthLarge
            : ExpressiveScrollbar.defaultIndicatorWidthSmall);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = max<double>(
      0,
      diameter / 2 - effectiveStrokeWidth / 2 - marginRight,
    );

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = effectiveStrokeWidth
      ..strokeCap = StrokeCap.round;

    final indicatorPaint = Paint()
      ..color = indicatorColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = effectiveStrokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = totalAngle != null
        ? totalAngle! * pi / 180
        : ExpressiveScrollbar.resolveDefaultSweepAngleRadians(
            diameter: diameter,
            marginRight: marginRight,
          );
    final startAngle = -sweepAngle / 2;

    final totalContentDimension = maxScrollExtent + viewportDimension;
    if (totalContentDimension <= 0) return;

    var indicatorSweepAngle =
        sweepAngle * (viewportDimension / totalContentDimension);

    indicatorSweepAngle = indicatorSweepAngle.clamp(
      sweepAngle * minThumbFraction,
      sweepAngle * maxThumbFraction,
    );

    // Apply Wear OS M3 ScrollIndicator overscroll shrink (10% max with
    // CubicBezierEasing(0, 0, 0.3, 1)).
    final overscrollPx = scrollPosition < position.minScrollExtent
        ? position.minScrollExtent - scrollPosition
        : (scrollPosition > maxScrollExtent
              ? scrollPosition - maxScrollExtent
              : 0.0);
    if (overscrollPx > 0 && viewportDimension > 0) {
      final overscrollFraction = (overscrollPx / viewportDimension).clamp(
        0.0,
        1.0,
      );
      final shrinkFraction =
          ExpressiveScrollbar.defaultOverscrollShrinkFraction *
          const Cubic(0, 0, 0.3, 1).transform(overscrollFraction);
      indicatorSweepAngle = max(
        0,
        indicatorSweepAngle - sweepAngle * shrinkFraction,
      );
    }

    final scrollRatio = (scrollPosition / maxScrollExtent).clamp(0.0, 1.0);

    final movableSweepAngle = sweepAngle - indicatorSweepAngle;
    final indicatorStartAngle = startAngle + (movableSweepAngle * scrollRatio);

    final gapSize = indicatorGap ?? ExpressiveScrollbar.defaultIndicatorGap;
    final gapAngle = radius > 0 ? (effectiveStrokeWidth + gapSize) / radius : 0;

    final topTrackSweep = (indicatorStartAngle - gapAngle) - startAngle;
    if (topTrackSweep > 0 && radius > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        topTrackSweep,
        false,
        backgroundPaint,
      );
    }

    if (radius > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        indicatorStartAngle,
        indicatorSweepAngle,
        false,
        indicatorPaint,
      );
    }

    final bottomTrackStartAngle =
        indicatorStartAngle + indicatorSweepAngle + gapAngle;
    final bottomTrackSweep = (startAngle + sweepAngle) - bottomTrackStartAngle;
    if (bottomTrackSweep > 0 && radius > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        bottomTrackStartAngle,
        bottomTrackSweep,
        false,
        backgroundPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CircularScrollIndicatorPainter oldDelegate) {
    return oldDelegate.controller != controller ||
        oldDelegate.indicatorColor != indicatorColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.marginRight != marginRight ||
        oldDelegate.totalAngle != totalAngle ||
        oldDelegate.minThumbFraction != minThumbFraction ||
        oldDelegate.maxThumbFraction != maxThumbFraction ||
        oldDelegate.indicatorGap != indicatorGap;
  }
}
