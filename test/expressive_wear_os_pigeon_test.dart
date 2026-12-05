import 'package:expressive_wear_os/expressive_wear_os_pigeon.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('getPlatformVersion', () async {
    final api = FakeExpressiveWearOsPluginApi(platformVersion: '42');
    final plugin = PigeonExpressiveWearOs(api: api);

    expect(await plugin.getPlatformVersion(), '42');
  });

  test('performRotaryHaptic forwards haptic type', () async {
    final api = FakeExpressiveWearOsPluginApi(platformVersion: '42');
    final plugin = PigeonExpressiveWearOs(api: api);

    await plugin.performRotaryHaptic(type: ExpressiveRotaryHapticType.limit);
    expect(api.lastHapticType, ExpressiveRotaryHapticType.limit);
  });
}

/// Fake implementation of the Pigeon API that provides a pre-set response.
class FakeExpressiveWearOsPluginApi implements ExpressiveWearOsPluginApi {
  new({required this.platformVersion});

  final String platformVersion;
  ExpressiveRotaryHapticType? lastHapticType;

  @override
  Future<String> getPlatformVersion() async {
    return platformVersion;
  }

  @override
  Future<void> performRotaryHaptic(ExpressiveRotaryHapticType type) async {
    lastHapticType = type;
  }

  @override
  // Required by the generated Pigeon API interface.
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // Required by the generated Pigeon API interface.
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';
}
