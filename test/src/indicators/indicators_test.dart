import 'package:expressive_wear_os/expressive_wear_os.dart';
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
  });
}
