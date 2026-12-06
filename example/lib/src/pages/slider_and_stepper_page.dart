import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of segmented slider and full-screen stepper.
class SliderAndStepperPage extends StatefulWidget {
  const new({super.key});

  @override
  State<SliderAndStepperPage> createState() => _SliderAndStepperPageState();
}

class _SliderAndStepperPageState extends State<SliderAndStepperPage> {
  double _segmented = 0.6;
  double _volume = 60;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ExpressiveListSubHeader(
            text: 'Segmented Slider',
            textAlign: TextAlign.center,
            padding: EdgeInsets.only(bottom: 6),
          ),
          ExpressiveSlider(
            value: _segmented,
            segments: 5,
            enableRotary: true,
            onChanged: (v) => setState(() => _segmented = v),
          ),
          const SizedBox(height: 10),
          ExpressiveCompactButton(
            label: 'Open Stepper (${_volume.round()}%)',
            iconData: Icons.volume_up,
            variant: ExpressiveVariant.filled,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StatefulBuilder(
                    builder: (ctx, setModalState) => Scaffold(
                      body: ExpressiveStepper(
                        value: _volume,
                        buttonFilled: true,
                        onChanged: (v) {
                          setModalState(() => _volume = v);
                          setState(() => _volume = v);
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.volume_up, size: 22),
                            Text('${_volume.round()}%'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
