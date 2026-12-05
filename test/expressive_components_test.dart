import 'dart:typed_data';

import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// 1x1 transparent PNG bytes for testing image-based components without assets.
final Uint8List _kTransparentPng = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

Widget _wrapWatch(
  Widget child, {
  Size size = const Size(240, 240),
  Color seedColor = const Color(0xFF4CAF50),
}) {
  return MaterialApp(
    theme: ExpressiveWearTheme.buildThemeData(
      seedColor: seedColor,
      tokens: const ExpressiveWearTheme(hapticFeedback: false),
    ),
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: Center(
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    ),
  );
}

void main() {
  group('Theme color inheritance', () {
    testWidgets(
      'components automatically inherit active ThemeData ColorScheme',
      (tester) async {
        final customScheme = ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF5722),
          brightness: Brightness.dark,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(colorScheme: customScheme),
            home: Scaffold(
              body: Center(
                child: ExpressiveButton(
                  label: 'Run',
                  variant: ExpressiveVariant.filled,
                  onPressed: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final material = tester.widget<Material>(
          find.descendant(
            of: find.byType(ExpressiveButton),
            matching: find.byType(Material),
          ),
        );
        expect(material.color, customScheme.primary);
      },
    );
  });

  group('Layout components', () {
    testWidgets('ExpressiveTileScaffold, Header and BottomLabel render', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWatch(
          const ExpressiveTileScaffold(
            clipRound: true,
            header: ExpressiveTileHeader(iconData: Icons.bolt, title: 'Steps'),
            body: ExpressiveGraphDataCard(
              value: '8,234',
              subtitle: '1,766 left',
              progress: 0.82,
              iconData: Icons.directions_walk,
            ),
            bottom: ExpressiveBottomLabel(
              label: 'Daily goal',
              value: '10,000',
              iconData: Icons.flag,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Steps'), findsOneWidget);
      expect(find.text('8,234'), findsOneWidget);
      expect(find.text('1,766 left'), findsOneWidget);
      expect(find.text('Daily goal'), findsOneWidget);
      expect(find.text('10,000'), findsOneWidget);
    });

    testWidgets('ExpressiveButtonGroup adapts across 225dp breakpoint', (
      tester,
    ) async {
      Widget buildResponsive() => ExpressiveTileScaffold(
        body: ExpressiveButtonGroup.responsive(
          smallItems: [
            ExpressiveButtonGroupItem(
              child: ExpressiveTextButton(label: 'S1', onPressed: () {}),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveTextButton(label: 'S2', onPressed: () {}),
            ),
          ],
          largeItems: [
            ExpressiveButtonGroupItem(
              child: ExpressiveTextButton(label: 'L1', onPressed: () {}),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveTextButton(label: 'L2', onPressed: () {}),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveTextButton(label: 'L3', onPressed: () {}),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        _wrapWatch(buildResponsive(), size: const Size(192, 192)),
      );
      await tester.pumpAndSettle();
      expect(find.text('S1'), findsOneWidget);
      expect(find.text('L1'), findsNothing);

      await tester.pumpWidget(_wrapWatch(buildResponsive()));
      await tester.pumpAndSettle();
      expect(find.text('L1'), findsOneWidget);
      expect(find.text('S1'), findsNothing);
    });

    testWidgets(
      'ExpressiveButtonGroup.asymmetric renders primary & secondary',
      (tester) async {
        await tester.pumpWidget(
          _wrapWatch(
            ExpressiveTileScaffold(
              body: ExpressiveButtonGroup.asymmetric(
                primary: ExpressiveTextButton(
                  label: 'Home',
                  iconData: Icons.home,
                  onPressed: () {},
                ),
                secondary: [
                  ExpressiveTextButton(
                    label: '32m',
                    iconData: Icons.directions_bus,
                    onPressed: () {},
                  ),
                  ExpressiveTextButton(
                    label: '12m',
                    iconData: Icons.directions_car,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Home'), findsOneWidget);
        expect(find.text('32m'), findsOneWidget);
        expect(find.text('12m'), findsOneWidget);
      },
    );
  });

  group('Button components', () {
    testWidgets('all buttons render and trigger onPressed', (tester) async {
      var taps = 0;
      final memImage = MemoryImage(_kTransparentPng);

      await tester.pumpWidget(
        _wrapWatch(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveButton(
                  label: 'Cycle',
                  secondaryLabel: '45 min',
                  iconData: Icons.directions_bike,
                  onPressed: () => taps++,
                ),
                ExpressiveIconButton(
                  iconData: Icons.fitness_center,
                  selected: true,
                  onPressed: () => taps++,
                ),
                ExpressiveTextButton(
                  label: '1:00',
                  secondaryLabel: 'Min',
                  onPressed: () => taps++,
                ),
                ExpressiveAvatarButton(initials: 'AB', onPressed: () => taps++),
                ExpressiveImageButton(
                  image: memImage,
                  label: 'Mix',
                  width: 64,
                  height: 64,
                  onPressed: () => taps++,
                ),
                ExpressiveEdgeButton(label: 'More', onPressed: () => taps++),
              ],
            ),
          ),
          size: const Size(240, 480),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cycle'));
      await tester.tap(find.byIcon(Icons.fitness_center));
      await tester.tap(find.text('1:00'));
      await tester.tap(find.text('AB'));
      await tester.tap(find.text('Mix'));
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(taps, 6);
    });
  });

  group('Cards and charts', () {
    testWidgets('DataCard, TitleCard, AppCard and Charts render cleanly', (
      tester,
    ) async {
      final memImage = MemoryImage(_kTransparentPng);

      await tester.pumpWidget(
        _wrapWatch(
          SingleChildScrollView(
            child: Column(
              children: [
                const ExpressiveDataCard(
                  title: 'Max spd',
                  value: '46.5',
                  unit: 'mph',
                ),
                ExpressiveTitleCard(
                  title: 'Breaking headline',
                  subtitle: 'Nature News',
                  backgroundImage: memImage,
                ),
                const ExpressiveAppCard(
                  appName: 'Messages',
                  time: '2m',
                  title: 'Alex',
                  body: 'See you at the park!',
                  appIconData: Icons.chat_bubble,
                ),
                const ExpressiveChart.bar(
                  entries: [
                    ExpressiveChartEntry(value: 0.2, label: 'M'),
                    ExpressiveChartEntry(
                      value: 1.8,
                      label: 'T',
                      highlighted: true,
                    ),
                    ExpressiveChartEntry(value: 1.2, label: 'W'),
                  ],
                  yAxisLabels: ['2h', '1h', '0m'],
                ),
                const ExpressiveChart.line(
                  entries: [
                    ExpressiveChartEntry(value: 10),
                    ExpressiveChartEntry(value: 25, highlighted: true),
                    ExpressiveChartEntry(value: 18),
                  ],
                ),
              ],
            ),
          ),
          size: const Size(240, 600),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('46.5'), findsOneWidget);
      expect(find.text('Breaking headline'), findsOneWidget);
      expect(find.text('Alex'), findsOneWidget);
      expect(find.text('2h'), findsOneWidget);
      expect(find.byType(ExpressiveChart), findsNWidgets(2));
    });
  });

  group('Scroll components', () {
    testWidgets(
      'ExpressiveScrollbar & ExpressiveScrollEdgeButton expand at list end',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        var tapped = false;

        await tester.pumpWidget(
          _wrapWatch(
            ExpressiveScrollbar(
              controller: controller,
              child: Stack(
                children: [
                  ListView.builder(
                    controller: controller,
                    itemCount: 12,
                    itemBuilder: (context, index) => ExpressiveScrollItem(
                      scrollController: controller,
                      child: SizedBox(
                        height: 44,
                        child: ExpressiveButton(
                          label: 'Item $index',
                          onPressed: () {},
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: ExpressiveScrollEdgeButton(
                        controller: controller,
                        label: 'More',
                        onPressed: () => tapped = true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // At top of list, edge button is hidden.
        expect(find.byType(ExpressiveEdgeButton), findsNothing);

        // Scroll to the bottom of the list.
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pumpAndSettle();

        expect(find.byType(ExpressiveEdgeButton), findsOneWidget);

        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        expect(tapped, isTrue);

        // Advance past the 1500ms scrollbar auto-hide timer.
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      },
    );
  });
}
