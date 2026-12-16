import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of buttons, compact buttons, loading buttons, image buttons,
/// placeholders, scrollbar, and scroll edge button.
class ButtonsShowcasePage extends StatefulWidget {
  const new({
    required this.seedColor,
    required this.onCycleTheme,
    required this.img,
    super.key,
  });

  final Color seedColor;
  final VoidCallback onCycleTheme;
  final ImageProvider img;

  @override
  State<ButtonsShowcasePage> createState() => _ButtonsShowcasePageState();
}

class _ButtonsShowcasePageState extends State<ButtonsShowcasePage> {
  final ScrollController _controller = ScrollController();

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
            padding: const EdgeInsets.fromLTRB(14, 24, 14, 72),
            children: [
              const ExpressiveListHeader(text: 'Buttons & Scroll'),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveButton(
                  label: 'Color: ${widget.seedColor.localizedName(context)}',
                  secondaryLabel: 'Filled · Tap to cycle',
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedPaintBoard),
                  variant: ExpressiveVariant.filled,
                  onPressed: widget.onCycleTheme,
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveButton(
                  label: 'Filled Variant',
                  secondaryLabel: 'Icon size 32 dp',
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedWorkoutRun),
                  iconSizePreset: ExpressiveButtonIconSize.large,
                  variant: ExpressiveVariant.filledVariant,
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveButton(
                  label: 'Tonal Button',
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedSmartWatch01,
                  ),
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveScrollItem(
                scrollController: _controller,
                child: ExpressiveButton(
                  label: 'Outlined Centered',
                  variant: ExpressiveVariant.outlined,
                  alignment: ExpressiveButtonAlignment.center,
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 6),
              ExpressiveButton(
                label: 'Child (No Background)',
                variant: ExpressiveVariant.child,
                onPressed: () {},
              ),
              const SizedBox(height: 8),
              const ExpressiveListSubHeader(
                text: 'Compact, Loading & Image',
                icon: HugeIcon(icon: HugeIcons.strokeRoundedFlash),
              ),
              Center(
                child: ExpressiveCompactButton(
                  label: 'Show more',
                  icon: const HugeIcon(
                    icon: HugeIcons.strokeRoundedArrowDown01,
                  ),
                  iconPosition: ExpressiveCompactIconPosition.trailing,
                  variant: ExpressiveVariant.filledVariant,
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 8),
              ExpressiveLoadingButton(
                label: 'Syncing watch...',
                secondaryLabel: 'Button-Loading',
                onPressed: () {},
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: ExpressiveLinearProgressIndicator.indeterminate(),
              ),
              const SizedBox(height: 8),
              ExpressiveImageButton(
                image: widget.img,
                label: 'Morning Mix',
                secondaryLabel: '24 tracks',
                height: 56,
                onPressed: () {},
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ExpressiveImageButton.round(
                    image: widget.img,
                    icon: const HugeIcon(icon: HugeIcons.strokeRoundedPlay),
                    sizePreset: ExpressiveIconButtonSize.small,
                    onPressed: () {},
                  ),
                  ExpressivePlaceholder.iconButton(
                    sizePreset: ExpressiveIconButtonSize.small,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const ExpressivePlaceholder.button(),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ExpressiveScrollEdgeButton(
            controller: _controller,
            label: 'Done',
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
