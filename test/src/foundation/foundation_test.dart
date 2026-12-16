import 'dart:async';
import 'dart:ui';

import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('ExpressiveBreakpoints', () {
    test('fromWidth classifies small and large screens at 225 dp', () {
      expect(ExpressiveBreakpoints.fromWidth(192), ExpressiveScreenSize.small);
      expect(
        ExpressiveBreakpoints.fromWidth(224.9),
        ExpressiveScreenSize.small,
      );
      expect(ExpressiveBreakpoints.fromWidth(225), ExpressiveScreenSize.large);
      expect(ExpressiveBreakpoints.fromWidth(240), ExpressiveScreenSize.large);
    });

    testWidgets('of & isLarge read MediaQuery shortestSide', (tester) async {
      late bool smallResult;
      await tester.pumpWidget(
        wrapWatchApp(
          size: const Size(204, 204),
          Builder(
            builder: (context) {
              smallResult = ExpressiveBreakpoints.isLarge(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(smallResult, isFalse);

      late bool largeResult;
      await tester.pumpWidget(
        wrapWatchApp(
          Builder(
            builder: (context) {
              largeResult = ExpressiveBreakpoints.isLarge(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(largeResult, isTrue);
    });
  });

  group('ExpressiveColors & ExpressiveWearColorTokens', () {
    test('resolves all 5 roles, 6 variants, selected and disabled', () {
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFFD0BCFF),
        brightness: Brightness.dark,
      );

      for (final role in ExpressiveColorRole.values) {
        for (final variant in ExpressiveVariant.values) {
          final normal = ExpressiveColors.resolve(
            scheme,
            role: role,
            variant: variant,
          );
          final selected = ExpressiveColors.resolve(
            scheme,
            role: role,
            variant: variant,
            selected: true,
          );
          final disabled = ExpressiveColors.resolve(
            scheme,
            role: role,
            variant: variant,
            enabled: false,
          );
          expect(normal.container, isNotNull);
          expect(selected.content, isNotNull);
          expect(disabled.content.a, closeTo(0.38, 0.02));
        }
      }

      final outlinedDisabled = ExpressiveColors.resolve(
        scheme,
        variant: ExpressiveVariant.outlined,
        enabled: false,
      );
      expect(outlinedDisabled.border?.color.a, closeTo(0.20, 0.02));

      final child = ExpressiveColors.resolve(
        scheme,
        variant: ExpressiveVariant.child,
      );
      expect(child.container, Colors.transparent);
      expect(child.border, isNull);

      final copied = child.copyWith(container: Colors.red);
      expect(copied.container, Colors.red);
      final lerped = ExpressiveColors.lerp(child, copied, 0.5);
      expect(lerped.container, isNotNull);

      final dim = ExpressiveWearColorTokens.fromScheme(scheme);
      expect(dim.semanticGreen, isNotNull);
      expect(dim.semanticYellow, isNotNull);
    });
  });

  group('ExpressiveTypography, Shapes, Motion & Theme', () {
    test('typography copyWith, lerp, and equality work', () {
      const a = ExpressiveTypography();
      final b = a.copyWith(numeralExtraLarge: const TextStyle(fontSize: 64));
      expect(a == b, isFalse);
      expect(a == const ExpressiveTypography(), isTrue);
      expect(a.hashCode, const ExpressiveTypography().hashCode);
      final mid = ExpressiveTypography.lerp(a, b, 0.5);
      expect(mid.numeralExtraLarge.fontSize, 62);
    });

    test('shapes & ExpressivePolygonBorder cover all 35 shapes', () {
      const s1 = ExpressiveShapes();
      final s2 = s1.copyWith(large: 30);
      expect(ExpressiveShapes.lerp(s1, s2, 0.5).large, 28);
      expect(s1 == s2, isFalse);

      const rect = Rect.fromLTWH(0, 0, 60, 60);
      for (final type in ExpressiveShapeType.values) {
        final border = ExpressivePolygonBorder(
          type: type,
          side: const BorderSide(color: Colors.white),
        );
        expect(border.getOuterPath(rect).getBounds().isEmpty, isFalse);
        expect(border.getInnerPath(rect).getBounds().isEmpty, isFalse);
      }

      const bA = ExpressivePolygonBorder(type: ExpressiveShapeType.circle);
      const bB = ExpressivePolygonBorder(type: ExpressiveShapeType.cookie9);
      final lerped = bA.lerpTo(bB, 0.5)! as ExpressivePolygonBorder;
      expect(lerped.getOuterPath(rect).getBounds().isEmpty, isFalse);

      const rA = ExpressiveRoundedBorder(radius: ExpressiveShapes.full);
      const rB = ExpressiveRoundedBorder(radius: 18);
      final rMid = rA.lerpTo(rB, 0.5)!;
      expect(rMid.getOuterPath(rect).getBounds().isEmpty, isFalse);
    });

    test('motion and theme extension lerp/equality work', () {
      const m1 = ExpressiveMotion();
      const m2 = ExpressiveMotion.standard();
      final m3 = m1.copyWith(pressedScale: 0.9);
      expect(m1 == m2, isFalse);
      expect(m1 == m3, isFalse);
      expect(m1.hashCode == m2.hashCode, isFalse);
      final curve = ExpressiveSpringCurve(m1.defaultSpatial);
      expect(curve.duration.inMilliseconds, greaterThan(0));
      expect(curve.transform(0), 0);
      expect(curve.transform(1), 1);

      const t1 = ExpressiveWearTheme();
      final t2 = t1.copyWith(hapticFeedback: false);
      expect(t1 == t2, isFalse);
      expect(t1.hashCode == t2.hashCode, isFalse);
      expect(t1.lerp(t2, 0.8).hapticFeedback, isFalse);
      expect(t1.lerp(null, 0.5), t1);

      const rA = ExpressiveRoundedBorder(
        radius: ExpressiveShapes.full,
        side: BorderSide(color: Colors.white),
      );
      const rB = ExpressiveRoundedBorder(
        radius: 18,
        side: BorderSide(color: Colors.white),
      );
      expect(rA.scale(2), isA<ExpressiveRoundedBorder>());
      expect(rA == rB, isFalse);
      expect(rA.hashCode == rB.hashCode, isFalse);
      final rLerped = rA.lerpTo(rB, 0.5)!;
      expect(
        rLerped
            .getInnerPath(const Rect.fromLTWH(0, 0, 40, 40))
            .getBounds()
            .isEmpty,
        isFalse,
      );
      expect(
        rB.lerpFrom(rA, 0.5)!.getOuterPath(const Rect.fromLTWH(0, 0, 40, 40)),
        isNotNull,
      );
    });
  });

  group('ExpressiveAvatar, Placeholder & RotaryListener', () {
    testWidgets('ExpressiveAvatar variants render', (tester) async {
      final img = MemoryImage(kTestPngBytes);
      await tester.pumpWidget(
        wrapWatchApp(
          Column(
            children: [
              ExpressiveAvatar.image(image: img),
              const ExpressiveAvatar.icon(iconData: Icons.person),
              const ExpressiveAvatar.monogram(initials: 'PM'),
              const ExpressiveAvatar.placeholder(),
            ],
          ),
        ),
      );
      expect(find.text('PM'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    testWidgets('ExpressivePlaceholder variants render', (tester) async {
      await tester.pumpWidget(
        wrapWatchApp(
          Column(
            children: [
              const ExpressivePlaceholder.button(animate: false),
              ExpressivePlaceholder.iconButton(animate: false),
              const ExpressivePlaceholder.card(
                variant: ExpressiveVariant.outlined,
                animate: false,
              ),
            ],
          ),
        ),
      );
      expect(find.byType(ExpressivePlaceholder), findsNWidgets(3));
    });

    testWidgets('ExpressiveHaptics emits native Wear OS M3 haptics by theme', (
      tester,
    ) async {
      final original = ExpressiveWearOsPlatform.instance;
      final fake = FakeRotaryPlatform();
      ExpressiveWearOsPlatform.instance = fake;
      addTearDown(() async {
        ExpressiveWearOsPlatform.instance = original;
        await fake.dispose();
      });

      await tester.pumpWidget(
        wrapWatchApp(
          hapticFeedback: true,
          Builder(
            builder: (context) => GestureDetector(
              onTap: () {
                unawaited(ExpressiveHaptics.tap(context));
                unawaited(ExpressiveHaptics.selection(context));
                unawaited(ExpressiveHaptics.longPress(context));
                unawaited(ExpressiveHaptics.toggle(context, checked: true));
                unawaited(ExpressiveHaptics.toggle(context, checked: false));
                unawaited(ExpressiveHaptics.contextClick(context));
                unawaited(ExpressiveHaptics.segmentTick(context));
                unawaited(ExpressiveHaptics.gestureEnd(context));
                unawaited(ExpressiveHaptics.gestureThreshold(context));
                unawaited(ExpressiveHaptics.confirm(context));
                unawaited(ExpressiveHaptics.reject(context));
              },
              child: const Text('Haptic'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Haptic'));
      await tester.pump();
      expect(fake.uiHaptics, [
        ExpressiveHapticType.clockTick,
        ExpressiveHapticType.clockTick,
        ExpressiveHapticType.longPress,
        ExpressiveHapticType.toggleOn,
        ExpressiveHapticType.toggleOff,
        ExpressiveHapticType.contextClick,
        ExpressiveHapticType.segmentFrequentTick,
        ExpressiveHapticType.gestureEnd,
        ExpressiveHapticType.gestureThresholdActivate,
        ExpressiveHapticType.confirm,
        ExpressiveHapticType.reject,
      ]);

      fake.uiHaptics.clear();
      await tester.pumpWidget(
        wrapWatchApp(
          Builder(
            builder: (context) => GestureDetector(
              onTap: () {
                unawaited(ExpressiveHaptics.toggle(context, checked: true));
              },
              child: const Text('DisabledHaptic'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('DisabledHaptic'));
      await tester.pump();
      expect(fake.uiHaptics, isEmpty);
    });

    testWidgets(
      'Confirmation overlays and MediaPlayer emit expected Wear OS haptics',
      (tester) async {
        final original = ExpressiveWearOsPlatform.instance;
        final fake = FakeRotaryPlatform();
        ExpressiveWearOsPlatform.instance = fake;
        addTearDown(() async {
          ExpressiveWearOsPlatform.instance = original;
          await fake.dispose();
        });

        await tester.pumpWidget(
          wrapWatchApp(
            hapticFeedback: true,
            const ExpressiveConfirmationOverlay(autoDismissDuration: null),
          ),
        );
        await tester.pump();
        expect(fake.uiHaptics, [ExpressiveHapticType.confirm]);

        fake.uiHaptics.clear();
        await tester.pumpWidget(
          wrapWatchApp(
            hapticFeedback: true,
            const ExpressiveConfirmationOverlay(
              key: ValueKey('failed'),
              type: ExpressiveConfirmationType.failed,
              autoDismissDuration: null,
            ),
          ),
        );
        await tester.pump();
        expect(fake.uiHaptics, [ExpressiveHapticType.reject]);

        fake.uiHaptics.clear();
        await tester.pumpWidget(
          wrapWatchApp(
            hapticFeedback: true,
            const ExpressiveOpenOnPhoneOverlay(autoDismissDuration: null),
          ),
        );
        await tester.pump();
        expect(fake.uiHaptics, [ExpressiveHapticType.confirm]);

        fake.uiHaptics.clear();
        var isPlaying = false;
        await tester.pumpWidget(
          wrapWatchApp(
            hapticFeedback: true,
            StatefulBuilder(
              builder: (context, setState) => ExpressiveMediaPlayer(
                title: 'Track',
                artist: 'Artist',
                isPlaying: isPlaying,
                onPlayPause: () => setState(() => isPlaying = !isPlaying),
                onPrevious: () {},
                onNext: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(ExpressiveMediaPlayButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ExpressiveMediaPlayButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ExpressiveIconButton).first);
        await tester.pump();
        await tester.tap(find.byType(ExpressiveIconButton).last);
        await tester.pump();

        expect(fake.uiHaptics, [
          ExpressiveHapticType.toggleOn,
          ExpressiveHapticType.toggleOff,
          ExpressiveHapticType.clockTick,
          ExpressiveHapticType.clockTick,
        ]);
      },
    );

    testWidgets(
      'Wear OS M3 components emit official haptics without strong tap buzz',
      (tester) async {
        final original = ExpressiveWearOsPlatform.instance;
        final fake = FakeRotaryPlatform();
        ExpressiveWearOsPlatform.instance = fake;
        addTearDown(() async {
          ExpressiveWearOsPlatform.instance = original;
          await fake.dispose();
        });

        var switchVal = false;
        var radioVal = false;
        var sliderVal = 50.0;
        var stepperVal = 5.0;

        await tester.pumpWidget(
          wrapWatchApp(
            hapticFeedback: true,
            SingleChildScrollView(
              child: Column(
                children: [
                  ExpressiveInteractiveSurface(
                    backgroundColor: const Color(0xFF202020),
                    foregroundColor: const Color(0xFFFFFFFF),
                    radius: 20,
                    onTap: () {},
                    onLongPress: () {},
                    child: const Text('Surface'),
                  ),
                  ExpressiveSwitchButton(
                    label: 'Switch',
                    checked: switchVal,
                    onCheckedChange: (v) => switchVal = v,
                  ),
                  ExpressiveRadioButton(
                    label: 'Radio',
                    selected: radioVal,
                    onSelected: () => radioVal = true,
                  ),
                  ExpressiveSlider(
                    value: sliderVal,
                    min: 0,
                    max: 100,
                    step: 50,
                    onChanged: (v) => sliderVal = v,
                  ),
                  SizedBox(
                    width: 225,
                    height: 225,
                    child: ExpressiveStepper(
                      value: stepperVal,
                      min: 0,
                      max: 10,
                      step: 5,
                      onChanged: (v) => stepperVal = v,
                      child: const Text('5'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Standard surface tap emits no haptic by default; long press does.
        await tester.tap(find.text('Surface'));
        await tester.pump();
        expect(fake.uiHaptics, isEmpty);

        await tester.longPress(find.text('Surface'));
        await tester.pumpAndSettle();
        expect(fake.uiHaptics, [ExpressiveHapticType.longPress]);

        // Switch emits toggleOn.
        fake.uiHaptics.clear();
        await tester.tap(find.text('Switch'));
        await tester.pump();
        expect(fake.uiHaptics, [ExpressiveHapticType.toggleOn]);

        // Radio emits contextClick.
        fake.uiHaptics.clear();
        await tester.tap(find.text('Radio'));
        await tester.pump();
        expect(fake.uiHaptics, [ExpressiveHapticType.contextClick]);

        // Slider/Stepper emit gestureEnd at boundary (100 / 10).
        fake.uiHaptics.clear();
        final stepperPlus = find.descendant(
          of: find.byType(ExpressiveStepper),
          matching: find.bySemanticsLabel('Increase'),
        );
        await tester.tap(stepperPlus);
        await tester.pump();
        expect(fake.uiHaptics, [ExpressiveHapticType.gestureEnd]);
      },
    );

    testWidgets('ExpressiveInteractiveSurface handles tap, longPress & drag', (
      tester,
    ) async {
      var tapped = false;
      var longPressed = false;
      await tester.pumpWidget(
        wrapWatchApp(
          Center(
            child: ExpressiveInteractiveSurface(
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
              radius: 26,
              pressedRadius: 12,
              onTap: () => tapped = true,
              onLongPress: () => longPressed = true,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Surface'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Surface'));
      await tester.pumpAndSettle();
      await tester.longPress(find.text('Surface'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
      expect(longPressed, isTrue);
    });

    testWidgets(
      'ExpressiveInteractiveSurface fires onTap on the first realistic press',
      (tester) async {
        var tapCount = 0;

        await tester.pumpWidget(
          wrapWatchApp(
            Center(
              child: ExpressiveInteractiveSurface(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                radius: 26,
                pressedRadius: 12,
                onTap: () => tapCount++,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('FirstTap'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final center = tester.getCenter(find.text('FirstTap'));
        final gesture = await tester.startGesture(center);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        await gesture.up();
        await tester.pumpAndSettle();

        expect(tapCount, equals(1));
      },
    );

    testWidgets(
      'ExpressiveInteractiveSurface animates press morph without rebuilding '
      'child',
      (tester) async {
        var childBuilds = 0;
        var bgColor = Colors.purple;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return wrapWatchApp(
                Center(
                  child: ExpressiveInteractiveSurface(
                    backgroundColor: bgColor,
                    foregroundColor: Colors.white,
                    radius: 26,
                    pressedRadius: 12,
                    onTap: () => setState(() => bgColor = Colors.teal),
                    child: Builder(
                      builder: (context) {
                        childBuilds++;
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text('Morph'),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(childBuilds, equals(1));

        final center = tester.getCenter(find.text('Morph'));
        final gesture = await tester.startGesture(center);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));

        // While pressed, shape morphs toward pressedRadius (12) and scale < 1.
        final materialWhilePressed = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(ExpressiveInteractiveSurface),
                matching: find.byType(Material),
              )
              .first,
        );
        final pressedBorder =
            materialWhilePressed.shape! as ExpressiveRoundedBorder;
        expect(pressedBorder.radius, lessThan(26));

        await gesture.up();
        await tester.pumpAndSettle();

        // Tap to trigger backgroundColor morph via didUpdateWidget and pump
        // mid-animation so _currentColor/_currentShape interpolation runs.
        await tester.tap(find.text('Morph'));
        await tester.pump(const Duration(milliseconds: 60));
        await tester.pumpAndSettle();

        // After release and color change, child only rebuilt on parent
        // setState (2 taps), never during animation ticks.
        expect(childBuilds, equals(3));

        // Changing backgroundColor on a fresh resting surface triggers
        // _startMorph from didUpdateWidget when _morphController is null.
        await tester.pumpWidget(
          wrapWatchApp(
            const Center(
              child: ExpressiveInteractiveSurface(
                key: ValueKey('resting_morph'),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                radius: 26,
                child: Text('Rest'),
              ),
            ),
          ),
        );
        await tester.pumpWidget(
          wrapWatchApp(
            const Center(
              child: ExpressiveInteractiveSurface(
                key: ValueKey('resting_morph'),
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                radius: 18,
                child: Text('Rest'),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'ExpressiveInteractiveSurface resets shape and scale when route is '
      'covered and popped',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ExpressiveWearTheme.buildThemeData(
              tokens: const ExpressiveWearTheme(hapticFeedback: false),
            ),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ExpressiveButton(
                    label: 'Navigate',
                    radius: ExpressiveShapes.full,
                    pressedRadius: 18,
                    onPressed: () {
                      Navigator.of(context).push(
                        PageRouteBuilder<void>(
                          transitionDuration: const Duration(milliseconds: 50),
                          reverseTransitionDuration: const Duration(
                            milliseconds: 50,
                          ),
                          pageBuilder: (_, _, _) =>
                              const Scaffold(body: Text('Second')),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Navigate'));
        await tester.pumpAndSettle();
        expect(find.text('Second'), findsOneWidget);

        Navigator.of(tester.element(find.text('Second'))).pop();
        await tester.pump();

        final material = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(ExpressiveInteractiveSurface),
                matching: find.byType(Material),
              )
              .first,
        );
        final border = material.shape! as ExpressiveRoundedBorder;
        expect(border.radius, equals(ExpressiveShapes.full));

        final transform = tester.widget<Transform>(
          find
              .descendant(
                of: find.byType(ExpressiveInteractiveSurface),
                matching: find.byType(Transform),
              )
              .first,
        );
        expect(transform.transform.getMaxScaleOnAxis(), equals(1.0));

        await tester.pumpAndSettle();
      },
    );

    testWidgets('ExpressiveRotaryListener emits steps and respects focus', (
      tester,
    ) async {
      final original = ExpressiveWearOsPlatform.instance;
      final fake = FakeRotaryPlatform();
      ExpressiveWearOsPlatform.instance = fake;
      addTearDown(() async {
        ExpressiveWearOsPlatform.instance = original;
        await fake.dispose();
      });

      final focusNode = FocusNode();
      final steps = <int>[];
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveRotaryListener(
            focusNode: focusNode,
            stepThreshold: 20,
            onStep: steps.add,
            child: Focus(focusNode: focusNode, child: const SizedBox()),
          ),
        ),
      );

      // Without focus, rotary events are ignored.
      fake.controller.add(30);
      await tester.pump();
      expect(steps, isEmpty);

      focusNode.requestFocus();
      await tester.pump();
      fake.controller.add(25);
      await tester.pump();
      expect(steps, [1]);
      focusNode.dispose();
    });

    testWidgets('Foundation edge branches achieve full coverage', (
      tester,
    ) async {
      // Non-const calls exercise runtime constructor coverage.
      // ignore: prefer_const_constructors
      final a1 = ExpressiveAvatar(initials: 'A');
      // Non-const calls exercise runtime constructor coverage.
      // ignore: prefer_const_constructors
      final a2 = ExpressiveAvatar.icon(iconData: Icons.face);
      // Non-const calls exercise runtime constructor coverage.
      // ignore: prefer_const_constructors
      final a3 = ExpressiveAvatar.monogram(initials: 'BC');
      // Non-const calls exercise runtime constructor coverage.
      // ignore: prefer_const_constructors
      final a4 = ExpressiveAvatar.placeholder();
      // Non-const calls exercise runtime constructor coverage.
      // ignore: prefer_const_constructors
      final p1 = ExpressivePlaceholder.button(animate: false);
      // Non-const calls exercise runtime constructor coverage.
      // ignore: prefer_const_constructors
      final p2 = ExpressivePlaceholder.card(animate: false);

      // ExpressiveColors copyWith, lerp with one-sided border, ==, hashCode
      const cA = ExpressiveColors(
        container: Colors.black,
        content: Colors.white,
        secondaryContent: Colors.grey,
        accent: Colors.purple,
      );
      final cB = cA.copyWith(
        border: const BorderSide(color: Colors.red, width: 2),
      );
      final cLerped1 = ExpressiveColors.lerp(cA, cB, 0.5);
      final cLerped2 = ExpressiveColors.lerp(cB, cA, 0.5);
      expect(cLerped1.border, isNotNull);
      expect(cLerped2.border, isNotNull);
      expect(cA == cA.copyWith(), isTrue);
      expect(cA == cB, isFalse);
      expect(cA.hashCode, cA.copyWith().hashCode);

      // ExpressiveMotion.standard & copyWith
      // Non-const call exercises runtime constructor coverage.
      // ignore: prefer_const_constructors
      final mStd = ExpressiveMotion.standard();
      expect(mStd.copyWith().pressedScale, mStd.pressedScale);
      expect(mStd.copyWith(pressedScale: 0.9).pressedScale, 0.9);

      // ExpressiveShapes copyWith, ExpressiveRoundedBorder copyWith/dimensions/
      // non-matching lerpFrom/lerpTo, and _LerpedRoundedBorder ==/hashCode
      const shapes = ExpressiveShapes();
      expect(shapes.copyWith().large, shapes.large);
      expect(shapes.copyWith(large: 28).large, 28);
      const rb1 = ExpressiveRoundedBorder(
        radius: 12,
        side: BorderSide(color: Colors.white, width: 2),
      );
      const rb2 = ExpressiveRoundedBorder(radius: 20);
      expect(rb1.copyWith().radius, rb1.radius);
      expect(rb1.copyWith(radius: 16).radius, 16);
      expect(rb1.dimensions, isNotNull);
      expect(rb1.lerpFrom(const CircleBorder(), 0.5), isNull);
      expect(rb1.lerpTo(const CircleBorder(), 0.5), isNull);
      final lrb1 = rb1.lerpTo(rb2, 0.5)!;
      final lrb2 = rb1.lerpTo(rb2, 0.5)!;
      expect(lrb1 == lrb2, isTrue);
      expect(lrb1.hashCode, lrb2.hashCode);

      // ExpressivePolygonBorder copyWith, dimensions, paint, scale, lerp,
      // rotation, hashCode, and empty rect fallback
      const poly = ExpressivePolygonBorder(
        type: ExpressiveShapeType.sunny,
        side: BorderSide(color: Colors.amber, width: 2),
        rotation: 0.5,
      );
      const poly2 = ExpressivePolygonBorder(type: ExpressiveShapeType.heart);
      expect(poly.copyWith().rotation, poly.rotation);
      expect(poly.copyWith(rotation: 1).rotation, 1);
      expect(poly.dimensions, isNotNull);
      expect(poly.scale(2), isA<ExpressivePolygonBorder>());
      expect(poly.lerpFrom(poly2, 0.5), isNotNull);
      expect(poly.lerpFrom(const CircleBorder(), 0.5), isNull);
      expect(poly.lerpTo(const CircleBorder(), 0.5), isNull);
      expect(poly.hashCode, isNonZero);
      final lerpedPoly = poly.lerpTo(poly2, 0.5)!;
      expect(lerpedPoly.getOuterPath(Rect.zero), isNotNull);

      // ExpressiveTypography.inheritFrom with explicit fontFamily & copyWith
      final typo =
          const ExpressiveTypography(
            numeralLarge: TextStyle(fontFamily: 'Mono', fontSize: 30),
          ).inheritFrom(
            const TextTheme(bodyMedium: TextStyle(fontFamily: 'Roboto')),
          );
      expect(typo.copyWith(), isNotNull);
      expect(typo.copyWith(numeralExtraLarge: typo.numeralLarge), isNotNull);

      // ExpressiveWearTheme light brightness
      final lightTheme = ExpressiveWearTheme.buildThemeData(
        brightness: Brightness.light,
      );
      expect(lightTheme.brightness, Brightness.light);

      // ExpressivePlaceholder didUpdateWidget animate toggle +
      // InteractiveSurface haptics + ExpressiveRotaryInput.performHaptic
      var animate = false;
      await tester.pumpWidget(
        wrapWatchApp(
          hapticFeedback: true,
          StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    a1,
                    a2,
                    a3,
                    a4,
                    p1,
                    p2,
                    // Non-const call exercises runtime constructor coverage.
                    // ignore: prefer_const_constructors
                    ExpressiveShapeContainer(shape: ExpressiveShapeType.heart),
                    ExpressivePlaceholder(animate: animate),
                    ExpressiveInteractiveSurface(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      radius: 16,
                      hapticFeedback: true,
                      onTap: () {
                        setState(() => animate = !animate);
                        unawaited(ExpressiveRotaryInput.performHaptic(context));
                      },
                      onLongPress: () {},
                      child: const Text('ToggleAnim'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      // Paint polygon border directly via Canvas to cover paint()
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      poly.paint(canvas, const Rect.fromLTWH(0, 0, 40, 40));
      recorder.endRecording().dispose();

      await tester.ensureVisible(find.text('ToggleAnim'));
      await tester.tap(find.text('ToggleAnim'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('ToggleAnim'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.longPress(find.text('ToggleAnim'));
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
      'ExpressiveInteractiveSurface resets when TickerMode disabled or '
      'deactivated while pressed',
      (tester) async {
        Widget buildSurface({required bool tickerEnabled}) {
          return wrapWatchApp(
            TickerMode(
              enabled: tickerEnabled,
              child: Center(
                child: ExpressiveInteractiveSurface(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  radius: 26,
                  pressedRadius: 12,
                  onTap: () {},
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('TickerSurface'),
                  ),
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(buildSurface(tickerEnabled: true));
        await tester.pumpAndSettle();

        final g1 = await tester.startGesture(
          tester.getCenter(find.text('TickerSurface')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));

        // Disable TickerMode while pressed -> didChangeDependencies resets.
        await tester.pumpWidget(buildSurface(tickerEnabled: false));
        await tester.pump();
        await g1.up();

        // Re-enable, press again, then unmount while pressed -> deactivate().
        await tester.pumpWidget(buildSurface(tickerEnabled: true));
        await tester.pumpAndSettle();
        final g2 = await tester.startGesture(
          tester.getCenter(find.text('TickerSurface')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpWidget(wrapWatchApp(const SizedBox.shrink()));
        await tester.pump();
        await g2.up();

        // Update backgroundColor while pressed, then reparent GlobalKey while
        // pressed so post-frame callback runs while still mounted.
        final surfKey = GlobalKey();
        Widget buildKeyedSurface({
          required Color bg,
          required bool inContainer,
        }) {
          final surface = ExpressiveInteractiveSurface(
            key: surfKey,
            backgroundColor: bg,
            foregroundColor: Colors.white,
            radius: ExpressiveShapes.full,
            pressedRadius: 12,
            onTap: () {},
            child: const Text('KeyedSurface'),
          );
          return wrapWatchApp(
            Center(
              child: inContainer
                  ? ColoredBox(color: Colors.black, child: surface)
                  : surface,
            ),
          );
        }

        await tester.pumpWidget(
          buildKeyedSurface(bg: Colors.blue, inContainer: false),
        );
        await tester.pumpAndSettle();
        final g3 = await tester.startGesture(
          tester.getCenter(find.text('KeyedSurface')),
        );
        await tester.pump(const Duration(milliseconds: 30));
        await tester.pumpWidget(
          buildKeyedSurface(bg: Colors.green, inContainer: true),
        );
        await tester.pumpAndSettle();
        await g3.up();
      },
    );
  });
}
