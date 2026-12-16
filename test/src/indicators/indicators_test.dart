import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Indicators', () {
    testWidgets('ExpressiveLevelIndicator renders all sizes, edges, disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWatchApp(
          const Stack(
            fit: StackFit.expand,
            children: [
              ExpressiveLevelIndicator(
                value: 0.7,
                sizePreset: ExpressiveLevelIndicatorSize.long,
                animate: false,
              ),
              ExpressiveLevelIndicator(
                value: 0.3,
                sizePreset: ExpressiveLevelIndicatorSize.short,
                onLeftEdge: true,
                enabled: false,
                animate: false,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveLevelIndicator), findsNWidgets(2));
    });

    testWidgets('ExpressiveLinearProgressIndicator small, large & disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWatchApp(
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExpressiveLinearProgressIndicator(progress: 0.4, animate: false),
              SizedBox(height: 8),
              ExpressiveLinearProgressIndicator(
                progress: 1,
                sizePreset: ExpressiveLinearProgressSize.large,
                animate: false,
              ),
              SizedBox(height: 8),
              ExpressiveLinearProgressIndicator(
                progress: 0,
                enabled: false,
                animate: false,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveLinearProgressIndicator), findsNWidgets(3));

      // Update animated progress to exercise TweenAnimationBuilder & repaint.
      await tester.pumpWidget(
        wrapWatchApp(
          // Non-const calls exercise runtime constructor coverage.
          // ignore: prefer_const_constructors
          Center(child: ExpressiveLinearProgressIndicator(progress: 0.2)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pumpWidget(
        wrapWatchApp(
          const Center(child: ExpressiveLinearProgressIndicator(progress: 0.8)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 30));
    });

    testWidgets('ExpressiveLinearProgressIndicator indeterminate mode animates '
        'and transitions cleanly', (tester) async {
      // Default constructor without progress & non-const .indeterminate().
      final nonConstIndeterminate =
          // Non-const call exercises runtime constructor coverage.
          // ignore: prefer_const_constructors
          ExpressiveLinearProgressIndicator.indeterminate(
            sizePreset: ExpressiveLinearProgressSize.large,
          );
      await tester.pumpWidget(
        wrapWatchApp(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ExpressiveLinearProgressIndicator(semanticLabel: 'Loading'),
              const SizedBox(height: 8),
              nonConstIndeterminate,
            ],
          ),
        ),
      );

      final widgets = tester
          .widgetList<ExpressiveLinearProgressIndicator>(
            find.byType(ExpressiveLinearProgressIndicator),
          )
          .toList();
      expect(widgets, hasLength(2));
      expect(widgets[0].isIndeterminate, isTrue);
      expect(widgets[1].isIndeterminate, isTrue);
      expect(widgets[1].showStopIndicator, isFalse);

      // Advance through multiple phases of the 1800ms indeterminate sweep.
      for (final deltaMs in [0, 300, 400, 500, 400, 200]) {
        await tester.pump(Duration(milliseconds: deltaMs));
      }

      // Static / disabled indeterminate variants settle with no active ticker,
      // and re-enabling restarts the repeating animation.
      await tester.pumpWidget(
        wrapWatchApp(
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExpressiveLinearProgressIndicator.indeterminate(animate: false),
              SizedBox(height: 8),
              ExpressiveLinearProgressIndicator.indeterminate(enabled: false),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveLinearProgressIndicator), findsNWidgets(2));

      await tester.pumpWidget(
        wrapWatchApp(
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExpressiveLinearProgressIndicator.indeterminate(),
              SizedBox(height: 8),
              ExpressiveLinearProgressIndicator.indeterminate(),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      // Dynamic transition: indeterminate -> determinate -> indeterminate
      // with updated indeterminateDuration.
      await tester.pumpWidget(
        wrapWatchApp(
          const Center(
            child: ExpressiveLinearProgressIndicator.indeterminate(
              semanticLabel: 'Syncing',
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getSemantics(find.bySemanticsLabel('Syncing')).value, '');

      await tester.pumpWidget(
        wrapWatchApp(
          const Center(
            child: ExpressiveLinearProgressIndicator(
              progress: 0.4,
              animate: false,
              semanticLabel: 'Syncing',
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Syncing')).value,
        '40%',
      );

      await tester.pumpWidget(
        wrapWatchApp(
          const Center(
            child: ExpressiveLinearProgressIndicator(
              indeterminateDuration: Duration(milliseconds: 1200),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // RTL directionality support for both determinate and indeterminate.
      await tester.pumpWidget(
        wrapWatchApp(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExpressiveLinearProgressIndicator.indeterminate(animate: false),
                SizedBox(height: 8),
                ExpressiveLinearProgressIndicator(
                  progress: 0.5,
                  animate: false,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveLinearProgressIndicator), findsNWidgets(2));
    });

    testWidgets('ExpressivePageIndicator renders horizontal & vertical', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWatchApp(
          const Stack(
            fit: StackFit.expand,
            children: [
              ExpressivePageIndicator(pageCount: 8, currentPage: 3.5),
              ExpressivePageIndicator(
                pageCount: 4,
                currentPage: 1,
                position: ExpressivePageIndicatorPosition.verticalRight,
              ),
              ExpressivePageIndicator(
                pageCount: 4,
                currentPage: 2,
                position: ExpressivePageIndicatorPosition.verticalLeft,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressivePageIndicator), findsNWidgets(3));

      // Single page + updating all shouldRepaint properties.
      await tester.pumpWidget(
        wrapWatchApp(
          // Non-const call exercises runtime constructor coverage.
          // ignore: prefer_const_constructors
          ExpressivePageIndicator(pageCount: 1, currentPage: 0),
        ),
      );
      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressivePageIndicator(
            pageCount: 1,
            currentPage: 0,
            position: ExpressivePageIndicatorPosition.verticalRight,
          ),
        ),
      );
      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressivePageIndicator(
            pageCount: 1,
            currentPage: 0,
            position: ExpressivePageIndicatorPosition.verticalRight,
            selectedColor: Colors.red,
          ),
        ),
      );
      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressivePageIndicator(
            pageCount: 1,
            currentPage: 0,
            position: ExpressivePageIndicatorPosition.verticalRight,
            selectedColor: Colors.red,
            unselectedColor: Colors.grey,
          ),
        ),
      );
      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressivePageIndicator(
            pageCount: 1,
            currentPage: 0,
            position: ExpressivePageIndicatorPosition.verticalRight,
            selectedColor: Colors.red,
            unselectedColor: Colors.grey,
            dotSize: 8,
          ),
        ),
      );
      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressivePageIndicator(
            pageCount: 1,
            currentPage: 0,
            position: ExpressivePageIndicatorPosition.verticalRight,
            selectedColor: Colors.red,
            unselectedColor: Colors.grey,
            dotSize: 8,
            margin: 12,
          ),
        ),
      );
      await tester.pump();
    });

    testWidgets(
      'ExpressivePageIndicator auto-hides after delay and reappears on move',
      (tester) async {
        await tester.pumpWidget(
          wrapWatchApp(
            const ExpressivePageIndicator(pageCount: 5, currentPage: 0),
          ),
        );

        AnimatedOpacity opacityWidget() =>
            tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));

        expect(opacityWidget().opacity, 1.0);

        // After hideDelay (1500ms), indicator fades out.
        await tester.pump(const Duration(milliseconds: 1600));
        expect(opacityWidget().opacity, 0.0);

        // Moving to another page makes it visible again.
        await tester.pumpWidget(
          wrapWatchApp(
            const ExpressivePageIndicator(pageCount: 5, currentPage: 1),
          ),
        );
        expect(opacityWidget().opacity, 1.0);

        // Disabling autoHide keeps it permanently visible.
        await tester.pumpWidget(
          wrapWatchApp(
            const ExpressivePageIndicator(
              pageCount: 5,
              currentPage: 1,
              autoHide: false,
              showBackground: false,
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 3));
        expect(opacityWidget().opacity, 1.0);

        // Smooth fractional sliding across > maxVisibleDots pages (no bounce).
        for (final page in [0.0, 2.25, 3.0, 3.5, 4.0, 7.5, 10.0]) {
          await tester.pumpWidget(
            wrapWatchApp(
              ExpressivePageIndicator(
                pageCount: 11,
                currentPage: page,
                autoHide: false,
              ),
            ),
          );
          await tester.pump();
        }
      },
    );

    testWidgets(
      'ExpressivePageIndicator rotary navigation respects enableRotary',
      (tester) async {
        final original = ExpressiveWearOsPlatform.instance;
        final fake = FakeRotaryPlatform();
        ExpressiveWearOsPlatform.instance = fake;
        addTearDown(() async {
          ExpressiveWearOsPlatform.instance = original;
          await fake.dispose();
        });

        final controller = PageController();
        addTearDown(controller.dispose);
        var currentPage = 0.0;
        final reported = <int>[];

        Widget buildHarness({
          required bool enableRotary,
          bool invertRotary = false,
        }) {
          return wrapWatchApp(
            hapticFeedback: true,
            StatefulBuilder(
              builder: (context, setState) => Stack(
                fit: StackFit.expand,
                children: [
                  PageView(
                    controller: controller,
                    onPageChanged: (i) => setState(() => currentPage = i + 0.0),
                    children: const [
                      Center(child: Text('P0')),
                      Center(child: Text('P1')),
                      Center(child: Text('P2')),
                    ],
                  ),
                  ExpressivePageIndicator(
                    pageCount: 3,
                    currentPage: currentPage,
                    controller: controller,
                    enableRotary: enableRotary,
                    invertRotary: invertRotary,
                    onPageChanged: reported.add,
                  ),
                ],
              ),
            ),
          );
        }

        // Default enableRotary=false ignores rotary input.
        await tester.pumpWidget(buildHarness(enableRotary: false));
        fake.controller.add(40);
        await tester.pumpAndSettle();
        expect(controller.page, 0);
        expect(reported, isEmpty);
        expect(fake.haptics, isEmpty);

        // enableRotary=true navigates pages & triggers tick/limit haptics.
        await tester.pumpWidget(buildHarness(enableRotary: true));
        // At lower bound (0), negative step triggers limit haptic.
        fake.controller.add(-40);
        await tester.pumpAndSettle();
        expect(fake.haptics.last, ExpressiveRotaryHapticType.limit);

        // Positive step advances from 0 -> 1 with tick haptic.
        fake.controller.add(40);
        await tester.pumpAndSettle();
        expect(controller.page?.round(), 1);
        expect(reported, [1]);
        expect(fake.haptics.last, ExpressiveRotaryHapticType.tick);

        // Inverted rotary reverses direction (positive step rewinds 1 -> 0).
        await tester.pumpWidget(
          buildHarness(enableRotary: true, invertRotary: true),
        );
        fake.controller.add(40);
        await tester.pumpAndSettle();
        expect(controller.page?.round(), 0);
        expect(reported, [1, 0]);

        // autoHide: true -> wait for fade-out -> autoHide: false restores
        // visibility.
        await tester.pumpWidget(
          wrapWatchApp(
            const ExpressivePageIndicator(pageCount: 3, currentPage: 0),
          ),
        );
        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpWidget(
          wrapWatchApp(
            const ExpressivePageIndicator(
              pageCount: 3,
              currentPage: 0,
              autoHide: false,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // rotary step without controller uses currentPage.
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressivePageIndicator(
              pageCount: 3,
              currentPage: 1,
              autoHide: false,
              enableRotary: true,
              onPageChanged: reported.add,
            ),
          ),
        );
        await tester.pumpAndSettle();
        fake.controller.add(40);
        await tester.pumpAndSettle();
        expect(reported.last, 2);
      },
    );
  });
}
