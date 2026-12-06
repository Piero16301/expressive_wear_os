import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Cards', () {
    testWidgets('ExpressiveCard & ExpressiveCardMedia layouts render', (
      tester,
    ) async {
      final img = MemoryImage(kTestPngBytes);
      var tapped = false;

      await tester.pumpWidget(
        wrapWatchApp(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveCard(
                  backgroundImage: img,
                  onTap: () => tapped = true,
                  child: const Text('BgCard'),
                ),
                ExpressiveCardMedia(images: [img]),
                ExpressiveCardMedia(
                  images: [img, img],
                  layout: ExpressiveCardGalleryLayout.twoColumns,
                ),
                ExpressiveCardMedia(
                  images: [img, img, img],
                  layout: ExpressiveCardGalleryLayout.mosaic,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('BgCard'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('ExpressiveTitleCard all 3 layouts + AppCard + DataCards', (
      tester,
    ) async {
      final img = MemoryImage(kTestPngBytes);
      await tester.pumpWidget(
        wrapWatchApp(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveTitleCard(
                  title: 'Standard',
                  subtitle: 'Sub',
                  time: 'Now',
                  iconData: Icons.star,
                  mediaImages: [img, img],
                  galleryLayout: ExpressiveCardGalleryLayout.twoColumns,
                ),
                const ExpressiveTitleCard(
                  title: 'TimeBottom',
                  subtitle: 'Body',
                  time: '5m',
                  layout: ExpressiveTitleCardLayout.timeAtBottom,
                ),
                const ExpressiveTitleCard(
                  title: 'InlineTime',
                  subtitle: 'Body',
                  time: '2m',
                  layout: ExpressiveTitleCardLayout.inlineTime,
                  variant: ExpressiveVariant.outlined,
                ),
                const ExpressiveAppCard(
                  appName: 'Mail',
                  appIconData: Icons.mail,
                  time: '1m',
                  title: 'Inbox',
                  body: 'Hello',
                ),
                const ExpressiveDataCard(
                  title: 'HR',
                  value: '142',
                  unit: 'bpm',
                  iconData: Icons.favorite,
                ),
                const ExpressiveDataCard(
                  title: 'Alarm',
                  value: '07:00',
                  size: ExpressiveDataCardSize.large,
                ),
                const ExpressiveGraphDataCard(
                  value: '8,000',
                  subtitle: '2,000 left',
                  progress: 0.8,
                  iconData: Icons.directions_walk,
                ),
                // Non-const calls exercise runtime constructor & edge branches.
                // ignore: prefer_const_constructors
                ExpressiveAppCard(title: 'TimeOnly', time: '3m'),
                // Non-const call exercises runtime constructor coverage.
                // ignore: prefer_const_constructors
                ExpressiveDataCard(value: '99', selected: true),
                // Non-const call exercises runtime constructor coverage.
                // ignore: prefer_const_constructors
                ExpressiveGraphDataCard(value: '100', progress: 1),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Standard'), findsOneWidget);
      expect(find.text('TimeBottom'), findsOneWidget);
      expect(find.text('InlineTime'), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);
      expect(find.text('142'), findsOneWidget);
      expect(find.text('8,000'), findsOneWidget);
    });
  });
}
