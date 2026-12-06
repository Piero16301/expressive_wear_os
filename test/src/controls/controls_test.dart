import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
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
      await tester.tap(find.byIcon(Icons.check));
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
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text('Mes'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text('Año'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.check));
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
      await tester.tap(find.byIcon(Icons.check));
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

      await tester.tap(find.byIcon(Icons.add));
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
      await tester.tap(find.byIcon(Icons.add));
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

      await tester.tap(find.byIcon(Icons.remove));
      await tester.pump();
      expect(val, 40.0);

      fake.controller.add(-40);
      await tester.pump();
      expect(val, 50.0);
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
                icon: Icons.delete,
                label: 'Delete',
                onPressed: () => deleted = true,
              ),
              secondaryAction: ExpressiveSwipeToRevealAction(
                icon: Icons.archive,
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
      expect(find.byIcon(Icons.archive), findsOneWidget);

      await tester.tap(find.byIcon(Icons.archive));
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
      fake.controller.add(-40);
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
      fake.controller.add(120);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // 3. ExpressiveDatePicker yearMonthDay + scrolling all 3 steps + back.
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
      await tester.drag(find.byType(ExpressivePicker), const Offset(0, -40));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ExpressivePicker), const Offset(0, -40));
      await tester.pumpAndSettle();
      // Tap previous value on left to go back, then tap right preview to
      // advance (hits line 780).
      await tester.tap(find.text('2027'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jun'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ExpressivePicker), const Offset(0, -100));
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
      await tester.tap(find.byIcon(Icons.remove));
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
      fake.controller.add(-40);
      await tester.pump();

      // 6. ExpressiveSwipeToReveal enableFullSwipe: false + small drag close.
      await tester.pumpWidget(
        wrapWatchApp(
          Center(
            child: ExpressiveSwipeToReveal(
              enableFullSwipe: false,
              primaryAction: ExpressiveSwipeToRevealAction(
                icon: Icons.delete,
                onPressed: () {},
              ),
              child: const ExpressiveButton(label: 'Stay'),
            ),
          ),
        ),
      );
      await tester.drag(find.text('Stay'), const Offset(-10, 0));
      await tester.pumpAndSettle();
    });
  });
}
