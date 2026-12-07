import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os_example/main.dart';
import 'package:expressive_wear_os_example/src/pages/pages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Wear OS example renders modular pages, theme/l10n switcher, and models',
    (tester) async {
      tester.view.physicalSize = const Size(225, 225);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const ExpressiveWearExampleApp());
      await tester.pump(const Duration(milliseconds: 300));

      // Page 1: ButtonsShowcasePage
      expect(find.byType(ButtonsShowcasePage), findsOneWidget);
      expect(find.byType(ExpressiveScrollbar), findsOneWidget);
      expect(find.byType(ExpressiveScrollItem), findsWidgets);
      expect(find.text('Color: Teal'), findsOneWidget);

      await tester.tap(find.text('Color: Teal'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Color: Green'), findsOneWidget);

      // Page 2: ThemeAndLocalizationPage
      await tester.fling(find.byType(PageView), const Offset(-180, 0), 1000);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ThemeAndLocalizationPage), findsOneWidget);
      expect(find.text('Theme & L10n'), findsOneWidget);

      // Switch to Light theme mode
      await tester.ensureVisible(find.text('Light'));
      await tester.tap(find.text('Light'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );

      // Page 3: ModelsShowcasePage
      await tester.fling(find.byType(PageView), const Offset(-180, 0), 1000);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ModelsShowcasePage), findsOneWidget);
      expect(find.text('Shared Models'), findsOneWidget);
      expect(find.text('Pixel Watch 3'), findsOneWidget);

      // Jump through all remaining pages to ensure every page renders cleanly.
      final pageController = tester
          .widget<PageView>(find.byType(PageView))
          .controller!;
      for (var page = 3; page < 12; page++) {
        pageController.jumpToPage(page);
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(ScrollShowcasePage), findsOneWidget);
    },
  );
}
