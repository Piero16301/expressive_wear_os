import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_pigeon.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockExpressiveWearOsPlatform
    with MockPlatformInterfaceMixin
    implements ExpressiveWearOsPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.syncValue('42');

  @override
  Stream<double> get rotaryScrollEvents => const Stream.empty();

  @override
  Future<void> performRotaryHaptic({
    ExpressiveRotaryHapticType type = ExpressiveRotaryHapticType.tick,
  }) async {}

  @override
  Future<void> performHaptic({required ExpressiveHapticType type}) async {}
}

void main() {
  final initialPlatform = ExpressiveWearOsPlatform.instance;

  test('PigeonExpressiveWearOs is the default instance', () {
    expect(initialPlatform, isInstanceOf<PigeonExpressiveWearOs>());
  });

  test('getPlatformVersion', () async {
    final expressiveWearOsPlugin = ExpressiveWearOs();
    final fakePlatform = MockExpressiveWearOsPlatform();
    ExpressiveWearOsPlatform.instance = fakePlatform;

    expect(await expressiveWearOsPlugin.getPlatformVersion(), '42');
  });
}
