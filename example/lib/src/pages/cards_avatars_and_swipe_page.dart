import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of cards, avatars, and swipe-to-reveal actions.
class CardsAvatarsAndSwipePage extends StatefulWidget {
  const new({
    required this.img1,
    required this.img2,
    required this.img3,
    super.key,
  });

  final ImageProvider img1;
  final ImageProvider img2;
  final ImageProvider img3;

  @override
  State<CardsAvatarsAndSwipePage> createState() =>
      _CardsAvatarsAndSwipePageState();
}

class _CardsAvatarsAndSwipePageState extends State<CardsAvatarsAndSwipePage> {
  final ScrollController _controller = ScrollController();
  String _swipeStatus = 'Swipe left on card below';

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
          const ExpressiveListHeader(text: 'Cards & Swipe'),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ExpressiveAvatar.image(image: widget.img1, size: 36),
              const ExpressiveAvatar.icon(
                icon: HugeIcon(icon: HugeIcons.strokeRoundedUser),
                size: 36,
              ),
              const ExpressiveAvatar.monogram(initials: 'PM', size: 36),
              const ExpressiveAvatar.placeholder(size: 36),
            ],
          ),
          const SizedBox(height: 8),
          ExpressiveCaptionText(_swipeStatus, textAlign: TextAlign.center),
          ExpressiveSwipeToReveal(
            primaryAction: ExpressiveSwipeToRevealAction(
              icon: HugeIcons.strokeRoundedDelete02,
              label: 'Delete',
              onPressed: () => setState(() => _swipeStatus = 'Deleted!'),
            ),
            secondaryAction: ExpressiveSwipeToRevealAction(
              icon: HugeIcons.strokeRoundedArchive01,
              role: ExpressiveColorRole.secondary,
              variant: ExpressiveVariant.filledVariant,
              onPressed: () => setState(() => _swipeStatus = 'Archived!'),
            ),
            child: ExpressiveTitleCard(
              title: 'Title Card + Icon',
              subtitle: 'Swipe left for 2 actions',
              time: 'Now',
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedMail01),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 6),
          ExpressiveTitleCard(
            title: 'Gallery Mosaic',
            subtitle: '3 photos attached',
            time: '5m',
            layout: ExpressiveTitleCardLayout.inlineTime,
            mediaImages: [widget.img1, widget.img2, widget.img3],
            galleryLayout: ExpressiveCardGalleryLayout.mosaic,
            onTap: () {},
          ),
          const SizedBox(height: 6),
          ExpressiveAppCard(
            appName: 'Messages',
            appIcon: const HugeIcon(icon: HugeIcons.strokeRoundedBubbleChat),
            time: '2m',
            title: 'Alex',
            body: 'Ready for the 5K run?',
            variant: ExpressiveVariant.outlined,
            onTap: () {},
          ),
          const SizedBox(height: 6),
          const ExpressiveCard(
            child: ExpressiveBodyText(
              'Generic ExpressiveCard container',
              textAlign: TextAlign.center,
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 6),
          const ExpressivePlaceholder.card(variant: ExpressiveVariant.outlined),
        ],
      ),
    );
  }
}
