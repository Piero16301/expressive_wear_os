import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of [ExpressiveScrollItem] with compact 52 dp buttons/toggles and
/// taller 120–160 dp cards to verify smooth edge-anchored scaling.
class ScrollShowcasePage extends StatefulWidget {
  const new({super.key});

  @override
  State<ScrollShowcasePage> createState() => _ScrollShowcasePageState();
}

class _ScrollShowcasePageState extends State<ScrollShowcasePage> {
  final ScrollController _controller = ScrollController();
  bool _alwaysOn = true;
  bool _haptics = true;
  int _selectedMode = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ExpressiveScrollbar(
          controller: _controller,
          child: ListView(
            controller: _controller,
            padding: const EdgeInsets.fromLTRB(14, 24, 14, 88),
            children: [
              const ExpressiveListHeader(text: 'Scroll Scaling'),
              const ExpressiveListSubHeader(text: 'Compact Items (52 dp)'),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveButton(
                  label: 'Quick Workout',
                  secondaryLabel: 'Start outdoor run',
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedWorkoutRun),
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveSwitchButton(
                  label: 'Always-On Display',
                  checked: _alwaysOn,
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedSmartWatch01,
                  ),
                  onCheckedChange: (v) => setState(() => _alwaysOn = v),
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveSwitchButton(
                  label: 'Crown Haptics',
                  checked: _haptics,
                  onCheckedChange: (v) => setState(() => _haptics = v),
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveRadioButton(
                  label: 'Balanced Mode',
                  selected: _selectedMode == 0,
                  onSelected: () => setState(() => _selectedMode = 0),
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveRadioButton(
                  label: 'Battery Saver',
                  selected: _selectedMode == 1,
                  onSelected: () => setState(() => _selectedMode = 1),
                ),
              ),
              const SizedBox(height: 10),
              const ExpressiveListSubHeader(text: 'Tall Cards (120–160 dp)'),
              ExpressiveScrollItem(
                scrollController: _controller,
                minOpacity: 0.65,
                child: SizedBox(
                  height: 128,
                  child: ExpressiveTitleCard(
                    title: 'Morning Summary',
                    subtitle: '7h 42m sleep · 94% recovery',
                    time: '8:15',
                    icon: const HugeIcon(icon: HugeIcons.strokeRoundedSun03),
                    onTap: () {},
                  ),
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                minOpacity: 0.65,
                child: SizedBox(
                  height: 148,
                  child: ExpressiveAppCard(
                    appName: 'Messages',
                    appIcon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedBubbleChat,
                    ),
                    time: '2m',
                    title: 'Alex',
                    body: 'Meet at the track at 6:30 PM for intervals?',
                    variant: ExpressiveVariant.outlined,
                    onTap: () {},
                  ),
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                minOpacity: 0.65,
                child: SizedBox(
                  height: 140,
                  child: ExpressiveCard(
                    onTap: () {},
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ExpressiveBodyText(
                          'Weekly Goal',
                          textAlign: TextAlign.center,
                          padding: EdgeInsets.zero,
                        ),
                        SizedBox(height: 4),
                        ExpressiveCaptionText(
                          '4 of 5 active days completed',
                          textAlign: TextAlign.center,
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ExpressiveScrollEdgeButton(
            controller: _controller,
            size: ExpressiveEdgeButtonSize.large,
            direction: Axis.vertical,
            label: 'List view',
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedMenu01),
            onPressed: () {
              _controller.animateTo(
                0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
              );
            },
          ),
        ),
      ],
    );
  }
}
