import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Scroll', () {
    testWidgets(
      'ExpressiveScrollbar handles rotary scroll & ScrollEdgeButton',
      (tester) async {
        final original = ExpressiveWearOsPlatform.instance;
        final fake = FakeRotaryPlatform();
        ExpressiveWearOsPlatform.instance = fake;
        addTearDown(() async {
          ExpressiveWearOsPlatform.instance = original;
          await fake.dispose();
        });

        final controller = ScrollController();
        addTearDown(controller.dispose);
        var edgePressed = false;

        await tester.pumpWidget(
          wrapWatchApp(
            Stack(
              children: [
                ExpressiveScrollbar(
                  controller: controller,
                  child: ListView.builder(
                    controller: controller,
                    padding: const EdgeInsets.only(bottom: 64),
                    itemCount: 15,
                    itemBuilder: (_, i) => ExpressiveScrollItem(
                      scrollController: controller,
                      child: SizedBox(height: 44, child: Text('Item $i')),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ExpressiveScrollEdgeButton(
                    controller: controller,
                    label: 'More',
                    onPressed: () => edgePressed = true,
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Rotary scroll moves the list downward over several ticker frames.
        fake.controller.add(120);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }
        expect(controller.offset, greaterThan(0));
        await tester.pumpAndSettle();

        // Jump to bottom -> ExpressiveScrollEdgeButton appears & responds.
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(find.text('More'), findsOneWidget);
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        expect(edgePressed, isTrue);

        // Rotary past maxScrollExtent triggers limit haptic.
        fake.controller.add(100);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }
        expect(fake.haptics, contains(ExpressiveRotaryHapticType.limit));
      },
    );

    testWidgets(
      'ExpressiveScrollbar fling inertia, drag cancel & haptic variants',
      (tester) async {
        final original = ExpressiveWearOsPlatform.instance;
        final fake = FakeRotaryPlatform();
        ExpressiveWearOsPlatform.instance = fake;
        addTearDown(() async {
          ExpressiveWearOsPlatform.instance = original;
          await fake.dispose();
        });

        final c1 = ScrollController();
        final c2 = ScrollController();
        addTearDown(c1.dispose);
        addTearDown(c2.dispose);

        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              controller: c1,
              hapticFeedback: ExpressiveHapticFeedback.lightImpact,
              child: ListView.builder(
                controller: c1,
                itemCount: 30,
                itemBuilder: (_, i) => SizedBox(height: 40, child: Text('R$i')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Rapid rotary events trigger fling simulation after 40ms timeout.
        for (var i = 0; i < 4; i++) {
          fake.controller.add(60);
          await tester.pump(const Duration(milliseconds: 15));
        }
        await tester.pump(const Duration(milliseconds: 60));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }
        expect(c1.offset, greaterThan(0));

        // Touch drag interrupts rotary simulation cleanly.
        await tester.drag(find.byType(ListView), const Offset(0, 60));
        await tester.pumpAndSettle();

        // Swap controller directly in didUpdateWidget for both Scrollbar and
        // ScrollEdgeButton, with c2 scrolled to bottom so icon Opacity builds.
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              controller: c2,
              hideIndicator: true,
              hapticFeedback: ExpressiveHapticFeedback.none,
              child: ListView.builder(
                controller: c2,
                itemCount: 10,
                itemBuilder: (_, i) => SizedBox(height: 40, child: Text('B$i')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          wrapWatchApp(
            Stack(
              children: [
                ListView.builder(
                  controller: c1,
                  itemCount: 10,
                  itemBuilder: (_, i) =>
                      SizedBox(height: 40, child: Text('E$i')),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ExpressiveScrollEdgeButton(
                    controller: c1,
                    icon: const Icon(Icons.keyboard_arrow_up),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpWidget(
          wrapWatchApp(
            Stack(
              children: [
                ListView.builder(
                  controller: c2,
                  itemCount: 10,
                  itemBuilder: (_, i) =>
                      SizedBox(height: 40, child: Text('E$i')),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ExpressiveScrollEdgeButton(
                    controller: c2,
                    icon: const Icon(Icons.keyboard_arrow_up),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        );
        c2.jumpTo(c2.position.maxScrollExtent);
        await tester.pumpAndSettle();

        // Exercise remaining haptic feedback variants on a scrollable list.
        for (final haptic in [
          ExpressiveHapticFeedback.vibrate,
          ExpressiveHapticFeedback.mediumImpact,
          ExpressiveHapticFeedback.heavyImpact,
          ExpressiveHapticFeedback.selectionClick,
          ExpressiveHapticFeedback.none,
        ]) {
          await tester.pumpWidget(
            wrapWatchApp(
              ExpressiveScrollbar(
                controller: c1,
                hapticFeedback: haptic,
                child: ListView.builder(
                  controller: c1,
                  itemCount: 30,
                  itemBuilder: (_, i) =>
                      SizedBox(height: 40, child: Text('S$i')),
                ),
              ),
            ),
          );
          c1.jumpTo(100);
          fake.controller.add(100);
          await tester.pump(const Duration(milliseconds: 30));
        }

        // Non-scrollable list triggers non-rotaryTick limit haptic.
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              key: const ValueKey('non_scroll_limit'),
              controller: c1,
              hapticFeedback: ExpressiveHapticFeedback.lightImpact,
              child: ListView.builder(
                controller: c1,
                itemCount: 1,
                itemBuilder: (_, i) => SizedBox(height: 40, child: Text('O$i')),
              ),
            ),
          ),
        );
        fake.controller.add(40);
        await tester.pump();

        // Non-smooth scroll + limit haptic at 0.
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              key: const ValueKey('non_smooth'),
              controller: c1,
              enableSmoothScroll: false,
              child: ListView.builder(
                controller: c1,
                itemCount: 20,
                itemBuilder: (_, i) => SizedBox(height: 40, child: Text('N$i')),
              ),
            ),
          ),
        );
        c1.jumpTo(0);
        fake.controller.add(-40);
        await tester.pump();
        fake.controller.add(40);
        await tester.pump();

        // Smooth scroll: tracker edge cases, fling interrupt, min/max/isDone.
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              key: const ValueKey('smooth'),
              controller: c1,
              child: ListView.builder(
                controller: c1,
                itemCount: 80,
                itemBuilder: (_, i) => SizedBox(height: 40, child: Text('F$i')),
              ),
            ),
          ),
        );
        // Same-ms sample merge, sign flip, and >200ms real-time gap reset.
        fake.controller.add(30);
        fake.controller.add(30);
        await tester.pump(const Duration(milliseconds: 5));
        fake.controller.add(-20);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 220)),
        );

        Future<void> emitFlingEvents(double delta) async {
          for (var i = 0; i < 4; i++) {
            fake.controller.add(delta);
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 12)),
            );
            await tester.pump(const Duration(milliseconds: 12));
          }
        }

        // Gentle fling settles naturally (isDone).
        c1.jumpTo(100);
        await emitFlingEvents(45);
        await tester.pump(const Duration(milliseconds: 50));
        for (var i = 0; i < 60; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }

        // Interrupt active fling simulation with another rotary event, then
        // fling again in same direction to exercise carriedVelocity (line 424).
        c1.jumpTo(200);
        await emitFlingEvents(120);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pump(const Duration(milliseconds: 30));
        fake.controller.add(80);
        await emitFlingEvents(120);
        await tester.pump(const Duration(milliseconds: 50));
        for (var i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }

        // Null ballistic physics fallback (line 434) + route push during tick
        // (line 450).
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              key: const ValueKey('null_ballistic'),
              controller: c1,
              child: ListView.builder(
                controller: c1,
                physics: const _NullBallisticPhysics(),
                itemCount: 80,
                itemBuilder: (_, i) => SizedBox(height: 40, child: Text('P$i')),
              ),
            ),
          ),
        );
        c1.jumpTo(400);
        await emitFlingEvents(120);
        await tester.pump(const Duration(milliseconds: 50));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }

        // Fling into minScrollExtent (start far enough from 0).
        c1.jumpTo(600);
        await emitFlingEvents(-140);
        await tester.pump(const Duration(milliseconds: 50));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }

        // Fling into maxScrollExtent.
        c1.jumpTo(c1.position.maxScrollExtent - 600);
        await emitFlingEvents(140);
        await tester.pump(const Duration(milliseconds: 50));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }

        // Smooth-scroll settling to minScroll without fling (reset flag first).
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              key: const ValueKey('no_fling_limit'),
              controller: c1,
              enableFling: false,
              child: ListView.builder(
                controller: c1,
                itemCount: 30,
                itemBuilder: (_, i) => SizedBox(height: 40, child: Text('L$i')),
              ),
            ),
          ),
        );
        c1.jumpTo(100);
        fake.controller.add(10);
        await tester.pumpAndSettle();
        c1.jumpTo(10);
        fake.controller.add(-40);
        for (var i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }

        // Push route while ticker is active to hit _onTick inactive route.
        c1.jumpTo(100);
        fake.controller.add(60);
        await tester.pump();
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pumpAndSettle();

        // Inactive route ignores rotary events cleanly.
        fake.controller.add(40);
        await tester.pump();

        // Let 1500ms hide timer fire cleanly.
        await tester.pump(const Duration(milliseconds: 1600));
      },
    );

    testWidgets(
      'ExpressiveScrollItem anchors toward center and handles compact items',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          wrapWatchApp(
            ListView.builder(
              controller: controller,
              itemCount: 10,
              itemBuilder: (_, i) => ExpressiveScrollItem(
                key: ValueKey('item_$i'),
                scrollController: controller,
                child: SizedBox(height: 52, child: Text('Item $i')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Viewport is 240x240 (center at y = 120).
        // Scroll so item 4 (y = 208..260 -> center 234) is near center.
        controller.jumpTo(114);
        await tester.pump();

        Transform transformFor(int index) {
          final itemFinder = find.byKey(ValueKey('item_$index'));
          return tester.widget<Transform>(
            find
                .descendant(of: itemFinder, matching: find.byType(Transform))
                .first,
          );
        }

        // Centered item (item 4) has full scale (1.0).
        final centerTransform = transformFor(4);
        expect(centerTransform.transform.storage[0], closeTo(1.0, 0.02));

        // Upper-half item (item 2, above center) scales down (>= minScale 0.75)
        // and anchors toward bottomCenter (y > 0) to hug the center.
        final upperTransform = transformFor(2);
        final upperScale = upperTransform.transform.storage[0];
        expect(upperScale, lessThan(1.0));
        expect(upperScale, greaterThanOrEqualTo(0.75));
        expect((upperTransform.alignment! as Alignment).y, closeTo(1.0, 0.01));

        // Lower-half item (item 6, below center) scales down (>= minScale 0.75)
        // and anchors toward topCenter (y < 0) to hug the center.
        final lowerTransform = transformFor(6);
        final lowerScale = lowerTransform.transform.storage[0];
        expect(lowerScale, lessThan(1.0));
        expect(lowerScale, greaterThanOrEqualTo(0.75));
        expect((lowerTransform.alignment! as Alignment).y, closeTo(-1.0, 0.01));
      },
    );

    testWidgets(
      'ExpressiveScrollItem handles tall cards without premature shrink or '
      'jitter',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          wrapWatchApp(
            ListView.builder(
              controller: controller,
              itemCount: 6,
              itemBuilder: (_, i) => ExpressiveScrollItem(
                key: ValueKey('tall_$i'),
                scrollController: controller,
                child: SizedBox(height: 150, child: Text('Card $i')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final initialMaxExtent = controller.position.maxScrollExtent;

        // Scroll so Card 0 (0..150) has its bottom edge at y = 130 (still
        // crossing viewport center y = 120). It should remain at scale 1.0.
        controller.jumpTo(20);
        await tester.pump();

        final card0Transform = tester.widget<Transform>(
          find
              .descendant(
                of: find.byKey(const ValueKey('tall_0')),
                matching: find.byType(Transform),
              )
              .first,
        );
        expect(card0Transform.transform.storage[0], closeTo(1.0, 0.01));

        // Scroll further so Card 0 leaves the center (bottom at y = 30).
        // It should scale down smoothly without exceeding minScale (0.75) and
        // without changing maxScrollExtent (no scroll jitter).
        controller.jumpTo(120);
        await tester.pump();
        expect(controller.position.maxScrollExtent, equals(initialMaxExtent));

        final card0Shrunk = tester.widget<Transform>(
          find
              .descendant(
                of: find.byKey(const ValueKey('tall_0')),
                matching: find.byType(Transform),
              )
              .first,
        );
        final shrunkScale = card0Shrunk.transform.storage[0];
        expect(shrunkScale, lessThan(1.0));
        expect(shrunkScale, greaterThanOrEqualTo(0.75));
        expect((card0Shrunk.alignment! as Alignment).y, closeTo(1.0, 0.01));
      },
    );

    testWidgets('ExpressiveScrollItem supports minOpacity, curve, and '
        'anchorToCenter=false', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        wrapWatchApp(
          ListView.builder(
            controller: controller,
            itemCount: 10,
            itemBuilder: (_, i) => ExpressiveScrollItem(
              key: ValueKey('opt_$i'),
              scrollController: controller,
              minScale: 0.8,
              minOpacity: 0.5,
              curve: Curves.linear,
              anchorToCenter: false,
              child: SizedBox(height: 48, child: Text('Opt $i')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      controller.jumpTo(30);
      await tester.pump();

      // Edge item uses Opacity < 1.0 and Alignment.center when anchorToCenter
      // is false.
      final edgeFinder = find.byKey(const ValueKey('opt_0'));
      final edgeTransform = tester.widget<Transform>(
        find.descendant(of: edgeFinder, matching: find.byType(Transform)).first,
      );
      expect(edgeTransform.alignment, equals(Alignment.center));
      expect(edgeTransform.transform.storage[0], greaterThanOrEqualTo(0.8));
      expect(edgeTransform.transform.storage[0], lessThan(1.0));

      final edgeOpacity = tester.widget<Opacity>(
        find.descendant(of: edgeFinder, matching: find.byType(Opacity)).first,
      );
      expect(edgeOpacity.opacity, lessThan(1.0));
      expect(edgeOpacity.opacity, greaterThanOrEqualTo(0.5));
    });

    testWidgets(
      'ExpressiveScrollEdgeButton propagates direction and large size',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          wrapWatchApp(
            Stack(
              children: [
                ListView.builder(
                  controller: controller,
                  padding: const EdgeInsets.only(bottom: 84),
                  itemCount: 10,
                  itemBuilder: (_, i) =>
                      SizedBox(height: 44, child: Text('Row $i')),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ExpressiveScrollEdgeButton(
                    controller: controller,
                    size: ExpressiveEdgeButtonSize.large,
                    direction: Axis.vertical,
                    label: 'List view',
                    iconData: Icons.list,
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();

        final textRect = tester.getRect(find.text('List view'));
        final iconRect = tester.getRect(find.byIcon(Icons.list));
        expect(textRect.top, lessThan(iconRect.top));

        final edgeSize = tester.getSize(find.byType(ExpressiveEdgeButton));
        expect(edgeSize.height, equals(70));
        expect(
          edgeSize.width,
          greaterThanOrEqualTo(ExpressiveEdgeButtonSize.large.minWidth),
        );
      },
    );
  });
}

class _NullBallisticPhysics extends ClampingScrollPhysics {
  const new({super.parent});

  @override
  _NullBallisticPhysics applyTo(ScrollPhysics? ancestor) =>
      _NullBallisticPhysics(parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) => null;
}
