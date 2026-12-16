import 'package:pigeon/pigeon.dart';

// This file is where you define the interface between Dart code and host
// platform code. After editing this file, run
//   dart run pigeon --input pigeon/messages.dart
// to re-generate all of the output files.
//
// If you add new platforms to your plugin, add the corresponding output
// options in the PigeonOptions below.
//
// To learn more about Pigeon, see https://pub.dev/packages/pigeon.

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'expressive_wear_os',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut:
        'android/src/main/kotlin/com/pmorales/expressive_wear_os/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.pmorales.expressive_wear_os'),
  ),
)
/// Native Wear OS rotary haptic feedback types.
enum ExpressiveRotaryHapticType {
  /// Subtle detent click during rotary scrolling (`ROTARY_SCROLL_TICK`).
  tick,

  /// Boundary feedback when scroll reaches its limit (`ROTARY_SCROLL_LIMIT`).
  limit,

  /// Axis detent click (`ROTARY_SCROLL_AXIS_TICK`).
  axisTick,
}

/// Native Wear OS / Material 3 Expressive UI haptic feedback types.
enum ExpressiveHapticType {
  /// Crisp, subtle mechanical tick (`HapticFeedbackConstants.CLOCK_TICK`).
  clockTick,

  /// Toggle switched on (`HapticFeedbackConstants.TOGGLE_ON`, API 34+).
  toggleOn,

  /// Toggle switched off (`HapticFeedbackConstants.TOGGLE_OFF`, API 34+).
  toggleOff,

  /// Contextual selection click (`HapticFeedbackConstants.CONTEXT_CLICK`).
  contextClick,

  /// Step/segment tick on sliders & steppers (`SEGMENT_FREQUENT_TICK`, API 34+).
  segmentFrequentTick,

  /// Boundary reached on sliders & steppers (`GESTURE_END`, API 30+).
  gestureEnd,

  /// Gesture threshold crossed, e.g. SwipeToReveal
  /// (`GESTURE_THRESHOLD_ACTIVATE`, API 34+).
  gestureThresholdActivate,

  /// Long press confirmation (`HapticFeedbackConstants.LONG_PRESS`).
  longPress,

  /// Positive confirmation (`HapticFeedbackConstants.CONFIRM`, API 30+).
  confirm,

  /// Error / rejection feedback (`HapticFeedbackConstants.REJECT`, API 30+).
  reject,
}

@HostApi()
abstract class ExpressiveWearOsPluginApi {
  /// Returns the system version of the host platform.
  String getPlatformVersion();

  /// Triggers a native Wear OS rotary haptic feedback effect.
  void performRotaryHaptic(ExpressiveRotaryHapticType type);

  /// Triggers a native Wear OS / Material 3 Expressive UI haptic feedback
  /// effect.
  void performHaptic(ExpressiveHapticType type);
}
