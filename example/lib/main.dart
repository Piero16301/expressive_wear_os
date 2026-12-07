import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os_example/src/pages/pages.dart';
import 'package:expressive_wear_os_example/src/utils/sample_images.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ExpressiveWearExampleApp());
}

/// Example Wear OS application demonstrating all components, dynamic
/// [ExpressiveTheme] (`light`, `dark`, `system`), 19 [ExpressiveColors],
/// 9 [ExpressiveFonts], 6 [ExpressiveLanguages], and shared models.
class ExpressiveWearExampleApp extends StatefulWidget {
  const new({super.key});

  @override
  State<ExpressiveWearExampleApp> createState() =>
      _ExpressiveWearExampleAppState();
}

class _ExpressiveWearExampleAppState extends State<ExpressiveWearExampleApp> {
  static final List<Color> _paletteColors = ExpressiveColors.palette.values
      .toList(growable: false);

  ThemeMode _themeMode = ThemeMode.dark;
  Color _seedColor = ExpressiveColors.defaultColor;
  String _fontFamily = ExpressiveFonts.defaultFont;
  Locale _locale = ExpressiveLanguages.defaultLocale;

  void _cycleSeedColor() {
    final currentIndex = _paletteColors.indexWhere(
      (c) => c.toARGB32() == _seedColor.toARGB32(),
    );
    final nextIndex = (currentIndex + 1) % _paletteColors.length;
    setState(() => _seedColor = _paletteColors[nextIndex]);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ExpressiveTheme.light(
        baseColor: _seedColor,
        fontFamily: _fontFamily,
      ),
      darkTheme: ExpressiveTheme.dark(
        baseColor: _seedColor,
        fontFamily: _fontFamily,
      ),
      locale: _locale,
      supportedLocales: ExpressiveLanguages.supportedLocales,
      localizationsDelegates: ExpressiveLocalizations.localizationsDelegates,
      home: WearCatalogHome(
        themeMode: _themeMode,
        seedColor: _seedColor,
        fontFamily: _fontFamily,
        locale: _locale,
        onCycleColor: _cycleSeedColor,
        onThemeModeChanged: (m) => setState(() => _themeMode = m),
        onSeedColorChanged: (c) => setState(() => _seedColor = c),
        onFontFamilyChanged: (f) => setState(() => _fontFamily = f),
        onLocaleChanged: (l) => setState(() => _locale = l),
      ),
    );
  }
}

class WearCatalogHome extends StatefulWidget {
  const new({
    required this.themeMode,
    required this.seedColor,
    required this.fontFamily,
    required this.locale,
    required this.onCycleColor,
    required this.onThemeModeChanged,
    required this.onSeedColorChanged,
    required this.onFontFamilyChanged,
    required this.onLocaleChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final Color seedColor;
  final String fontFamily;
  final Locale locale;
  final VoidCallback onCycleColor;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<Color> onSeedColorChanged;
  final ValueChanged<String> onFontFamilyChanged;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<WearCatalogHome> createState() => _WearCatalogHomeState();
}

class _WearCatalogHomeState extends State<WearCatalogHome> {
  final PageController _pageController = PageController();
  double _currentPage = 0;

  late final ImageProvider _img1 = MemoryImage(solidBmp(56, 86, 128));
  late final ImageProvider _img2 = MemoryImage(solidBmp(120, 68, 114));
  late final ImageProvider _img3 = MemoryImage(solidBmp(46, 112, 98));

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.hasClients && _pageController.page != null) {
        setState(() => _currentPage = _pageController.page!);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ButtonsShowcasePage(
        seedColor: widget.seedColor,
        onCycleTheme: widget.onCycleColor,
        img: _img1,
      ),
      ThemeAndLocalizationPage(
        themeMode: widget.themeMode,
        seedColor: widget.seedColor,
        fontFamily: widget.fontFamily,
        locale: widget.locale,
        onThemeModeChanged: widget.onThemeModeChanged,
        onSeedColorChanged: widget.onSeedColorChanged,
        onFontFamilyChanged: widget.onFontFamilyChanged,
        onLocaleChanged: widget.onLocaleChanged,
      ),
      const ModelsShowcasePage(),
      const SelectionAndTogglesPage(),
      CardsAvatarsAndSwipePage(img1: _img1, img2: _img2, img3: _img3),
      const IndicatorsAndProgressPage(),
      const SliderAndStepperPage(),
      const PickersShowcasePage(),
      const DialogsAndOverlaysPage(),
      MediaPlayerShowcasePage(artwork: _img2),
      const ShapesAndTilesPage(),
      const ScrollShowcasePage(),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView(controller: _pageController, children: pages),
          const ExpressiveTimeText(),
          ExpressivePageIndicator(
            pageCount: pages.length,
            currentPage: _currentPage,
          ),
        ],
      ),
    );
  }
}
