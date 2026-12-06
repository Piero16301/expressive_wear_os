import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of Time (12h AM/PM), Timer (HH:MM:SS), and Date (3-step) pickers.
class PickersShowcasePage extends StatefulWidget {
  const new({super.key});

  @override
  State<PickersShowcasePage> createState() => _PickersShowcasePageState();
}

class _PickersShowcasePageState extends State<PickersShowcasePage> {
  String _picked = 'Choose a picker';

  void _openPicker(Widget picker) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => Scaffold(
          backgroundColor: Theme.of(ctx).scaffoldBackgroundColor,
          body: SafeArea(child: picker),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ExpressiveCaptionText(
              _picked,
              textAlign: TextAlign.center,
              padding: const EdgeInsets.only(bottom: 6),
            ),
            ExpressiveButton(
              label: 'Time (12h AM/PM)',
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedClock01),
              variant: ExpressiveVariant.filledVariant,
              onPressed: () => _openPicker(
                ExpressiveTimePicker(
                  mode: ExpressiveTimePickerMode.time12h,
                  onConfirm: (h, m, _) {
                    Navigator.of(context).pop();
                    setState(
                      () => _picked =
                          'Time: ${h.toString().padLeft(2, '0')}:'
                          '${m.toString().padLeft(2, '0')}',
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 6),
            ExpressiveButton(
              label: 'Timer (HH:MM:SS)',
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedTimer02),
              onPressed: () => _openPicker(
                ExpressiveTimePicker.timer(
                  onConfirm: (h, m, s) {
                    Navigator.of(context).pop();
                    setState(
                      () => _picked =
                          'Timer: ${h.toString().padLeft(2, '0')}:'
                          '${m.toString().padLeft(2, '0')}:'
                          '${s.toString().padLeft(2, '0')}',
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 6),
            ExpressiveButton(
              label: 'Date (3 steps)',
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedCalendar03),
              variant: ExpressiveVariant.outlined,
              onPressed: () => _openPicker(
                ExpressiveDatePicker(
                  onConfirm: (d) {
                    Navigator.of(context).pop();
                    setState(
                      () => _picked = 'Date: ${d.year}-${d.month}-${d.day}',
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
