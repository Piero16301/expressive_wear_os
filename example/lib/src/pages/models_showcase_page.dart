import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of the cross-app models [AppDeviceInfo] and [AppPackageInfo],
/// demonstrating `toJson()`, `fromJson()`, `copyWith()`, and value equality.
class ModelsShowcasePage extends StatefulWidget {
  const new({super.key});

  @override
  State<ModelsShowcasePage> createState() => _ModelsShowcasePageState();
}

class _ModelsShowcasePageState extends State<ModelsShowcasePage> {
  final ScrollController _controller = ScrollController();

  AppDeviceInfo _deviceInfo = const AppDeviceInfo(
    id: 'wear-pixel-watch-3',
    platform: 'wearos',
    versionRelease: '15',
    osBuild: 35,
    securityPatch: '2026-11-05',
    model: 'Pixel Watch 3',
    brand: 'Google',
    architecture: 'arm64-v8a',
    processor: 'Snapdragon W5 Gen 1',
    cpuCores: 4,
    physicalRamMb: 2048,
    availableRamMb: 1120,
    isLowRamDevice: false,
    isPhysicalDevice: true,
  );

  AppPackageInfo _packageInfo = AppPackageInfo(
    appName: 'Expressive Wear Demo',
    version: '1.0.0',
    buildNumber: '42',
    updateTime: DateTime.utc(2026, 12, 6, 7),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deviceRoundTrip = AppDeviceInfo.fromJson(_deviceInfo.toJson());
    final packageRoundTrip = AppPackageInfo.fromJson(_packageInfo.toJson());

    return ExpressiveScrollbar(
      controller: _controller,
      child: ListView(
        controller: _controller,
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 38),
        children: [
          const ExpressiveListHeader(text: 'Shared Models'),

          // AppDeviceInfo
          const ExpressiveListSubHeader(
            text: 'AppDeviceInfo',
            icon: HugeIcon(icon: HugeIcons.strokeRoundedSmartWatch01),
          ),
          ExpressiveAppCard(
            appName: '${_deviceInfo.brand} · ${_deviceInfo.platform}',
            appIcon: const HugeIcon(icon: HugeIcons.strokeRoundedCpu),
            time: 'API ${_deviceInfo.osBuild}',
            title: _deviceInfo.model ?? _deviceInfo.id,
            body:
                '${_deviceInfo.architecture} · ${_deviceInfo.cpuCores} cores\n'
                'RAM: ${_deviceInfo.availableRamMb}/'
                '${_deviceInfo.physicalRamMb} MB\n'
                'JSON round-trip ==: ${deviceRoundTrip == _deviceInfo}',
          ),
          const SizedBox(height: 6),
          ExpressiveCompactButton(
            label: 'Simulate RAM update',
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedRefresh),
            variant: ExpressiveVariant.filledVariant,
            onPressed: () {
              setState(() {
                final nextRam = (_deviceInfo.availableRamMb ?? 1024) - 128;
                _deviceInfo = _deviceInfo.copyWith(
                  availableRamMb: nextRam < 256 ? 1536 : nextRam,
                );
              });
            },
          ),
          const SizedBox(height: 10),

          // AppPackageInfo
          const ExpressiveListSubHeader(
            text: 'AppPackageInfo',
            icon: HugeIcon(icon: HugeIcons.strokeRoundedPackage),
          ),
          ExpressiveAppCard(
            appName: 'v${_packageInfo.version}+${_packageInfo.buildNumber}',
            appIcon: const HugeIcon(icon: HugeIcons.strokeRoundedGridView),
            time: _packageInfo.updateTime.toIso8601String().substring(0, 10),
            title: _packageInfo.appName,
            body: 'JSON round-trip ==: ${packageRoundTrip == _packageInfo}',
            variant: ExpressiveVariant.outlined,
          ),
          const SizedBox(height: 6),
          ExpressiveCompactButton(
            label: 'Bump build (+1)',
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedAdd01),
            onPressed: () {
              setState(() {
                final nextBuild =
                    (int.tryParse(_packageInfo.buildNumber) ?? 0) + 1;
                _packageInfo = _packageInfo.copyWith(
                  buildNumber: '$nextBuild',
                  updateTime: DateTime.now().toUtc(),
                );
              });
            },
          ),
        ],
      ),
    );
  }
}
