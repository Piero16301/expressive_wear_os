import 'package:expressive_wear_os/expressive_wear_os_pigeon.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

abstract class ExpressiveWearOsPlatform extends PlatformInterface {
  /// Constructs a ExpressiveWearOsPlatform.
  new() : super(token: _token);

  static final Object _token = Object();

  static ExpressiveWearOsPlatform _instance = PigeonExpressiveWearOs();

  /// The instance of [ExpressiveWearOsPlatform] to use.
  ///
  /// Defaults to [PigeonExpressiveWearOs].
  static ExpressiveWearOsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [ExpressiveWearOsPlatform] when
  /// they register themselves.
  static set instance(ExpressiveWearOsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  /// Stream of Wear OS rotary encoder scroll deltas in logical pixels.
  Stream<double> get rotaryScrollEvents {
    throw UnimplementedError('rotaryScrollEvents has not been implemented.');
  }

  /// Triggers a native Wear OS rotary haptic feedback effect.
  Future<void> performRotaryHaptic({
    ExpressiveRotaryHapticType type = ExpressiveRotaryHapticType.tick,
  }) {
    throw UnimplementedError('performRotaryHaptic() has not been implemented.');
  }

  /// Triggers a native Wear OS / Material 3 Expressive UI haptic feedback effect.
  Future<void> performHaptic({required ExpressiveHapticType type}) {
    throw UnimplementedError('performHaptic() has not been implemented.');
  }
}
