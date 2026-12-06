import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Layout', () {
    testWidgets('ExpressiveTileScaffold, Header & BottomLabel render', (
      tester,
    ) async {
      var bottomTapped = false;
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveTileScaffold(
            clipRound: true,
            header: const ExpressiveTileHeader(
              iconData: Icons.bolt,
              title: 'Energy',
            ),
            body: const Center(child: Text('Body')),
            bottom: ExpressiveBottomLabel(
              label: 'Goal',
              value: '100%',
              iconData: Icons.flag,
              onTap: () => bottomTapped = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('100%'));
      await tester.pumpAndSettle();
      expect(find.text('Energy'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
      expect(bottomTapped, isTrue);
    });

    testWidgets('ExpressiveButtonGroup grid, asymmetric & responsive', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWatchApp(
          size: const Size(200, 200),
          ExpressiveButtonGroup.responsive(
            smallItems: [
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: 'S1', onPressed: () {}),
              ),
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: 'S2', onPressed: () {}),
              ),
            ],
            largeItems: [
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: 'L1', onPressed: () {}),
              ),
            ],
          ),
        ),
      );
      expect(find.text('S1'), findsOneWidget);
      expect(find.text('L1'), findsNothing);

      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveButtonGroup.asymmetric(
            primary: ExpressiveIconButton(
              iconData: Icons.play_arrow,
              onPressed: () {},
            ),
            secondary: [
              ExpressiveIconButton(iconData: Icons.skip_next, onPressed: () {}),
              ExpressiveIconButton(
                iconData: Icons.skip_previous,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      expect(find.byIcon(Icons.skip_next), findsOneWidget);

      // Multi-row grid with expandHeight: false & trailing primary asymmetric.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveButtonGroup(
            maxItemsPerRow: 2,
            expandHeight: false,
            items: [
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: '1', onPressed: () {}),
              ),
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: '2', onPressed: () {}),
              ),
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: '3', onPressed: () {}),
              ),
            ],
          ),
        ),
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveButtonGroup.asymmetric(
            primaryOnLeft: false,
            primary: ExpressiveIconButton(
              iconData: Icons.check,
              onPressed: () {},
            ),
            secondary: [
              ExpressiveIconButton(iconData: Icons.close, onPressed: () {}),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.check), findsOneWidget);

      // Multi-row grid with expandHeight: true + small-screen
      // ExpressiveTileHeader hiding title + unbounded LayoutBuilder constraints
      // in ExpressiveTileScaffold.
      await tester.pumpWidget(
        wrapWatchApp(
          size: const Size(200, 200),
          ExpressiveButtonGroup(
            maxItemsPerRow: 2,
            items: [
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: 'A', onPressed: () {}),
              ),
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: 'B', onPressed: () {}),
              ),
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(label: 'C', onPressed: () {}),
              ),
            ],
          ),
        ),
      );
      expect(find.text('A'), findsOneWidget);

      await tester.pumpWidget(
        wrapWatchApp(
          size: const Size(200, 200),
          // Non-const call exercises runtime constructor coverage.
          // ignore: prefer_const_constructors
          ExpressiveTileHeader(
            title: 'HiddenSmall',
            iconData: Icons.bolt,
            showTitleOnSmallScreen: false,
          ),
        ),
      );
      expect(find.text('HiddenSmall'), findsNothing);

      await tester.pumpWidget(
        wrapWatchApp(
          const OverflowBox(
            maxWidth: double.infinity,
            child: ExpressiveTileScaffold(
              body: SizedBox(width: 100, height: 100, child: Text('Unbounded')),
            ),
          ),
        ),
      );
      expect(find.text('Unbounded'), findsOneWidget);
    });
  });
}
