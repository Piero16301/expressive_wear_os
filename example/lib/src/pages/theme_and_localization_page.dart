import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive showcase of [ExpressiveTheme] (`light`, `dark`, `system`),
/// [ExpressiveColors.palette] (19 colors), [ExpressiveFonts.availableFonts]
/// (9 fonts), and [ExpressiveLanguages.supportedLocales] (6 languages).
class ThemeAndLocalizationPage extends StatefulWidget {
  const new({
    required this.themeMode,
    required this.seedColor,
    required this.fontFamily,
    required this.locale,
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
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<Color> onSeedColorChanged;
  final ValueChanged<String> onFontFamilyChanged;
  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<ThemeAndLocalizationPage> createState() =>
      _ThemeAndLocalizationPageState();
}

class _ThemeAndLocalizationPageState extends State<ThemeAndLocalizationPage> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _fontDisplayName(String family) {
    for (final entry in ExpressiveFonts.availableFonts.entries) {
      if (entry.value == family) return entry.key;
    }
    return family;
  }

  @override
  Widget build(BuildContext context) {
    return ExpressiveScrollbar(
      controller: _controller,
      child: ListView(
        controller: _controller,
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 38),
        children: [
          const ExpressiveListHeader(text: 'Theme & L10n'),

          // 1. ThemeMode (Light / Dark / System)
          ExpressiveListSubHeader(
            text: 'Theme (${widget.themeMode.key})',
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedSun03),
          ),
          for (final mode in ThemeMode.values) ...[
            ExpressiveRadioButton(
              label: mode.localizedName(context),
              secondaryLabel: ThemeHelper.toKey(mode),
              selected: widget.themeMode == mode,
              onSelected: () => widget.onThemeModeChanged(mode),
            ),
            const SizedBox(height: 6),
          ],

          // 2. Colors (19 palette colors)
          ExpressiveListSubHeader(
            text: 'Colors (${widget.seedColor.localizedName(context)})',
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedPaintBoard),
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final entry in ExpressiveColors.palette.entries)
                GestureDetector(
                  onTap: () => widget.onSeedColorChanged(entry.value),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: entry.value,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.seedColor.key == entry.key
                            ? Theme.of(context).colorScheme.onSurface
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: widget.seedColor.key == entry.key
                        ? const HugeIcon(
                            icon: HugeIcons.strokeRoundedTick01,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // 3. Fonts (9 bundled families)
          ExpressiveListSubHeader(
            text: 'Fonts (${_fontDisplayName(widget.fontFamily)})',
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedTextFont),
          ),
          for (final entry in ExpressiveFonts.availableFonts.entries) ...[
            ExpressiveRadioButton(
              label: entry.key,
              selected: widget.fontFamily == entry.value,
              onSelected: () => widget.onFontFamilyChanged(entry.value),
            ),
            const SizedBox(height: 6),
          ],

          // 4. Languages (6 supported locales)
          ExpressiveListSubHeader(
            text: 'Languages (${widget.locale.localizedName(context)})',
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedTranslate),
          ),
          for (final loc in ExpressiveLanguages.supportedLocales) ...[
            ExpressiveRadioButton(
              label: loc.localizedName(context),
              secondaryLabel: loc.toString(),
              selected: widget.locale.languageCode == loc.languageCode,
              onSelected: () => widget.onLocaleChanged(loc),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}
