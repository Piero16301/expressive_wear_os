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

@HostApi()
abstract class ExpressiveWearOsPluginApi {
  /// Returns the system version of the host platform.
  String getPlatformVersion();

  /// Triggers a native Wear OS rotary haptic feedback effect.
  void performRotaryHaptic(ExpressiveRotaryHapticType type);
}
