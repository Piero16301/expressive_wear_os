import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';

class ExpressiveWearOs {
  Future<String?> getPlatformVersion() {
    return ExpressiveWearOsPlatform.instance.getPlatformVersion();
  }
}
