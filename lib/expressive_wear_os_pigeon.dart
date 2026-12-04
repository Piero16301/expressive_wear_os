import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:flutter/foundation.dart';

/// An implementation of [ExpressiveWearOsPlatform] that uses Pigeon, for
/// non-web platforms.
class PigeonExpressiveWearOs extends ExpressiveWearOsPlatform {
  /// Creates a new plugin implementation instance.
  new({@visibleForTesting ExpressiveWearOsPluginApi? api})
    : _hostApi = api ?? ExpressiveWearOsPluginApi();

  final ExpressiveWearOsPluginApi _hostApi;

  @override
  Future<String?> getPlatformVersion() async {
    return await _hostApi.getPlatformVersion();
  }
}
