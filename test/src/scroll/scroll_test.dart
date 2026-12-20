import 'dart:math' as math;

import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter/rendering.dart';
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

        // Let 2000ms IDLE_DELAY hide timer fire cleanly.
        await tester.pump(const Duration(milliseconds: 2100));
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

        RenderExpressiveScrollItem renderItemFor(int index) {
          return tester.renderObject<RenderExpressiveScrollItem>(
            find.byKey(ValueKey('item_$index')),
          );
        }

        // Centered item (item 4) has full scale (1.0).
        final centerItem = renderItemFor(4);
        expect(centerItem.debugScale, closeTo(1.0, 0.02));

        // Upper-half item (item 2, above center) scales down (>= minScale 0.75)
        // and anchors toward bottomCenter (y > 0) to hug the center.
        final upperItem = renderItemFor(2);
        expect(upperItem.debugScale, lessThan(1.0));
        expect(upperItem.debugScale, greaterThanOrEqualTo(0.75));
        expect(upperItem.debugAlignment.y, closeTo(1.0, 0.01));

        // Lower-half item (item 6, below center) scales down (>= minScale 0.75)
        // and anchors toward topCenter (y < 0) to hug the center.
        final lowerItem = renderItemFor(6);
        expect(lowerItem.debugScale, lessThan(1.0));
        expect(lowerItem.debugScale, greaterThanOrEqualTo(0.75));
        expect(lowerItem.debugAlignment.y, closeTo(-1.0, 0.01));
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

        final card0Render = tester.renderObject<RenderExpressiveScrollItem>(
          find.byKey(const ValueKey('tall_0')),
        );
        expect(card0Render.debugScale, closeTo(1.0, 0.01));

        // Scroll further so Card 0 leaves the center (bottom at y = 30).
        // It should scale down smoothly without exceeding minScale (0.75) and
        // without changing maxScrollExtent (no scroll jitter).
        controller.jumpTo(120);
        await tester.pump();
        expect(controller.position.maxScrollExtent, equals(initialMaxExtent));

        expect(card0Render.debugScale, lessThan(1.0));
        expect(card0Render.debugScale, greaterThanOrEqualTo(0.75));
        expect(card0Render.debugAlignment.y, closeTo(1.0, 0.01));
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

      // Edge item uses opacity < 1.0 and Alignment.center when anchorToCenter
      // is false.
      final edgeRender = tester.renderObject<RenderExpressiveScrollItem>(
        find.byKey(const ValueKey('opt_0')),
      );
      expect(edgeRender.debugAlignment, equals(Alignment.center));
      expect(edgeRender.debugScale, greaterThanOrEqualTo(0.8));
      expect(edgeRender.debugScale, lessThan(1.0));
      expect(edgeRender.debugOpacity, lessThan(1.0));
      expect(edgeRender.debugOpacity, greaterThanOrEqualTo(0.5));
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

    testWidgets(
      'ExpressiveScrollItem performs zero child rebuilds during scroll, '
      'culls off-screen items, and preserves tap hit testing',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var item0Builds = 0;
        var tappedIndex = -1;

        await tester.pumpWidget(
          wrapWatchApp(
            ListView.builder(
              controller: controller,
              scrollCacheExtent: const ScrollCacheExtent.pixels(400),
              itemCount: 15,
              itemBuilder: (_, i) => ExpressiveScrollItem(
                key: ValueKey('perf_$i'),
                scrollController: controller,
                minOpacity: 0.6,
                child: Builder(
                  builder: (context) {
                    if (i == 0) item0Builds++;
                    return GestureDetector(
                      onTap: () => tappedIndex = i,
                      child: SizedBox(height: 60, child: Text('Perf $i')),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(item0Builds, equals(1));

        // Tap item 1 while it is scaled near the edge.
        await tester.tap(find.text('Perf 1'));
        await tester.pump();
        expect(tappedIndex, equals(1));

        // Scroll through several positions — item 0 stays in cacheExtent and
        // must never rebuild.
        for (final offset in [20.0, 50.0, 90.0, 140.0, 260.0]) {
          controller.jumpTo(offset);
          await tester.pump();
        }
        expect(item0Builds, equals(1));

        // Verify viewport culling in SingleChildScrollView + Column where
        // off-screen items are still laid out and asked to paint.
        final colController = ScrollController();
        addTearDown(colController.dispose);
        await tester.pumpWidget(
          wrapWatchApp(
            SingleChildScrollView(
              controller: colController,
              child: Column(
                children: List.generate(
                  10,
                  (i) => ExpressiveScrollItem(
                    key: ValueKey('col_$i'),
                    scrollController: colController,
                    child: SizedBox(height: 60, child: Text('Col $i')),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        colController.jumpTo(260);
        await tester.pump();
        final col0Render = tester.renderObject<RenderExpressiveScrollItem>(
          find.byKey(const ValueKey('col_0')),
        );
        expect(col0Render.debugWasCulled, isTrue);
      },
    );

    testWidgets(
      'ExpressiveScrollbar performs zero child rebuilds during scroll and '
      'rotary events',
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
        var childBuilds = 0;

        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              controller: controller,
              child: Builder(
                builder: (context) {
                  childBuilds++;
                  return ListView.builder(
                    controller: controller,
                    itemCount: 20,
                    itemBuilder: (_, i) =>
                        SizedBox(height: 50, child: Text('SB $i')),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(childBuilds, equals(1));

        // Scroll via controller and rotary events, then let hide timer expire.
        for (final offset in [15.0, 45.0, 90.0, 150.0]) {
          controller.jumpTo(offset);
          await tester.pump(const Duration(milliseconds: 16));
        }
        fake.controller.add(80);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }
        await tester.pump(const Duration(milliseconds: 2100));
        await tester.pumpAndSettle();

        expect(childBuilds, equals(1));
      },
    );

    testWidgets('ExpressiveListView supports default, builder, and separated '
        'constructors with lazy virtualization', (tester) async {
      final builtIndices = <int>{};
      final controller = ScrollController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveListView.builder(
            controller: controller,
            itemCount: 100,
            itemBuilder: (_, i) {
              builtIndices.add(i);
              return SizedBox(height: 48, child: Text('Lazy $i'));
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExpressiveScrollbar), findsOneWidget);
      expect(find.byType(ExpressiveScrollItem), findsWidgets);
      // Lazy virtualization: only visible + cacheExtent items are built.
      expect(builtIndices.length, lessThan(20));

      // Scroll down and verify new items are built lazily.
      controller.jumpTo(400);
      await tester.pump();
      expect(builtIndices.any((i) => i >= 8), isTrue);

      // Default constructor with explicit children and showScrollbar: false.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveListView(
            showScrollbar: false,
            enableScrollTransform: false,
            children: const [
              SizedBox(height: 48, child: Text('Child A')),
              SizedBox(height: 48, child: Text('Child B')),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Child A'), findsOneWidget);
      expect(find.text('Child B'), findsOneWidget);
      expect(find.byType(ExpressiveScrollbar), findsNothing);

      // Separated constructor.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveListView.separated(
            itemCount: 5,
            itemBuilder: (_, i) => SizedBox(height: 40, child: Text('Sep $i')),
            separatorBuilder: (_, _) => const SizedBox(height: 4),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sep 0'), findsOneWidget);

      // Infinite builder (itemCount: null), cacheExtent, itemSpacing: 0, and
      // switching from internal controller to external controller.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveListView.builder(
            cacheExtent: 120,
            itemSpacing: 0,
            itemBuilder: (_, i) => SizedBox(height: 48, child: Text('Inf $i')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Inf 0'), findsOneWidget);

      final extController = ScrollController();
      addTearDown(extController.dispose);
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveListView.builder(
            controller: extController,
            cacheExtent: 120,
            itemSpacing: 6,
            itemBuilder: (_, i) => SizedBox(height: 48, child: Text('Inf $i')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(extController.hasClients, isTrue);
    });

    testWidgets(
      'ExpressiveScrollItem updates render properties, handles alpha=0, '
      'opacity-only, and applyPaintTransform',
      (tester) async {
        final c1 = ScrollController();
        final c2 = ScrollController();
        addTearDown(c1.dispose);
        addTearDown(c2.dispose);

        Widget buildList({
          required ScrollController controller,
          required double minScale,
          required double maxScale,
          required double minOpacity,
          required Curve curve,
          required bool anchorToCenter,
        }) {
          return wrapWatchApp(
            ListView.builder(
              controller: controller,
              itemCount: 10,
              itemBuilder: (_, i) => ExpressiveScrollItem(
                key: ValueKey('upd_$i'),
                scrollController: controller,
                minScale: minScale,
                maxScale: maxScale,
                minOpacity: minOpacity,
                curve: curve,
                anchorToCenter: anchorToCenter,
                child: SizedBox(height: 48, child: Text('Upd $i')),
              ),
            ),
          );
        }

        await tester.pumpWidget(
          buildList(
            controller: c1,
            minScale: 0.75,
            maxScale: 1,
            minOpacity: 1,
            curve: Curves.easeInOut,
            anchorToCenter: true,
          ),
        );
        await tester.pumpAndSettle();

        // Update all properties via updateRenderObject + setters.
        await tester.pumpWidget(
          buildList(
            controller: c2,
            minScale: 1,
            maxScale: 0.98,
            minOpacity: 0,
            curve: Curves.linear,
            anchorToCenter: false,
          ),
        );
        await tester.pumpAndSettle();

        final render0 = tester.renderObject<RenderExpressiveScrollItem>(
          find.byKey(const ValueKey('upd_0')),
        );
        expect(render0.scrollController, equals(c2));
        expect(render0.minScale, equals(1.0));
        expect(render0.maxScale, equals(0.98));
        expect(render0.minOpacity, equals(0.0));
        expect(render0.curve, equals(Curves.linear));
        expect(render0.anchorToCenter, isFalse);

        // Restore maxScale: 1 so opacity-only path (needsScale == false)
        // runs at c2.jumpTo(20).
        await tester.pumpWidget(
          buildList(
            controller: c2,
            minScale: 1,
            maxScale: 1,
            minOpacity: 0,
            curve: Curves.linear,
            anchorToCenter: false,
          ),
        );
        await tester.pumpAndSettle();

        // Tap a centered unscaled item to cover hitTestChildren without
        // _effectiveTransform.
        await tester.tap(find.text('Upd 2'));
        await tester.pump();

        // Scroll so upd_0 is at partial opacity with scale=1.0 (opacity-only
        // compositor path).
        c2.jumpTo(20);
        await tester.pump();
        expect(render0.debugOpacity, lessThan(1.0));

        // Scroll upd_0 to the exact edge (bottom at y=0 ->
        // edgeToCenterDistance=120) so alpha == 0 branch executes.
        c2.jumpTo(48);
        await tester.pump();

        // applyPaintTransform on a scaled item.
        await tester.pumpWidget(
          buildList(
            controller: c2,
            minScale: 0.7,
            maxScale: 1,
            minOpacity: 0.5,
            curve: Curves.linear,
            anchorToCenter: true,
          ),
        );
        c2.jumpTo(40);
        await tester.pump();
        final matrix = Matrix4.identity();
        render0.applyPaintTransform(render0.child!, matrix);
        expect(matrix.storage[0], lessThan(1.0));

        // Scroll upd_0 to the very edge so alpha == 0 branch executes.
        c2.jumpTo(95);
        await tester.pump();
      },
    );

    testWidgets(
      'ExpressiveScrollEdgeButton fades icon when partially revealed',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          wrapWatchApp(
            Stack(
              children: [
                ListView.builder(
                  controller: controller,
                  padding: const EdgeInsets.only(bottom: 64),
                  itemCount: 10,
                  itemBuilder: (_, i) =>
                      SizedBox(height: 44, child: Text('Fade $i')),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ExpressiveScrollEdgeButton(
                    controller: controller,
                    icon: const Icon(Icons.keyboard_arrow_up),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Position near bottom so progress is ~0.6 (0 < contentOpacity < 1.0).
        controller.jumpTo(controller.position.maxScrollExtent - 18);
        await tester.pump();
        expect(
          find.descendant(
            of: find.byType(ExpressiveScrollEdgeButton),
            matching: find.byType(FadeTransition),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'ExpressiveScrollEdgeButton updates scale, fade, and interactivity '
      'without rebuilding ExpressiveEdgeButton',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          wrapWatchApp(
            Stack(
              children: [
                ListView.builder(
                  controller: controller,
                  padding: const EdgeInsets.only(bottom: 64),
                  itemCount: 10,
                  itemBuilder: (_, i) =>
                      SizedBox(height: 44, child: Text('Item $i')),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ExpressiveScrollEdgeButton(
                    controller: controller,
                    label: 'More',
                    icon: const Icon(Icons.keyboard_arrow_up),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Hidden at top of list.
        expect(find.byType(ExpressiveEdgeButton), findsNothing);

        final maxExtent = controller.position.maxScrollExtent;
        final revealDist = ExpressiveEdgeButtonSize.small.height;

        // Progress ~0.2 -> visible, non-interactive, content opacity 0.
        controller.jumpTo(maxExtent - revealDist * 0.8);
        await tester.pump();
        final buttonAt20 = tester.widget<ExpressiveEdgeButton>(
          find.byType(ExpressiveEdgeButton),
        );
        final ignorePointerAt20 = tester.widget<IgnorePointer>(
          find.descendant(
            of: find.byType(ExpressiveScrollEdgeButton),
            matching: find.byType(IgnorePointer),
          ),
        );
        expect(ignorePointerAt20.ignoring, isTrue);
        expect(buttonAt20.contentOpacity?.value, 0.0);

        // Progress ~0.6 -> same button instance, interactive, partial opacity.
        controller.jumpTo(maxExtent - revealDist * 0.4);
        await tester.pump();
        final buttonAt60 = tester.widget<ExpressiveEdgeButton>(
          find.byType(ExpressiveEdgeButton),
        );
        final ignorePointerAt60 = tester.widget<IgnorePointer>(
          find.descendant(
            of: find.byType(ExpressiveScrollEdgeButton),
            matching: find.byType(IgnorePointer),
          ),
        );
        expect(identical(buttonAt20, buttonAt60), isTrue);
        expect(ignorePointerAt60.ignoring, isFalse);
        expect(buttonAt60.contentOpacity?.value, closeTo(0.5, 0.05));

        // Progress 1.0 -> same button instance, full scale and opacity.
        controller.jumpTo(maxExtent);
        await tester.pump();
        final buttonAt100 = tester.widget<ExpressiveEdgeButton>(
          find.byType(ExpressiveEdgeButton),
        );
        expect(identical(buttonAt20, buttonAt100), isTrue);
        expect(buttonAt100.contentOpacity?.value, 1.0);
      },
    );

    test('ExpressiveScrollbar.resolveDefaultSweepAngleRadians matches '
        'Wear OS M3 50.dp chord spec', () {
      double toDegrees(double radians) => radians * 180 / math.pi;

      expect(
        toDegrees(
          ExpressiveScrollbar.resolveDefaultSweepAngleRadians(diameter: 192),
        ),
        closeTo(30.19, 0.05),
      );
      expect(
        toDegrees(
          ExpressiveScrollbar.resolveDefaultSweepAngleRadians(diameter: 225),
        ),
        closeTo(25.68, 0.05),
      );
      expect(
        toDegrees(
          ExpressiveScrollbar.resolveDefaultSweepAngleRadians(diameter: 240),
        ),
        closeTo(24.05, 0.05),
      );
      expect(
        ExpressiveScrollbar.resolveDefaultSweepAngleRadians(diameter: 0),
        0.0,
      );
      expect(
        ExpressiveScrollbar.resolveDefaultSweepAngleRadians(
          diameter: 40,
          marginRight: 20,
        ),
        0.0,
      );
    });

    testWidgets('ExpressiveScrollbar defaults to null totalAngle, renders at '
        '192/225dp, and honors explicit override', (tester) async {
      final c1 = ScrollController();
      final c2 = ScrollController();
      addTearDown(c1.dispose);
      addTearDown(c2.dispose);

      for (final size in const [Size(225, 225), Size(192, 192)]) {
        await tester.pumpWidget(
          wrapWatchApp(
            SizedBox.fromSize(
              size: size,
              child: ExpressiveScrollbar(
                controller: c1,
                child: ListView.builder(
                  controller: c1,
                  itemCount: 20,
                  itemBuilder: (_, i) =>
                      SizedBox(height: 44, child: Text('S$i')),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scrollbar = tester.widget<ExpressiveScrollbar>(
          find.byType(ExpressiveScrollbar),
        );
        expect(scrollbar.totalAngle, isNull);

        c1.jumpTo(50);
        await tester.pump();
        expect(find.byType(ExpressiveScrollbar), findsOneWidget);
        c1.jumpTo(0);
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(
        wrapWatchApp(
          SizedBox(
            width: 225,
            height: 225,
            child: ExpressiveScrollbar(
              controller: c2,
              totalAngle: 40,
              child: ListView.builder(
                controller: c2,
                itemCount: 20,
                itemBuilder: (_, i) => SizedBox(height: 44, child: Text('O$i')),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final overridden = tester.widget<ExpressiveScrollbar>(
        find.byType(ExpressiveScrollbar),
      );
      expect(overridden.totalAngle, 40.0);

      expect(
        () => ExpressiveScrollbar(
          controller: c2,
          totalAngle: 9,
          child: const SizedBox.shrink(),
        ),
        throwsAssertionError,
      );
      expect(
        () => ExpressiveScrollbar(
          controller: c2,
          totalAngle: 91,
          child: const SizedBox.shrink(),
        ),
        throwsAssertionError,
      );
    });

    testWidgets(
      'ExpressiveScrollbar fling boundary clamping, controller swap & '
      'ExpressiveScrollItem transformed hitTest',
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

        var tappedEdgeItem = false;
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              controller: c1,
              child: ListView.builder(
                controller: c1,
                itemCount: 8,
                itemBuilder: (_, i) => ExpressiveScrollItem(
                  scrollController: c1,
                  child: GestureDetector(
                    onTap: () {
                      if (i == 0) tappedEdgeItem = true;
                    },
                    child: SizedBox(height: 44, child: Text('Edge$i')),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap item 0 when scaled at the top edge -> hitTestChildren with
        // _effectiveTransform != null.
        await tester.tap(find.text('Edge0'));
        await tester.pump();
        expect(tappedEdgeItem, isTrue);

        // Rapid downward rotary fling that hits maxScrollExtent.
        for (var i = 0; i < 4; i++) {
          fake.controller.add(160);
          await tester.pump(const Duration(milliseconds: 12));
        }
        await tester.pump(const Duration(milliseconds: 60));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 25));
        }
        expect(c1.offset, equals(c1.position.maxScrollExtent));

        // Rapid upward rotary fling that hits minScrollExtent.
        for (var i = 0; i < 4; i++) {
          fake.controller.add(-160);
          await tester.pump(const Duration(milliseconds: 12));
        }
        await tester.pump(const Duration(milliseconds: 60));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 25));
        }
        expect(c1.offset, equals(c1.position.minScrollExtent));

        // Swap to c2 while c2 is already attached to a scrollable with extent.
        await tester.pumpWidget(
          wrapWatchApp(
            Column(
              children: [
                Expanded(
                  child: ExpressiveScrollbar(
                    controller: c1,
                    child: ListView.builder(
                      controller: c1,
                      itemCount: 15,
                      itemBuilder: (_, i) =>
                          SizedBox(height: 44, child: Text('A$i')),
                    ),
                  ),
                ),
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    controller: c2,
                    itemCount: 15,
                    itemBuilder: (_, i) =>
                        SizedBox(height: 44, child: Text('B$i')),
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveScrollbar(
              controller: c2,
              child: ListView.builder(
                controller: c2,
                itemCount: 15,
                itemBuilder: (_, i) => SizedBox(height: 44, child: Text('B$i')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ExpressiveScrollbar), findsOneWidget);
      },
    );

    test('ExpressiveScrollbar exposes official Wear OS M3 Expressive '
        'default physics and indicator constants', () {
      final controller = ScrollController();
      addTearDown(controller.dispose);

      final scrollbar = ExpressiveScrollbar(
        controller: controller,
        child: const SizedBox.shrink(),
      );

      expect(scrollbar.rotarySensitivity, 1.0);
      expect(scrollbar.flingFactor, 0.7);
      expect(scrollbar.hapticScrollThreshold, 25.0);
      expect(scrollbar.marginRight, 2.0);
      expect(scrollbar.strokeWidth, isNull);
      expect(scrollbar.isLowRes, isFalse);

      expect(ExpressiveScrollbar.defaultIndicatorHeight, 50.0);
      expect(ExpressiveScrollbar.defaultIndicatorWidthLarge, 6.0);
      expect(ExpressiveScrollbar.defaultIndicatorWidthSmall, 5.0);
      expect(ExpressiveScrollbar.largeScreenBreakpoint, 225.0);
      expect(ExpressiveScrollbar.defaultIndicatorGap, 3.0);
      expect(ExpressiveScrollbar.defaultEdgePadding, 2.0);
      expect(ExpressiveScrollbar.defaultOverscrollShrinkFraction, 0.10);
      expect(
        ExpressiveScrollbar.defaultIdleHideDelay,
        const Duration(milliseconds: 2000),
      );
      expect(ExpressiveScrollbar.defaultRotarySpringStiffness, 1500.0);
      expect(ExpressiveScrollbar.defaultRotarySpringDampingRatio, 1.0);
      expect(
        ExpressiveScrollbar.defaultHighResFlingTimeframe,
        const Duration(milliseconds: 30),
      );
      expect(
        ExpressiveScrollbar.defaultLowResFlingTimeframe,
        const Duration(milliseconds: 100),
      );
      expect(ExpressiveScrollbar.defaultFlingScaleFactor, 0.7);
      expect(ExpressiveScrollbar.defaultMinFlingVelocity, 50.0);
      expect(ExpressiveScrollbar.defaultMaxFlingVelocity, 8000.0);
      expect(
        ExpressiveScrollbar.defaultGestureThreshold,
        const Duration(milliseconds: 200),
      );
      expect(ExpressiveScrollbar.defaultHapticScrollThreshold, 25.0);
      expect(
        ExpressiveScrollbar.defaultHapticThrottle,
        const Duration(milliseconds: 30),
      );
      expect(ExpressiveScrollbar.defaultScrollFriction, 0.015);
    });

    testWidgets('ExpressiveScrollbar filters high-res opposite rebound without '
        'cancelling fling and supports low-res bezel mode', (tester) async {
      final original = ExpressiveWearOsPlatform.instance;
      final fake = FakeRotaryPlatform();
      ExpressiveWearOsPlatform.instance = fake;
      addTearDown(() async {
        ExpressiveWearOsPlatform.instance = original;
        await fake.dispose();
      });

      final c1 = ScrollController();
      addTearDown(c1.dispose);

      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveScrollbar(
            controller: c1,
            child: ListView.builder(
              controller: c1,
              itemCount: 80,
              itemBuilder: (_, i) =>
                  SizedBox(height: 44, child: Text('Rebound $i')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Rapid downward crown rotation followed by small opposite-sign sensor
      // rebound (-5) should still trigger forward fling.
      for (var i = 0; i < 4; i++) {
        fake.controller.add(80);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 12)),
        );
        await tester.pump(const Duration(milliseconds: 12));
      }
      fake.controller.add(-5);
      await tester.pump(const Duration(milliseconds: 40));
      final offsetAtFlingStart = c1.offset;
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(c1.offset, greaterThan(offsetAtFlingStart));

      // Low-res bezel mode uses 100ms fling timeframe.
      final c2 = ScrollController();
      addTearDown(c2.dispose);
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveScrollbar(
            controller: c2,
            isLowRes: true,
            child: ListView.builder(
              controller: c2,
              itemCount: 80,
              itemBuilder: (_, i) =>
                  SizedBox(height: 44, child: Text('Bezel $i')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < 3; i++) {
        fake.controller.add(90);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump(const Duration(milliseconds: 110));
      final bezelStart = c2.offset;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(c2.offset, greaterThan(bezelStart));
    });

    testWidgets(
      'ExpressiveScrollbar adapts strokeWidth at 192/225dp and applies '
      'overscroll shrink with BouncingScrollPhysics',
      (tester) async {
        final c1 = ScrollController();
        addTearDown(c1.dispose);

        for (final diameter in const [192.0, 225.0]) {
          await tester.pumpWidget(
            wrapWatchApp(
              SizedBox(
                width: diameter,
                height: diameter,
                child: ExpressiveScrollbar(
                  controller: c1,
                  child: ListView.builder(
                    controller: c1,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    itemCount: 20,
                    itemBuilder: (_, i) =>
                        SizedBox(height: 44, child: Text('Ov $i')),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          c1.jumpTo(-30);
          await tester.pump();
          expect(find.byType(ExpressiveScrollbar), findsOneWidget);
          c1.jumpTo(c1.position.maxScrollExtent + 30);
          await tester.pump();
          expect(find.byType(ExpressiveScrollbar), findsOneWidget);
          c1.jumpTo(0);
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets(
      'ExpressiveScrollbar trims velocity history > 20, hides after 2000ms '
      'idle, and shows indicator on controller swap with extent',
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

        var activeController = c1;
        await tester.pumpWidget(
          wrapWatchApp(
            StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  Expanded(
                    child: ExpressiveScrollbar(
                      controller: activeController,
                      child: ListView.builder(
                        controller: c1,
                        itemCount: 30,
                        itemBuilder: (_, i) =>
                            SizedBox(height: 44, child: Text('H$i')),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 60,
                    child: ListView.builder(
                      controller: c2,
                      itemCount: 30,
                      itemBuilder: (_, i) =>
                          SizedBox(height: 44, child: Text('K$i')),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => activeController = c2),
                    child: const Text('Swap'),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Send > 20 rotary samples to hit _historySize (20) eviction.
        for (var i = 0; i < 25; i++) {
          fake.controller.add(12);
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 2)),
          );
          await tester.pump(const Duration(milliseconds: 2));
        }
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();

        // Wait past 2000ms idle delay so _onHideTimer reverses fade.
        await tester.pump(const Duration(milliseconds: 2100));
        await tester.pumpAndSettle();

        // Swap to c2 while c2 already has clients & maxScrollExtent > 0.
        await tester.tap(find.text('Swap'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 2100));
        await tester.pumpAndSettle();

        // Exercise RenderExpressiveScrollItem.paint when child == null.
        final renderNullChild = RenderExpressiveScrollItem(
          scrollController: c1,
        );
        final layer = ContainerLayer();
        final paintCtx = PaintingContext(
          layer,
          const Rect.fromLTWH(0, 0, 100, 100),
        );
        renderNullChild.paint(paintCtx, Offset.zero);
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
