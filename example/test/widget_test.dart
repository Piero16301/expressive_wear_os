import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Wear OS example renders all 14 components across tiles and cycles theme',
    (tester) async {
      // Simulate a 225x225 dp Wear OS watch viewport.
      tester.view.physicalSize = const Size(225, 225);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const ExpressiveWearExampleApp());
      await tester.pumpAndSettle();

      // Page 1: Scrollable workouts page with ExpressiveScrollbar & ScrollItem
      expect(find.byType(ExpressiveScrollbar), findsOneWidget);
      expect(find.byType(ExpressiveScrollItem), findsWidgets);

      final foundTypes = <Type>{ExpressiveScrollbar, ExpressiveScrollItem};

      // Scroll to the bottom of Page 1 to reveal ExpressiveScrollEdgeButton.
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      if (find.byType(ExpressiveScrollEdgeButton).evaluate().isNotEmpty) {
        foundTypes.add(ExpressiveScrollEdgeButton);
      }

      const componentTypes = <Type>[
        ExpressiveTileScaffold,
        ExpressiveTileHeader,
        ExpressiveGraphDataCard,
        ExpressiveBottomLabel,
        ExpressiveButton,
        ExpressiveEdgeButton,
        ExpressiveButtonGroup,
        ExpressiveIconButton,
        ExpressiveTextButton,
        ExpressiveDataCard,
        ExpressiveAvatarButton,
        ExpressiveImageButton,
        ExpressiveTitleCard,
        ExpressiveAppCard,
        ExpressiveChart,
        ExpressiveArcProgressIndicator,
        ExpressiveScrollbar,
        ExpressiveScrollItem,
        ExpressiveScrollEdgeButton,
      ];

      // Swipe through the remaining 11 watch tiles.
      for (var page = 0; page < 11; page++) {
        await tester.fling(find.byType(PageView), const Offset(-180, 0), 1000);
        await tester.pumpAndSettle();
        if (page == 0) {
          // Page 2 (Steps): verify theme cycling works.
          expect(find.text('Theme: Purple (tap)'), findsOneWidget);
          await tester.tap(find.text('Theme: Purple (tap)'));
          await tester.pumpAndSettle();
          expect(find.text('Theme: Sage (tap)'), findsOneWidget);
        }
        for (final type in componentTypes) {
          if (find.byType(type).evaluate().isNotEmpty) {
            foundTypes.add(type);
          }
        }
      }

      for (final type in componentTypes) {
        expect(foundTypes, contains(type), reason: '$type should be showcased');
      }
    },
  );
}
