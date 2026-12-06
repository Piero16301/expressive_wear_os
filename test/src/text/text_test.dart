import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Text & TimeText', () {
    testWidgets('ListHeader, ListSubHeader, BodyText & CaptionText render', (
      tester,
    ) async {
      final labels = [
        'Top Header',
        'Subheader',
        'Body paragraph',
        'Caption note',
      ];
      await tester.pumpWidget(
        wrapWatchApp(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveListHeader(text: labels[0]),
                const ExpressiveListHeader(
                  text: 'Mid Header',
                  placement: ExpressiveListHeaderPlacement.pageMid,
                  textAlign: TextAlign.start,
                ),
                ExpressiveListSubHeader(text: labels[1], iconData: Icons.star),
                ExpressiveBodyText(labels[2]),
                ExpressiveCaptionText(labels[3]),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Top Header'), findsOneWidget);
      expect(find.text('Mid Header'), findsOneWidget);
      expect(find.text('Subheader'), findsOneWidget);
      expect(find.text('Body paragraph'), findsOneWidget);
      expect(find.text('Caption note'), findsOneWidget);
    });

    testWidgets('ExpressiveCurvedText & ExpressiveTimeText render', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWatchApp(
          Stack(
            fit: StackFit.expand,
            children: [
              ExpressiveTimeText(
                time: DateTime(2026, 12, 5, 14, 5),
                use24HourFormat: false,
                leadingText: 'Run',
                textScaleFactor: 1.24,
              ),
              const ExpressiveCurvedText(
                text: 'Bottom Curved',
                placement: ExpressiveCurvedTextPlacement.bottom,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveTimeText), findsOneWidget);
      expect(find.byType(ExpressiveCurvedText), findsNWidgets(2));

      // Top CurvedText default style + shouldRepaint + live TimeText timer.
      await tester.pumpWidget(
        wrapWatchApp(
          const Stack(
            fit: StackFit.expand,
            children: [
              ExpressiveTimeText(key: ValueKey('live_time')),
              ExpressiveCurvedText(text: 'Top'),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      for (final cfg in [
        (
          const TextStyle(fontSize: 16),
          ExpressiveCurvedTextPlacement.top,
          11.0,
        ),
        (
          const TextStyle(fontSize: 16),
          ExpressiveCurvedTextPlacement.bottom,
          11.0,
        ),
        (
          const TextStyle(fontSize: 16),
          ExpressiveCurvedTextPlacement.bottom,
          14.0,
        ),
      ]) {
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveCurvedText(
              text: 'Top',
              style: cfg.$1,
              placement: cfg.$2,
              inset: cfg.$3,
            ),
          ),
        );
        await tester.pump();
      }
    });
  });
}
