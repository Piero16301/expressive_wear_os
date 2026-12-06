import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of circular segmented/overflow progress indicators and linear
/// progress indicators.
class IndicatorsAndProgressPage extends StatefulWidget {
  const new({super.key});

  @override
  State<IndicatorsAndProgressPage> createState() =>
      _IndicatorsAndProgressPageState();
}

class _IndicatorsAndProgressPageState extends State<IndicatorsAndProgressPage> {
  double _progress = 0.72;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ExpressiveArcProgressIndicator.fullScreen(
          progress: _progress,
          segments: 8,
          allowOverflow: true,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExpressiveArcProgressIndicator(
                progress: _progress,
                segments: 6,
                allowOverflow: true,
                size: 58,
                child: const HugeIcon(icon: HugeIcons.strokeRoundedFire),
              ),
              const SizedBox(height: 10),
              ExpressiveLinearProgressIndicator(
                progress: _progress.clamp(0.0, 1.0),
                sizePreset: ExpressiveLinearProgressSize.large,
              ),
              const SizedBox(height: 8),
              ExpressiveCompactButton(
                label: '${(_progress * 100).round()}% (+25%)',
                variant: ExpressiveVariant.filledVariant,
                onPressed: () {
                  setState(() {
                    _progress = _progress >= 1.25 ? 0.25 : _progress + 0.25;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
