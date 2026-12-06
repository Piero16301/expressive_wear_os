import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Charts & ArcProgressIndicator', () {
    testWidgets('ExpressiveArcProgressIndicator variants & segments render', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWatchApp(
          const Stack(
            fit: StackFit.expand,
            children: [
              ExpressiveArcProgressIndicator.fullScreen(
                progress: 1.25,
                segments: 8,
                allowOverflow: true,
                animate: false,
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExpressiveArcProgressIndicator(
                      progress: 0.5,
                      gapType: ExpressiveProgressGapType.full,
                      strokeWidthPreset: ExpressiveProgressStrokeWidth.small,
                      iconData: Icons.bolt,
                      animate: false,
                    ),
                    ExpressiveArcProgressIndicator(
                      progress: 0,
                      enabled: false,
                      animate: false,
                    ),
                    ExpressiveArcProgressIndicator(
                      progress: 1,
                      segments: 4,
                      animate: false,
                    ),
                    ExpressiveArcProgressIndicator(
                      progress: 0.65,
                      segments: 4,
                      animate: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveArcProgressIndicator), findsNWidgets(5));

      // Trigger shouldRepaint by updating animated progress.
      await tester.pumpWidget(
        wrapWatchApp(
          const Center(child: ExpressiveArcProgressIndicator(progress: 0.25)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 40));
      await tester.pumpWidget(
        wrapWatchApp(
          const Center(child: ExpressiveArcProgressIndicator(progress: 0.9)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 40));
    });

    testWidgets('ExpressiveChart renders bar and line types', (tester) async {
      const entries = [
        ExpressiveChartEntry(label: 'M', value: 20),
        ExpressiveChartEntry(label: 'T', value: 45, highlighted: true),
        ExpressiveChartEntry(label: 'W', value: 30),
      ];

      await tester.pumpWidget(
        wrapWatchApp(
          const Column(
            children: [
              Expanded(
                child: ExpressiveChart.bar(
                  entries: entries,
                  semanticLabel: 'Bars',
                  animate: false,
                ),
              ),
              Expanded(
                child: ExpressiveChart.line(
                  entries: entries,
                  semanticLabel: 'Line',
                  animate: false,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExpressiveChart), findsNWidgets(2));

      // Overflow fullScreen arc + chart single-entry, minimal bar, yAxisLabels,
      // and shouldRepaint branches.
      final chartEntries = [
        // Non-const call exercises runtime constructor coverage.
        // ignore: prefer_const_constructors
        ExpressiveChartEntry(label: 'A', value: 0),
        const ExpressiveChartEntry(label: 'B', value: 50, highlighted: true),
      ];
      final singleEntry = [const ExpressiveChartEntry(value: 25)];

      final overflowVal = [1.35].first;
      await tester.pumpWidget(
        wrapWatchApp(
          Column(
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: ExpressiveArcProgressIndicator.fullScreen(
                  progress: overflowVal,
                  allowOverflow: true,
                  animate: false,
                ),
              ),
              Expanded(
                child: ExpressiveChart.bar(
                  entries: chartEntries,
                  yAxisLabels: const ['0', '50'],
                  showYAxisLabels: true,
                  animate: false,
                ),
              ),
              Expanded(
                child: ExpressiveChart.line(
                  entries: singleEntry,
                  yAxisLabels: const ['0', '25'],
                  showYAxisLabels: true,
                  animate: false,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      // Rebuild changing one painter property at a time to cover all
      // shouldRepaint branches in _BarChartPainter & _LineChartPainter.
      for (final cfg in [
        (Colors.red, Colors.amber, Colors.grey, Colors.white, false),
        (Colors.red, Colors.blue, Colors.grey, Colors.white, false),
        (Colors.red, Colors.blue, Colors.black, Colors.white, false),
        (Colors.red, Colors.blue, Colors.black, Colors.cyan, false),
        (Colors.red, Colors.blue, Colors.black, Colors.cyan, true),
      ]) {
        await tester.pumpWidget(
          wrapWatchApp(
            Column(
              children: [
                Expanded(
                  child: ExpressiveChart.bar(
                    entries: chartEntries,
                    barColor: cfg.$1,
                    highlightColor: cfg.$2,
                    mutedColor: cfg.$3,
                    gridColor: cfg.$4,
                    showGridLines: cfg.$5,
                    animate: false,
                  ),
                ),
                Expanded(
                  child: ExpressiveChart.line(
                    entries: singleEntry,
                    barColor: cfg.$1,
                    highlightColor: cfg.$2,
                    gridColor: cfg.$4,
                    showGridLines: cfg.$5,
                    animate: false,
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pump();
      }
    });
  });
}
