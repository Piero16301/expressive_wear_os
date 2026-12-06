import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of toggle buttons and selection controls (Switch, Checkbox, Radio).
class SelectionAndTogglesPage extends StatefulWidget {
  const new({super.key});

  @override
  State<SelectionAndTogglesPage> createState() =>
      _SelectionAndTogglesPageState();
}

class _SelectionAndTogglesPageState extends State<SelectionAndTogglesPage> {
  final ScrollController _controller = ScrollController();
  bool _micOn = true;
  bool _dnd = false;
  bool _wifi = true;
  bool _autoDetect = true;
  int _radioIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExpressiveScrollbar(
      controller: _controller,
      child: ListView(
        controller: _controller,
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 34),
        children: [
          const ExpressiveListHeader(text: 'Toggles & Selection'),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ExpressiveIconToggleButton(
                checked: _micOn,
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedMicOff01),
                checkedIcon: const HugeIcon(icon: HugeIcons.strokeRoundedMic01),
                onCheckedChange: (v) => setState(() => _micOn = v),
              ),
              ExpressiveTextToggleButton(
                label: 'DND',
                checked: _dnd,
                style: ExpressiveToggleButtonStyle.secondary,
                onCheckedChange: (v) => setState(() => _dnd = v),
              ),
              ExpressiveIconButton(
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedSettings01),
                sizePreset: ExpressiveIconButtonSize.small,
                variant: ExpressiveVariant.outlined,
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: 8),
          ExpressiveSwitchButton(
            label: 'Wi-Fi',
            secondaryLabel: _wifi ? 'Connected (Split)' : 'Off',
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedWifi01),
            checked: _wifi,
            onCheckedChange: (v) => setState(() => _wifi = v),
            onSplitTap: () => setState(() => _wifi = !_wifi),
          ),
          const SizedBox(height: 6),
          ExpressiveCheckboxButton(
            label: 'Auto-detect',
            secondaryLabel: 'Workouts',
            checked: _autoDetect,
            onCheckedChange: (v) => setState(() => _autoDetect = v),
          ),
          const SizedBox(height: 6),
          ExpressiveRadioButton(
            label: 'Metric (km)',
            selected: _radioIndex == 0,
            onSelected: () => setState(() => _radioIndex = 0),
          ),
          const SizedBox(height: 6),
          ExpressiveRadioButton(
            label: 'Imperial (mi)',
            selected: _radioIndex == 1,
            onSelected: () => setState(() => _radioIndex = 1),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ExpressiveSwitch(
                checked: _wifi,
                onCheckedChange: (v) => setState(() => _wifi = v),
              ),
              ExpressiveCheckbox(
                checked: _autoDetect,
                onCheckedChange: (v) => setState(() => _autoDetect = v),
              ),
              ExpressiveRadio(
                selected: _radioIndex == 0,
                onSelected: () => setState(() => _radioIndex = 0),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
