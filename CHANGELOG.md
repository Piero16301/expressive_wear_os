## 0.0.1

* **Initial release of `expressive_wear_os`** — A Material 3 Expressive design system and native Wear OS plugin for Flutter.
* **Native Wear OS Platform Integration**:
  * Added Pigeon-backed Android Wear OS plugin (`ExpressiveWearOs`, `ExpressiveRotaryInput`, `ExpressiveRotaryListener`) exposing broadcast rotary side button (RSB) scroll events (`expressive_wear_os/rotary`) and native rotary haptic feedback (`ExpressiveRotaryHapticType`: `tick`, `limit`, `fling`).
* **Theme, Colors, Typography & Localization**:
  * Added `ExpressiveTheme.light()`, `ExpressiveTheme.dark()`, `ExpressiveTheme.defaultTheme` (`ThemeMode.system`), `ExpressiveWearTheme` extension tokens, and `ThemeHelper` / `ExpressiveThemeHelper` persistence utilities (`toKey`, `fromKey`, `getThemeName`, `getThemeByName`, `.key`).
  * Added `ExpressiveColors` with standardized 19-color dynamic palette, `defaultColor` (`Colors.teal`), `ExpressiveColorRole`, `ExpressiveVariant`, `ExpressiveWearColorTokens`, and `fromKey()` / `toKey()` helpers.
  * Added `ExpressiveFonts` bundling 9 variable font families locally (Google Sans Flex, Merriweather, Montserrat, Nunito, Open Sans, Orbitron, Playfair Display, Roboto, Source Code Pro) with optical weight variations (`applyFontVariations`).
  * Added `ExpressiveLocalizations` and `ExpressiveLanguages` (`ExpressiveLocales`) supporting 6 locales (`en`, `es`, `it`, `de`, `fr`, `pt`) with `.localizedName(context)` extensions and locale-aware date formatting via `intl` (`DateFormat.MMM`).
* **Buttons & Selection Controls**:
  * Added `ExpressiveButton`, `ExpressiveCompactButton`, `ExpressiveEdgeButton`, `ExpressiveIconButton`, `ExpressiveTextButton`, `ExpressiveAvatarButton`, `ExpressiveImageButton` (including `.round()`), and `ExpressiveLoadingButton`.
  * Added `ExpressiveIconToggleButton`, `ExpressiveTextToggleButton`, `ExpressiveSwitchButton`, `ExpressiveCheckboxButton`, `ExpressiveRadioButton`, `ExpressiveSwitch`, `ExpressiveCheckbox`, and `ExpressiveRadio`.
* **Cards, Avatars, Layout & Shapes**:
  * Added `ExpressiveCard`, `ExpressiveCardMedia`, `ExpressiveTitleCard`, `ExpressiveAppCard`, `ExpressiveDataCard`, and `ExpressiveGraphDataCard`.
  * Added `ExpressiveAvatar` (`.image()`, `.icon()`, `.monogram()`, `.placeholder()`), `ExpressivePlaceholder` (`.button()`, `.iconButton()`, `.card()`), `ExpressiveButtonGroup`, `ExpressiveTileScaffold`, `ExpressiveTileHeader`, and `ExpressiveBottomLabel`.
  * Added `ExpressiveShapeType` (35 Material 3 Expressive polygon shapes), `ExpressivePolygonBorder`, `ExpressiveShapeContainer`, `ExpressiveShapes`, `ExpressiveMotion` (spatial & effects spring tokens), `ExpressiveSpringCurve`, `ExpressiveInteractiveSurface`, and `ExpressiveBreakpoints` (`225dp` Wear OS screen-size tier).
* **Scroll, Controls & Pickers**:
  * Added `ExpressiveScrollbar` (curved Wear OS scrollbar with rotary inertia and haptics), `ExpressiveScrollItem`, and `ExpressiveScrollEdgeButton`.
  * Added `ExpressiveSlider`, `ExpressiveStepper`, `ExpressiveSwipeToReveal`, `ExpressivePicker`, `ExpressiveTimePicker` (12h, 24h, `.timer()`), and `ExpressiveDatePicker`.
* **Indicators, Charts, Media & Curved Text**:
  * Added `ExpressiveArcProgressIndicator` (inline and `.fullScreen()`, segmented and overflow support), `ExpressiveLinearProgressIndicator`, `ExpressiveLevelIndicator`, `ExpressivePageIndicator`, and `ExpressiveChart`.
  * Added `ExpressiveMediaPlayer` (scalloped play/pause morphing, album artwork, rotary crown volume control, and Ambient/AOD outline mode).
  * Added `ExpressiveTimeText`, `ExpressiveCurvedText`, `ExpressiveListHeader`, `ExpressiveListSubHeader`, `ExpressiveBodyText`, and `ExpressiveCaptionText`.
* **Dialogs & Overlays**:
  * Added `ExpressiveAlertDialog`, `ExpressiveAngledButtonPair`, `showExpressiveDialog`, `ExpressiveConfirmationOverlay`, `showExpressiveConfirmation`, `ExpressiveOpenOnPhoneOverlay`, and `showExpressiveOpenOnPhone`.
* **Cross-Cutting Models**:
  * Added immutable `Equatable` models `AppDeviceInfo` and `AppPackageInfo` with `toJson()`, `fromJson()` (including legacy key fallbacks), and `copyWith()`.
* **Icons Ecosystem, Documentation, Skill & Tests**:
  * Standardized icons on `hugeicons: ^4.4.0` across the library and modularized `example/` showcase app (`example/lib/src/pages/`).
  * Refined `ExpressiveLoadingButton` arc/icon proportions, `ExpressiveSwipeToReveal` dark/light action contrast, and `ExpressiveMediaPlayer` Ambient (AOD) footer button styling.
  * Added comprehensive [`README.md`](README.md) with 10 Wear OS visual showcases (`screenshots/`) and AI coding assistant [`SKILL.md`](SKILL.md).
  * Verified with **0** `flutter analyze` issues and **99.83%** test line coverage (`4653/4661` lines across 106 tests, 51/57 files at 100%).
