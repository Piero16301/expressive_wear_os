import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// An implementation of [ExpressiveWearOsPlatform] that uses Pigeon and an
/// [EventChannel] for Wear OS rotary input, for non-web platforms.
class PigeonExpressiveWearOs extends ExpressiveWearOsPlatform {
  /// Creates a new plugin implementation instance.
  new({
    @visibleForTesting ExpressiveWearOsPluginApi? api,
    @visibleForTesting EventChannel? rotaryEventChannel,
  }) : _hostApi = api ?? ExpressiveWearOsPluginApi(),
       _rotaryChannel =
           rotaryEventChannel ??
           const EventChannel('expressive_wear_os/rotary');

  final ExpressiveWearOsPluginApi _hostApi;
  final EventChannel _rotaryChannel;
  Stream<double>? _rotaryScrollEvents;

  @override
  Future<String?> getPlatformVersion() => _hostApi.getPlatformVersion();

  @override
  Stream<double> get rotaryScrollEvents {
    _rotaryScrollEvents ??= _rotaryChannel.receiveBroadcastStream().map(
      (dynamic event) => (event as num).toDouble(),
    );
    return _rotaryScrollEvents!;
  }

  @override
  Future<void> performRotaryHaptic({
    ExpressiveRotaryHapticType type = ExpressiveRotaryHapticType.tick,
  }) async {
    try {
      await _hostApi.performRotaryHaptic(type);
    } on PlatformException catch (e) {
      debugPrint('Error performing rotary haptic feedback: $e');
    } on MissingPluginException {
      // Safe no-op in widget tests or platforms without native implementation.
    }
  }

  @override
  Future<void> performHaptic({required ExpressiveHapticType type}) async {
    try {
      await _hostApi.performHaptic(type);
    } on PlatformException catch (e) {
      debugPrint('Error performing UI haptic feedback: $e');
    } on MissingPluginException {
      // Safe no-op in widget tests or platforms without native implementation.
    }
  }
}
