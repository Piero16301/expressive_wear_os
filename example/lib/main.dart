import 'dart:math' as math;
import 'dart:typed_data';

import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:material_ui/material_ui.dart';

// Minimal 1x1 solid-colored PNGs for offline-safe MemoryImage previews.
Uint8List _solidPng(int r, int g, int b) {
  // Valid 1x1 RGB PNG is easiest with a tiny uncompressed BMP for MemoryImage.
  final bytes = Uint8List(58);
  final bd = ByteData.sublistView(bytes);
  // BMP Header (14 bytes)
  bytes[0] = 0x42; // 'B'
  bytes[1] = 0x4D; // 'M'
  bd.setUint32(2, 58, Endian.little);
  bd.setUint32(10, 54, Endian.little);
  // DIB Header (40 bytes)
  bd.setUint32(14, 40, Endian.little);
  bd.setInt32(18, 1, Endian.little); // width
  bd.setInt32(22, 1, Endian.little); // height
  bd.setUint16(26, 1, Endian.little); // planes
  bd.setUint16(28, 24, Endian.little); // bpp
  // Pixel data (BGR + 1 byte padding)
  bytes[54] = b;
  bytes[55] = g;
  bytes[56] = r;
  bytes[57] = 0;
  return bytes;
}

void main() {
  runApp(const ExpressiveWearExampleApp());
}

class ExpressiveWearExampleApp extends StatefulWidget {
  const ExpressiveWearExampleApp({super.key});

  @override
  State<ExpressiveWearExampleApp> createState() =>
      _ExpressiveWearExampleAppState();
}

class _ExpressiveWearExampleAppState extends State<ExpressiveWearExampleApp> {
  static const _seeds = [
    ('Purple', Color(0xFFD0BCFF)),
    ('Sage', Color(0xFF7FD5B8)),
    ('Amber', Color(0xFFFFB77C)),
    ('Sky', Color(0xFF7DD3FC)),
  ];

  int _seedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final (seedName, seedColor) = _seeds[_seedIndex];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ExpressiveWearTheme.buildThemeData(seedColor: seedColor),
      home: WearShowcaseHome(
        seedName: seedName,
        onCycleTheme: () {
          setState(() => _seedIndex = (_seedIndex + 1) % _seeds.length);
        },
      ),
    );
  }
}

class WearShowcaseHome extends StatefulWidget {
  const WearShowcaseHome({
    required this.seedName,
    required this.onCycleTheme,
    super.key,
  });

  final String seedName;
  final VoidCallback onCycleTheme;

  @override
  State<WearShowcaseHome> createState() => _WearShowcaseHomeState();
}

class _WearShowcaseHomeState extends State<WearShowcaseHome> {
  final PageController _pageController = PageController();
  final ScrollController _listScrollController = ScrollController();
  int _currentPage = 0;
  int _selectedSport = 1;
  String _selectedTimer = '1:00';

  late final ImageProvider _mediaImage1 = MemoryImage(_solidPng(64, 92, 128));
  late final ImageProvider _mediaImage2 = MemoryImage(_solidPng(124, 72, 118));
  late final ImageProvider _mediaImage3 = MemoryImage(_solidPng(52, 116, 102));
  late final ImageProvider _newsImage = MemoryImage(_solidPng(36, 78, 68));

