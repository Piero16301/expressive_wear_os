import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// The spring motion tokens used by the components.
///
/// Spatial springs animate position, size, scale and corner radius and may
/// overshoot. Effects springs animate colors and opacity and never
/// overshoot. Defaults to the Material 3 Expressive motion scheme.
@immutable
class ExpressiveMotion {
  /// Creates a set of motion tokens.
  const new({
    this.fastSpatial = Springs.expressiveFastSpatial,
    this.defaultSpatial = Springs.expressiveDefaultSpatial,
    this.slowSpatial = Springs.expressiveSlowSpatial,
    this.fastEffects = Springs.expressiveFastEffects,
    this.defaultEffects = Springs.expressiveDefaultEffects,
    this.pressedScale = 0.95,
    this.shapeMorphDuration = const Duration(milliseconds: 300),
  });

  /// The Material 3 standard motion scheme, with minimal bounce.
  const new standard({
    this.pressedScale = 0.97,
    this.shapeMorphDuration = const Duration(milliseconds: 250),
  }) : fastSpatial = Springs.standardFastSpatial,
       defaultSpatial = Springs.standardDefaultSpatial,
       slowSpatial = Springs.standardSlowSpatial,
       fastEffects = Springs.standardFastEffects,
       defaultEffects = Springs.standardDefaultEffects;

  /// Default duration for fast spring transitions.
  static const Duration fastDuration = Duration(milliseconds: 220);

  /// Default duration for standard spring transitions.
  static const Duration defaultDuration = Duration(milliseconds: 350);

  /// Spring for small elements, e.g. press feedback.
  final SpringDescription fastSpatial;

  /// Spring for most spatial changes, e.g. shape morphs.
  final SpringDescription defaultSpatial;

  /// Spring for large elements, e.g. chart transitions.
  final SpringDescription slowSpatial;

  /// Spring for quick color and opacity changes.
  final SpringDescription fastEffects;

  /// Spring for color and opacity changes.
  final SpringDescription defaultEffects;

  /// The scale applied to pressable components while pressed.
  final double pressedScale;

  /// Duration of shape and color morphing transitions on interactive surfaces.
  final Duration shapeMorphDuration;

  /// Returns a copy of these tokens with the given fields replaced.
  ExpressiveMotion copyWith({
    SpringDescription? fastSpatial,
    SpringDescription? defaultSpatial,
    SpringDescription? slowSpatial,
    SpringDescription? fastEffects,
    SpringDescription? defaultEffects,
    double? pressedScale,
    Duration? shapeMorphDuration,
  }) {
    return ExpressiveMotion(
      fastSpatial: fastSpatial ?? this.fastSpatial,
      defaultSpatial: defaultSpatial ?? this.defaultSpatial,
      slowSpatial: slowSpatial ?? this.slowSpatial,
      fastEffects: fastEffects ?? this.fastEffects,
      defaultEffects: defaultEffects ?? this.defaultEffects,
      pressedScale: pressedScale ?? this.pressedScale,
      shapeMorphDuration: shapeMorphDuration ?? this.shapeMorphDuration,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ExpressiveMotion &&
        _sameSpring(other.fastSpatial, fastSpatial) &&
        _sameSpring(other.defaultSpatial, defaultSpatial) &&
        _sameSpring(other.slowSpatial, slowSpatial) &&
        _sameSpring(other.fastEffects, fastEffects) &&
        _sameSpring(other.defaultEffects, defaultEffects) &&
        other.pressedScale == pressedScale &&
        other.shapeMorphDuration == shapeMorphDuration;
  }

  @override
  int get hashCode => Object.hash(
    _springHash(fastSpatial),
    _springHash(defaultSpatial),
    _springHash(slowSpatial),
    _springHash(fastEffects),
    _springHash(defaultEffects),
    pressedScale,
    shapeMorphDuration,
  );

  static bool _sameSpring(SpringDescription a, SpringDescription b) =>
      a.mass == b.mass && a.stiffness == b.stiffness && a.damping == b.damping;

  static int _springHash(SpringDescription s) =>
      Object.hash(s.mass, s.stiffness, s.damping);
}

/// A [Curve] that follows a [SpringDescription], so springs can be used with
/// implicit animations such as [TweenAnimationBuilder].
///
/// Pair it with [duration] to get the time the spring needs to settle.
/// Underdamped springs return values outside of `[0, 1]` (overshoot).
class ExpressiveSpringCurve extends Curve {
  /// Creates a curve that follows [spring].
  const new(this.spring);

  /// The spring the curve follows.
  final SpringDescription spring;

  static final Map<(double, double, double), double> _settleCache = {};

  double get _settleSeconds {
    final key = (spring.mass, spring.stiffness, spring.damping);
    return _settleCache.putIfAbsent(key, () {
      final simulation = SpringSimulation(spring, 0, 1, 0);
      const step = 1 / 240;
      var time = 0.0;
      while (!simulation.isDone(time) && time < 5) {
        time += step;
      }
      return time == 0 ? step : time;
    });
  }

  /// The time the spring needs to settle.
  Duration get duration =>
      Duration(microseconds: (_settleSeconds * 1000000).round());

  @override
  double transformInternal(double t) {
    final simulation = SpringSimulation(spring, 0, 1, 0);
    return simulation.x(t * _settleSeconds);
  }

  @override
  double transform(double t) {
    if (t == 1) return 1;
    return transformInternal(t);
  }
}
