import 'dart:async';
import 'dart:typed_data';

import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

Finder findHugeIcon(List<List<dynamic>> icon) {
  return find.byWidgetPredicate((w) => w is HugeIcon && w.icon == icon);
}

final Uint8List kTestPngBytes = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

Widget wrapWatchApp(
  Widget child, {
  Size size = const Size(240, 240),
  Locale? locale,
  bool hapticFeedback = false,
}) {
  return MaterialApp(
    locale: locale,
    theme: ExpressiveWearTheme.buildThemeData(
      tokens: ExpressiveWearTheme(hapticFeedback: hapticFeedback),
    ),
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: Scaffold(
        body: Center(
          child: SizedBox(width: size.width, height: size.height, child: child),
        ),
      ),
    ),
  );
}

class FakeRotaryPlatform extends ExpressiveWearOsPlatform
    with MockPlatformInterfaceMixin {
  final StreamController<double> controller =
      StreamController<double>.broadcast();
  final List<ExpressiveRotaryHapticType> haptics = [];
  final List<ExpressiveHapticType> uiHaptics = [];

  @override
  Future<String?> getPlatformVersion() async => 'WearOS Test';

  @override
  Stream<double> get rotaryScrollEvents => controller.stream;

  @override
  Future<void> performRotaryHaptic({
    ExpressiveRotaryHapticType type = ExpressiveRotaryHapticType.tick,
  }) async {
    haptics.add(type);
  }

  @override
  Future<void> performHaptic({required ExpressiveHapticType type}) async {
    uiHaptics.add(type);
  }

  Future<void> dispose() => controller.close();
}