  @override
  void dispose() {
    _pageController.dispose();
    _listScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      // 1. ExpressiveScrollbar + ExpressiveScrollItem + ScrollEdgeButton
      _ScrollableWorkoutsPage(controller: _listScrollController),

      // 2. Scaffold + Header + GraphDataCard + BottomLabel
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.bolt,
          title: 'Steps',
        ),
        body: const ExpressiveGraphDataCard(
          value: '8,234',
          subtitle: '1,766 left',
          progress: 0.82,
          iconData: Icons.directions_walk,
        ),
        bottom: ExpressiveBottomLabel(
          label: 'Theme: ${widget.seedName} (tap)',
          value: '10,000 goal',
          iconData: Icons.palette_outlined,
          onTap: widget.onCycleTheme,
        ),
      ),

      // 2. ExpressiveButton + ExpressiveEdgeButton
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.fitness_center,
          title: 'Exercise',
          showTitleOnSmallScreen: false,
        ),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExpressiveButton(
              iconData: Icons.directions_bike,
              label: 'Cycle',
              secondaryLabel: '45 min • High',
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              onPressed: () {},
            ),
            const SizedBox(height: 4),
            ExpressiveButton(
              iconData: Icons.directions_run,
              label: 'Run',
              secondaryLabel: '30 min • Low',
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              onPressed: () {},
            ),
          ],
        ),
        bottom: ExpressiveEdgeButton(
          label: 'More',
          size: ExpressiveEdgeButtonSize.extraSmall,
          onPressed: () {},
        ),
      ),

      // 3. ExpressiveButtonGroup + ExpressiveIconButton
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.bolt,
          title: 'Workouts',
        ),
        body: ExpressiveButtonGroup(
          items: [
            ExpressiveButtonGroupItem(
              child: ExpressiveIconButton(
                iconData: Icons.directions_run,
                shape: ExpressiveIconButtonShape.verticalPill,
                selected: _selectedSport == 0,
                onPressed: () => setState(() => _selectedSport = 0),
              ),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveIconButton(
                iconData: Icons.directions_bike,
                shape: ExpressiveIconButtonShape.circle,
                selected: _selectedSport == 1,
                onPressed: () => setState(() => _selectedSport = 1),
              ),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveIconButton(
                iconData: Icons.self_improvement,
                shape: ExpressiveIconButtonShape.roundedSquare,
                selected: _selectedSport == 2,
                onPressed: () => setState(() => _selectedSport = 2),
              ),
            ),
          ],
        ),
        bottom: ExpressiveEdgeButton(
          label: 'More',
          variant: ExpressiveVariant.surface,
          onPressed: () {},
        ),
      ),

      // 4. ExpressiveButtonGroup.responsive + ExpressiveTextButton
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.timer_outlined,
          title: 'Timers',
        ),
        body: ExpressiveButtonGroup.responsive(
          smallMaxItemsPerRow: 2,
          largeMaxItemsPerRow: 3,
          smallItems: [
            for (final t in const ['1:00', '05', '15', '30'])
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(
                  label: t,
                  selected: _selectedTimer == t,
                  onPressed: () => setState(() => _selectedTimer = t),
                ),
              ),
          ],
          largeItems: [
            for (final t in const ['1:00', '05', '15', '30', '45'])
              ExpressiveButtonGroupItem(
                child: ExpressiveTextButton(
                  label: t,
                  selected: _selectedTimer == t,
                  onPressed: () => setState(() => _selectedTimer = t),
                ),
              ),
          ],
        ),
        bottom: ExpressiveEdgeButton(
          label: 'Start',
          variant: ExpressiveVariant.filled,
          onPressed: () {},
        ),
      ),

      // 5. ExpressiveButtonGroup.asymmetric + icon-only EdgeButton
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.map_outlined,
          title: 'Maps',
          showTitleOnSmallScreen: false,
        ),
        body: ExpressiveButtonGroup.asymmetric(
          primary: ExpressiveTextButton(
            iconData: Icons.home_outlined,
            label: 'Home',
            variant: ExpressiveVariant.filled,
            onPressed: () {},
          ),
          secondary: [
            ExpressiveTextButton(
              iconData: Icons.directions_bus,
              label: '32m',
              onPressed: () {},
            ),
            ExpressiveTextButton(
              iconData: Icons.directions_car,
              label: '12m',
              onPressed: () {},
            ),
          ],
        ),
        bottom: ExpressiveEdgeButton(
          iconData: Icons.location_on_outlined,
          semanticLabel: 'Search location',
          variant: ExpressiveVariant.surface,
          onPressed: () {},
        ),
      ),

      // 6. ExpressiveDataCard (compact & large)
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.wb_sunny_outlined,
          title: 'Weather',
        ),
        body: const ExpressiveButtonGroup(
          items: [
            ExpressiveButtonGroupItem(
              child: ExpressiveDataCard(
                iconData: Icons.wb_sunny,
                value: '69°',
                unit: 'NOW',
                variant: ExpressiveVariant.filled,
              ),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveDataCard(
                title: 'Max',
                value: '74°',
                unit: '2PM',
                size: ExpressiveDataCardSize.large,
              ),
            ),
          ],
        ),
        bottom: const ExpressiveBottomLabel(value: 'Mostly sunny'),
      ),

      // 7. ExpressiveAvatarButton (initials + image)
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.contacts_outlined,
          title: 'Contacts',
        ),
        body: ExpressiveButtonGroup(
          items: [
            ExpressiveButtonGroupItem(
              child: ExpressiveAvatarButton(
                image: _mediaImage1,
                semanticLabel: 'Contact photo',
                onPressed: () {},
              ),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveAvatarButton(
                initials: 'AB',
                role: ExpressiveColorRole.secondary,
                onPressed: () {},
              ),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveAvatarButton(
                initials: 'CD',
                role: ExpressiveColorRole.tertiary,
                onPressed: () {},
              ),
            ),
          ],
        ),
        bottom: ExpressiveEdgeButton(label: 'More', onPressed: () {}),
      ),

      // 8. ExpressiveImageButton
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.music_note,
          title: 'Music',
        ),
        body: ExpressiveButtonGroup(
          items: [
            ExpressiveButtonGroupItem(
              child: ExpressiveImageButton(
                image: _mediaImage1,
                label: 'Chill',
                onPressed: () {},
              ),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveImageButton(
                image: _mediaImage2,
                iconData: Icons.play_arrow,
                onPressed: () {},
              ),
            ),
            ExpressiveButtonGroupItem(
              child: ExpressiveImageButton(
                image: _mediaImage3,
                label: 'Run',
                onPressed: () {},
              ),
            ),
          ],
        ),
        bottom: ExpressiveEdgeButton(
          label: 'Browse',
          variant: ExpressiveVariant.filled,
          onPressed: () {},
        ),
      ),

      // 9. ExpressiveTitleCard
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.article_outlined,
          title: 'Latest News',
        ),
        body: ExpressiveTitleCard(
          title: 'Rare bees discovered',
          subtitle: 'Nature News',
          backgroundImage: _newsImage,
          titleMaxLines: 2,
          onTap: () {},
        ),
        bottom: ExpressiveEdgeButton(
          label: 'More',
          size: ExpressiveEdgeButtonSize.extraSmall,
          onPressed: () {},
        ),
      ),

      // 10. ExpressiveAppCard
      ExpressiveTileScaffold(
        header: const ExpressiveTileHeader(
          iconData: Icons.chat_outlined,
          title: 'Messages',
        ),
        body: ExpressiveAppCard(
          appIconData: Icons.chat_bubble_outline,
          appName: 'Alex',
          time: '2m',
          title: 'Evening run?',
          body: 'Meet at the trailhead at 6:30 PM.',
          bodyMaxLines: 2,
          onTap: () {},
        ),
      ),

      // 11. ExpressiveChart.bar, ExpressiveChart.line & ArcProgressIndicator
      const ExpressiveTileScaffold(
        header: ExpressiveTileHeader(
          iconData: Icons.bar_chart,
          title: 'Activity',
        ),
        body: Row(
          children: [
            Expanded(
              flex: 2,
              child: ExpressiveChart.bar(
                height: 82,
                entries: [
                  ExpressiveChartEntry(value: 0.3, label: 'M'),
                  ExpressiveChartEntry(
                    value: 2.0,
                    label: 'T',
                    highlighted: true,
                  ),
                  ExpressiveChartEntry(value: 1.4, label: 'W'),
                  ExpressiveChartEntry(value: 1.8, label: 'T'),
                ],
                yAxisLabels: ['2h', '0m'],
              ),
            ),
            SizedBox(width: 6),
            Expanded(
              flex: 2,
              child: ExpressiveChart.line(
                height: 82,
                entries: [
                  ExpressiveChartEntry(value: 10),
                  ExpressiveChartEntry(value: 26, highlighted: true),
                  ExpressiveChartEntry(value: 18),
                  ExpressiveChartEntry(value: 24),
                ],
              ),
            ),
          ],
        ),
        bottom: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExpressiveArcProgressIndicator(
              progress: 0.75,
              size: 28,
              strokeWidth: 3.5,
              iconData: Icons.local_fire_department,
              iconSize: 12,
            ),
            SizedBox(width: 6),
            Flexible(child: ExpressiveBottomLabel(value: '3 day streak')),
          ],
        ),
      ),
    ];

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: tiles.length,
              onPageChanged: (index) => setState(() => _currentPage = index),
              itemBuilder: (context, index) => tiles[index],
            ),
            IgnorePointer(
              child: _CurvedPageIndicator(
                pageCount: tiles.length,
                currentPage: _currentPage,
                activeColor: Theme.of(context).colorScheme.onSurface,
                inactiveColor: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurvedPageIndicator extends StatelessWidget {
  const _CurvedPageIndicator({
    required this.pageCount,
    required this.currentPage,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int pageCount;
  final int currentPage;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _CurvedPageIndicatorPainter(
        pageCount: pageCount,
        currentPage: currentPage,
        activeColor: activeColor,
        inactiveColor: inactiveColor,
      ),
    );
  }
}

class _CurvedPageIndicatorPainter extends CustomPainter {
  const _CurvedPageIndicatorPainter({
    required this.pageCount,
    required this.currentPage,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int pageCount;
  final int currentPage;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (pageCount <= 1) return;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 5;
    if (radius <= 0) return;

    const angularStep = 0.085;
    final totalAngle = angularStep * (pageCount - 1);
    // Centered at the bottom of the circle (+pi / 2), ordered left-to-right.
    final startAngle = math.pi / 2 + totalAngle / 2;

    for (var i = 0; i < pageCount; i++) {
      final angle = startAngle - i * angularStep;
      final offset = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final isCurrent = i == currentPage;
      final paint = Paint()
        ..color = isCurrent ? activeColor : inactiveColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(offset, isCurrent ? 2.5 : 1.7, paint);
    }
  }

  @override
  bool shouldRepaint(_CurvedPageIndicatorPainter oldDelegate) {
    return oldDelegate.pageCount != pageCount ||
        oldDelegate.currentPage != currentPage ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor;
  }
}

class _ScrollableWorkoutsPage extends StatelessWidget {
  const _ScrollableWorkoutsPage({required this.controller});

  final ScrollController controller;

  static const _workouts = [
    (Icons.directions_run, 'Run', 'Outdoor • GPS'),
    (Icons.directions_bike, 'Cycle', '45 min • High'),
    (Icons.pool, 'Swim', 'Pool • 25m'),
    (Icons.self_improvement, 'Yoga', '20 min • Calm'),
    (Icons.fitness_center, 'Strength', 'Upper body'),
    (Icons.hiking, 'Hike', 'Trail • Elevation'),
    (Icons.rowing, 'Rowing', 'Indoor • Cardio'),
  ];

  @override
  Widget build(BuildContext context) {
    return ExpressiveScrollbar(
      controller: controller,
      child: Stack(
        children: [
          ListView.separated(
            controller: controller,
            // 56 dp bottom padding = 46 dp EdgeButton + 10 dp breathing gap
            // so the last item scrolls above the button before it appears.
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 56),
            itemCount: _workouts.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              if (index == 0) {
                return const ExpressiveTileHeader(
                  iconData: Icons.bolt,
                  title: 'All Workouts',
                );
              }
              final (icon, title, subtitle) = _workouts[index - 1];
              return ExpressiveScrollItem(
                scrollController: controller,
                child: ExpressiveButton(
                  iconData: icon,
                  label: title,
                  secondaryLabel: subtitle,
                  onPressed: () {},
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Center(
              child: ExpressiveScrollEdgeButton(
                controller: controller,
                label: 'Start',
                onPressed: () => controller.animateTo(
                  0,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
