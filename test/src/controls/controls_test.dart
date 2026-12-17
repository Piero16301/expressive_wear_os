import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Pickers', () {
    test('resolveDatePickerOrder adapts to locale', () {
      expect(
        resolveDatePickerOrder(const Locale('en', 'US')),
        ExpressiveDatePickerOrder.monthDayYear,
      );
      expect(
        resolveDatePickerOrder(const Locale('es', 'ES')),
        ExpressiveDatePickerOrder.dayMonthYear,
      );
      expect(
        resolveDatePickerOrder(const Locale('ja', 'JP')),
        ExpressiveDatePickerOrder.yearMonthDay,
      );
    });

    testWidgets('ExpressivePicker responds to continuous rotary events', (
      tester,
    ) async {
      final original = ExpressiveWearOsPlatform.instance;
      final fake = FakeRotaryPlatform();
      ExpressiveWearOsPlatform.instance = fake;
      addTearDown(() async {
        ExpressiveWearOsPlatform.instance = original;
        await fake.dispose();
      });

      var selected = 0;
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressivePicker(
            itemCount: 10,
            label: 'Hour',
            onSelectedItemChanged: (i) => selected = i,
            itemBuilder: (_, i, _) => Text('$i'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      fake.controller.add(60);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(selected, greaterThan(0));
    });

    testWidgets('ExpressiveTimePicker modes & ExpressiveDatePicker 3 steps', (
      tester,
    ) async {
      int? hOut;
      int? mOut;
      int? sOut;

      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveTimePicker.timer(
            initialHour: 1,
            initialMinute: 2,
            initialSecond: 3,
            onConfirm: (h, m, s) {
              hOut = h;
              mOut = m;
              sOut = s;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedTick01));
      expect(hOut, 1);
      expect(mOut, 2);
      expect(sOut, 3);

      DateTime? pickedDate;
      await tester.pumpWidget(
        wrapWatchApp(
          Builder(
            builder: (context) => Localizations.override(
              context: context,
              locale: const Locale('es', 'ES'),
              child: ExpressiveDatePicker(
                initialDate: DateTime(2026, 5, 10),
                onConfirm: (d) => pickedDate = d,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Día'), findsOneWidget);
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedArrowRight01));
      await tester.pumpAndSettle();
      expect(find.text('Mes'), findsOneWidget);
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedArrowRight01));
      await tester.pumpAndSettle();
      expect(find.text('Año'), findsOneWidget);
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedTick01));
      expect(pickedDate, DateTime(2026, 5, 10));
      // 12h TimePicker tapping columns (hour -> minute -> AM/PM) + 24h mode.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveTimePicker(
            initialHour: 14,
            initialMinute: 30,
            onConfirm: (h, m, s) {
              hOut = h;
              mOut = m;
              sOut = s;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('PM'));
      await tester.pump();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedTick01));
      expect(hOut, 14);
      expect(mOut, 30);

      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveTimePicker(
            mode: ExpressiveTimePickerMode.time24h,
            onConfirm: (_, _, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('PM'), findsNothing);

      // Non-looping picker limit haptic.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressivePicker(
            itemCount: 3,
            looping: false,
            itemBuilder: (_, i, _) => Text('$i'),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });
  });

  group('Slider, Stepper & SwipeToReveal', () {
    testWidgets('ExpressiveSlider handles tap, rotary & invertRotary', (
      tester,
    ) async {
      final original = ExpressiveWearOsPlatform.instance;
      final fake = FakeRotaryPlatform();
      ExpressiveWearOsPlatform.instance = fake;
      addTearDown(() async {
        ExpressiveWearOsPlatform.instance = original;
        await fake.dispose();
      });

      var val = 0.5;
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) => ExpressiveSlider(
              value: val,
              segments: 5,
              enableRotary: true,
              onChanged: (v) => setState(() => val = v),
            ),
          ),
        ),
      );

      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedAdd01));
      await tester.pump();
      expect(val, closeTo(0.7, 0.01));

      // Continuous (non-segmented) slider + horizontal drag + invertRotary.
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) => ExpressiveSlider(
              value: val,
              enableRotary: true,
              invertRotary: true,
              onChanged: (v) => setState(() => val = v),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(ExpressiveSlider), const Offset(40, 0));
      await tester.pump();
      fake.controller.add(40);
      await tester.pump();

      // Disabled slider ignores taps.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveSlider(value: 0.5, enabled: false, onChanged: (_) {}),
        ),
      );
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedAdd01));
      await tester.pump();
    });

    testWidgets('ExpressiveStepper handles buttons & rotary crown', (
      tester,
    ) async {
      final original = ExpressiveWearOsPlatform.instance;
      final fake = FakeRotaryPlatform();
      ExpressiveWearOsPlatform.instance = fake;
      addTearDown(() async {
        ExpressiveWearOsPlatform.instance = original;
        await fake.dispose();
      });

      var val = 50.0;
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) => ExpressiveStepper(
              value: val,
              buttonFilled: true,
              onChanged: (v) => setState(() => val = v),
              child: Text('${val.round()}'),
            ),
          ),
        ),
      );

      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedRemove01));
      await tester.pump();
      expect(val, 40.0);

      fake.controller.add(40);
      await tester.pump();
      expect(val, 50.0);

      fake.controller.add(-40);
      await tester.pump();
      expect(val, 40.0);
    });

    testWidgets('ExpressiveSwipeToReveal reveals actions and full-swipes', (
      tester,
    ) async {
      var deleted = false;
      var archived = false;

      await tester.pumpWidget(
        wrapWatchApp(
          Center(
            child: ExpressiveSwipeToReveal(
              primaryAction: ExpressiveSwipeToRevealAction(
                icon: HugeIcons.strokeRoundedDelete02,
                label: 'Delete',
                onPressed: () => deleted = true,
              ),
              secondaryAction: ExpressiveSwipeToRevealAction(
                icon: HugeIcons.strokeRoundedArchive01,
                onPressed: () => archived = true,
              ),
              child: const ExpressiveButton(label: 'Email'),
            ),
          ),
        ),
      );

      // Partial swipe left reveals secondary + primary buttons.
      await tester.timedDrag(
        find.text('Email'),
        const Offset(-100, 0),
        const Duration(milliseconds: 200),
      );
      await tester.pumpAndSettle();
      expect(findHugeIcon(HugeIcons.strokeRoundedArchive01), findsOneWidget);

      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedArchive01));
      await tester.pumpAndSettle();
      expect(archived, isTrue);

      // Full swipe triggers primaryAction directly.
      await tester.timedDrag(
        find.text('Email'),
        const Offset(-200, 0),
        const Duration(milliseconds: 200),
      );
      await tester.pumpAndSettle();
      expect(deleted, isTrue);
    });

    testWidgets('Controls edge branches achieve full coverage', (tester) async {
      final original = ExpressiveWearOsPlatform.instance;
      final fake = FakeRotaryPlatform();
      ExpressiveWearOsPlatform.instance = fake;
      addTearDown(() async {
        ExpressiveWearOsPlatform.instance = original;
        await fake.dispose();
      });

      // 1. Non-looping ExpressivePicker rotary limits + snap timer.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressivePicker(
            itemCount: 3,
            looping: false,
            itemBuilder: (_, i, _) => Text('Item $i'),
          ),
        ),
      );
      fake.controller.add(40);
      await tester.pump();
      fake.controller.add(40);
      await tester.pump();
      fake.controller.add(200);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      // 2. ExpressiveTimePicker timer + hour12 column taps & drags.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveTimePicker(
            mode: ExpressiveTimePickerMode.timer,
            onConfirm: (_, _, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final pickers = find.byType(ExpressivePicker);
      await tester.tap(pickers.at(0));
      await tester.drag(pickers.at(0), const Offset(0, -100));
      await tester.pumpAndSettle();
      await tester.tap(pickers.at(1));
      await tester.drag(pickers.at(1), const Offset(0, -100));
      await tester.pumpAndSettle();
      await tester.tap(pickers.at(2));
      await tester.drag(pickers.at(2), const Offset(0, -100));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveTimePicker(
            key: const ValueKey('time12h'),
            mode: ExpressiveTimePickerMode.time12h,
            initialHour: 9,
            onConfirm: (_, _, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final p12 = find.byType(ExpressivePicker);
      await tester.tap(p12.at(2));
      await tester.pump();
      fake.controller.add(100);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      // 3. Localized ExpressiveDatePicker exercises intl DateFormat.MMM paths.
      for (final loc in const [Locale('es', 'ES'), Locale('fr', 'FR')]) {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates:
                ExpressiveLocalizations.localizationsDelegates,
            supportedLocales: ExpressiveLocalizations.supportedLocales,
            locale: loc,
            home: Scaffold(
              body: SizedBox.square(
                dimension: 240,
                child: ExpressiveDatePicker(
                  initialDate: DateTime(2026, 1, 15),
                  onConfirm: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      // 4. ExpressiveDatePicker yearMonthDay + scrolling all 3 steps + back.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveDatePicker(
            order: ExpressiveDatePickerOrder.yearMonthDay,
            initialDate: DateTime(2026, 5, 15),
            onConfirm: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('date_year')),
        const Offset(0, -40),
      );
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedArrowRight01));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('date_month')),
        const Offset(0, -40),
      );
      await tester.pumpAndSettle();
      // Tap previous value on left to go back, then tap right preview to
      // advance.
      await tester.tap(find.text('2027'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jun'));
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedArrowRight01));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('date_day')),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      // 4. ExpressiveSlider remove button, segmented tap, limit haptic &
      // repaint.
      var sVal = 0.5;
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) => ExpressiveSlider(
              value: sVal,
              segments: 5,
              onChanged: (v) => setState(() => sVal = v),
            ),
          ),
        ),
      );
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedRemove01));
      await tester.pump();
      await tester.tapAt(tester.getCenter(find.byType(ExpressiveSlider)));
      await tester.pump();

      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveSlider(value: 1, enableRotary: true, onChanged: (_) {}),
        ),
      );
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveSlider(
            value: 1,
            role: ExpressiveColorRole.secondary,
            enableRotary: true,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.dark(
              primary: Colors.purple,
              secondaryContainer: Colors.teal,
              surfaceContainerHigh: Colors.pink,
            ),
          ),
          home: Scaffold(
            body: ExpressiveSlider(
              value: 1,
              role: ExpressiveColorRole.secondary,
              enableRotary: true,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: const ColorScheme.dark(
              primary: Colors.purple,
              secondaryContainer: Colors.teal,
              surfaceContainerHigh: Colors.orange,
            ),
          ),
          home: Scaffold(
            body: ExpressiveSlider(
              value: 1,
              role: ExpressiveColorRole.secondary,
              enableRotary: true,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveSlider(
            value: 1,
            role: ExpressiveColorRole.secondary,
            enableRotary: true,
            onChanged: (_) {},
          ),
        ),
      );
      fake.controller.add(40);
      await tester.pump();

      // 5. ExpressiveStepper at min (disabled minus) and at max (limit haptic).
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveStepper(
            value: 0,
            onChanged: (_) {},
            child: const Text('0'),
          ),
        ),
      );
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveStepper(
            value: 100,
            onChanged: (_) {},
            child: const Text('100'),
          ),
        ),
      );
      fake.controller.add(40);
      await tester.pump();

      // 6. ExpressiveSwipeToReveal enableFullSwipe: false + small drag close.
      await tester.pumpWidget(
        wrapWatchApp(
          Center(
            child: ExpressiveSwipeToReveal(
              enableFullSwipe: false,
              primaryAction: ExpressiveSwipeToRevealAction(
                icon: HugeIcons.strokeRoundedDelete02,
                onPressed: () {},
              ),
              child: const ExpressiveButton(label: 'Stay'),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Stay'), const Offset(-10, 0));
      await tester.pumpAndSettle();

      // 7. ExpressivePicker itemCount shrink + Slider rotary limit +
      //    ExpressiveDatePicker unbounded width fallback.
      var itemCount = 10;
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                ExpressivePicker(
                  height: 120,
                  itemCount: itemCount,
                  initialItem: 8,
                  onSelectedItemChanged: (_) {},
                  itemBuilder: (_, i, _) => Text('P$i'),
                ),
                TextButton(
                  onPressed: () => setState(() => itemCount = 4),
                  child: const Text('Shrink'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shrink'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        wrapWatchApp(ExpressiveSlider(value: 100, onChanged: (_) {})),
      );
      fake.controller.add(40);
      await tester.pump();

      // Drag slider to min to trigger gestureEnd haptic.
      var dragVal = 0.5;
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) => ExpressiveSlider(
              value: dragVal,
              onChanged: (v) => setState(() => dragVal = v),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(ExpressiveSlider), const Offset(-200, 0));
      await tester.pumpAndSettle();

      // Drag minute and second wheels in timer mode.
      await tester.pumpWidget(
        wrapWatchApp(
          ExpressiveTimePicker(
            mode: ExpressiveTimePickerMode.timer,
            initialHour: 1,
            initialMinute: 2,
            onConfirm: (_, _, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final timerWheels = find.byType(ExpressivePicker);
      await tester.tap(timerWheels.at(1));
      await tester.pumpAndSettle();
      await tester.drag(timerWheels.at(1), const Offset(0, -80));
      await tester.pumpAndSettle();
      await tester.tap(timerWheels.at(2));
      await tester.pumpAndSettle();
      await tester.drag(timerWheels.at(2), const Offset(0, -80));
      await tester.pumpAndSettle();

      // ExpressiveDatePicker with unbounded width fallback.
      await tester.pumpWidget(
        wrapWatchApp(
          OverflowBox(
            maxWidth: double.infinity,
            child: SizedBox(
              width: 192,
              height: 192,
              child: ExpressiveDatePicker(
                initialDate: DateTime(2026, 6, 15),
                onConfirm: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });
  });
}
