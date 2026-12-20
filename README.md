# Expressive Wear OS

[![pub package](https://img.shields.io/pub/v/expressive_wear_os.svg)](https://pub.dev/packages/expressive_wear_os)
[![pub points](https://img.shields.io/pub/points/expressive_wear_os?color=2E8B57&label=pub%20points)](https://pub.dev/packages/expressive_wear_os/score)
[![code factor](https://www.codefactor.io/repository/github/Piero16301/expressive_wear_os/badge)](https://www.codefactor.io/repository/github/Piero16301/expressive_wear_os)
[![analysis](https://github.com/Piero16301/expressive_wear_os/actions/workflows/deploy.yaml/badge.svg)](https://github.com/Piero16301/expressive_wear_os/actions)
[![codecov](https://codecov.io/gh/Piero16301/expressive_wear_os/graph/badge.svg)](https://codecov.io/gh/Piero16301/expressive_wear_os)
[![Star on GitHub](https://img.shields.io/github/stars/Piero16301/expressive_wear_os.svg?style=flat&logo=github&colorB=deeppink&label=stars)](https://github.com/Piero16301/expressive_wear_os)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-FFDD00?logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/sanjuanpamk)

A modern Flutter plugin and design system implementing **Material 3 Expressive** guidelines for **Wear OS**. `expressive_wear_os` combines round-screen ergonomics, native Wear OS rotary crown input and haptics (via Pigeon + `EventChannel`), spring physics motion, 35 expressive polygon shapes, curved text, media player with Ambient (AOD) mode, curated variable fonts, 6-language localization, full light/dark/system theming, and cross-cutting device/package models into a cohesive `Expressive*` API.

---

## Features

- ⌚ **Purpose-Built for Wear OS**: Round-screen adaptive layouts (`225dp` breakpoint via `ExpressiveBreakpoints`), curved `ExpressiveTimeText`, curved `ExpressiveScrollbar`, edge-hugging `ExpressiveEdgeButton`, and Wear Tile scaffolds.
- 🎛️ **Native Rotary Crown & Haptics**: Built-in Android Wear OS plugin powered by Pigeon (`ExpressiveRotaryInput`, `ExpressiveRotaryListener`, `ExpressiveRotaryHapticType`, `ExpressiveHaptics`, `ExpressiveHapticType`) for smooth rotary scrolling, detent ticks, edge-limit haptics, and Material 3 Expressive tactile feedback (`TOGGLE_ON`/`TOGGLE_OFF`, `SEGMENT_FREQUENT_TICK`, `GESTURE_END`, `CONFIRM`/`REJECT`).
- ⚡ **Authentic Spring Motion**: Material 3 Expressive spring tokens (`ExpressiveMotion` spatial & effects springs, `ExpressiveSpringCurve`) and tactile `ExpressiveInteractiveSurface` press morphing.
- 🔷 **35 Material 3 Expressive Shapes**: Built-in polygon shape library (`ExpressiveShapeType`, `ExpressivePolygonBorder`, `ExpressiveShapeContainer`) including `cookie9`, `sunny`, `clover4`, `arch`, `burst`, and `heart`.
- 🔤 **Curated Variable Fonts**: 9 bundled typography presets via `ExpressiveFonts` (Google Sans Flex, Merriweather, Montserrat, Nunito, Open Sans, Orbitron, Playfair Display, Roboto, Source Code Pro) with zero network requests.
- 🌍 **Built-in Localization**: Out-of-the-box `ExpressiveLocalizations` across 6 languages (`en`, `es`, `it`, `de`, `fr`, `pt`) covering theme modes, 19 colors, languages, and Wear OS component strings (pickers, dialogs, overlays, media player).
- 🎨 **Dynamic Light, Dark & System Themes**: `ExpressiveTheme.light()`, `ExpressiveTheme.dark()`, `ExpressiveTheme.defaultTheme` (`ThemeMode.system`), 19-color `ExpressiveColors` palette, and `ExpressiveWearTheme` extension tokens.
- 🛡️ **99.65% Test Coverage**: Production-ready, null-safe codebase verified with **136** passing package tests and **0** `dart analyze` issues.
- 🤖 **AI Agent Ready**: Includes a bundled [`SKILL.md`](SKILL.md) skill guide for any AI coding assistant (Antigravity, Cursor, Windsurf, Claude Code, GitHub Copilot) to implement Wear OS screens or migrate existing Flutter widgets to `expressive_wear_os`.

---

## Getting Started

Add `expressive_wear_os` and `hugeicons` to your `pubspec.yaml`:

```yaml
dependencies:
  expressive_wear_os: ^0.2.4
  hugeicons: ^4.5.0
```

Import them in your Dart code:

```dart
import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
```

### Quick Theme Setup

Initialize your Wear OS application with `ExpressiveTheme`, `ExpressiveColors`, `ExpressiveFonts`, `ExpressiveLanguages`, and `ExpressiveLocalizations`:

```dart
MaterialApp(
  title: 'My Wear OS App',
  theme: ExpressiveTheme.light(
    baseColor: ExpressiveColors.defaultColor,
    fontFamily: ExpressiveFonts.defaultFont,
  ),
  darkTheme: ExpressiveTheme.dark(
    baseColor: ExpressiveColors.defaultColor,
    fontFamily: ExpressiveFonts.defaultFont,
  ),
  themeMode: ExpressiveTheme.defaultTheme,
  localizationsDelegates: ExpressiveLocalizations.localizationsDelegates,
  supportedLocales: ExpressiveLanguages.supportedLocales,
  home: const HomeScreen(),
);
```

### Native Rotary Input & Haptics (Wear OS Crown)

Every scrollable or adjustable `Expressive*` widget (`ExpressiveScrollbar`, `ExpressiveSlider`, `ExpressiveStepper`, `ExpressivePicker`, `ExpressiveMediaPlayer`) integrates with the native Wear OS rotary side button automatically. You can also hook into rotary events directly in custom widgets:

```dart
ExpressiveRotaryListener(
  stepThreshold: 28.0,
  onStep: (direction) {
    ExpressiveRotaryInput.performHaptic(
      context,
      type: ExpressiveRotaryHapticType.tick,
    );
    setState(() => counter += direction);
  },
  child: Center(child: Text('$counter')),
);
```

### 🤖 AI Agent Skill & Migration Guide

This repository includes a dedicated [`SKILL.md`](SKILL.md) designed for AI coding assistants (such as **Antigravity**, **Cursor**, **Windsurf**, **Claude Code**, or **GitHub Copilot**).

You can prompt or point your agent to [`SKILL.md`](SKILL.md) to:
- Build new Wear OS screens using authentic Material 3 Expressive components.
- Configure themes (`light`, `dark`, `system`), 19 dynamic color seeds, 9 bundled variable fonts, and 6-language localizations.
- **Migrate existing apps**: Automatically replace legacy Flutter widgets (`ElevatedButton`, `Switch`, `Slider`, `Card`, `AlertDialog`, `ListView`, `CircularProgressIndicator`, etc.) with `expressive_wear_os` equivalents using the included widget replacement matrix.

---

## Component Showcase

### 1. Buttons & Selection Controls

Wear-optimized stadium buttons, compact pills, edge-hugging actions, toggles, and selection controls with tactile spring press states.

| Buttons & Scroll | Toggles & Selection |
| :---: | :---: |
| ![Buttons & Scroll](screenshots/buttons.gif) | ![Toggles & Selection](screenshots/selection_toggles.gif) |

#### • ExpressiveButton
Full-width stadium button supporting `ExpressiveVariant` (`filled`, `filledVariant`, `tonal`, `outlined`, `child`), optional `secondaryLabel`, `HugeIcon`, `ExpressiveButtonIconSize`, and `ExpressiveButtonAlignment`:

```dart
ExpressiveButton(
  label: 'Start Workout',
  secondaryLabel: 'Outdoor Run',
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedWorkoutRun),
  iconSizePreset: ExpressiveButtonIconSize.large,
  variant: ExpressiveVariant.filled,
  onPressed: () {},
)

ExpressiveButton(
  label: 'Outlined Centered',
  variant: ExpressiveVariant.outlined,
  alignment: ExpressiveButtonAlignment.center,
  onPressed: () {},
)
```

#### • ExpressiveCompactButton, ExpressiveEdgeButton & ExpressiveLoadingButton
Compact pills for tight Wear OS spaces, bottom edge-hugging buttons, and circular-arc loading buttons:

```dart
ExpressiveCompactButton(
  label: 'Show more',
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedArrowDown01),
  iconPosition: ExpressiveCompactIconPosition.trailing,
  variant: ExpressiveVariant.filledVariant,
  onPressed: () {},
)

ExpressiveLoadingButton(
  label: 'Syncing watch...',
  secondaryLabel: 'Please wait',
  onPressed: () {},
)

ExpressiveEdgeButton(
  label: 'Confirm',
  size: ExpressiveEdgeButtonSize.small,
  // Optional: fade label & icon without affecting container opacity or rebuilding.
  // contentOpacity: myOpacityAnimation,
  onPressed: () {},
)
```

#### • ExpressiveIconButton, ExpressiveTextButton, ExpressiveAvatarButton & ExpressiveImageButton
Round/rounded icon buttons, text buttons, avatar buttons, and background-image buttons (stadium or `.round()`):

```dart
ExpressiveIconButton(
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedSettings01),
  sizePreset: ExpressiveIconButtonSize.small,
  variant: ExpressiveVariant.outlined,
  onPressed: () {},
)

ExpressiveImageButton(
  image: const AssetImage('assets/cover.png'),
  label: 'Morning Mix',
  secondaryLabel: '24 tracks',
  height: 56,
  onPressed: () {},
)
```

#### • Toggle & Selection Controls
Icon/text toggle buttons (`ExpressiveIconToggleButton`, `ExpressiveTextToggleButton`), split/full selection buttons (`ExpressiveSwitchButton`, `ExpressiveCheckboxButton`, `ExpressiveRadioButton`), and standalone controls (`ExpressiveSwitch`, `ExpressiveCheckbox`, `ExpressiveRadio`):

```dart
ExpressiveIconToggleButton(
  checked: micOn,
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedMicOff01),
  checkedIcon: const HugeIcon(icon: HugeIcons.strokeRoundedMic01),
  onCheckedChange: (v) => setState(() => micOn = v),
)

ExpressiveSwitchButton(
  label: 'Wi-Fi',
  secondaryLabel: wifiEnabled ? 'Connected' : 'Off',
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedWifi01),
  checked: wifiEnabled,
  onCheckedChange: (v) => setState(() => wifiEnabled = v),
  onSplitTap: () => openWifiSettings(),
)

ExpressiveCheckboxButton(
  label: 'Auto-detect',
  secondaryLabel: 'Workouts',
  checked: autoDetect,
  onCheckedChange: (v) => setState(() => autoDetect = v),
)

ExpressiveRadioButton(
  label: 'Metric (km)',
  selected: unitIndex == 0,
  onSelected: () => setState(() => unitIndex = 0),
)
```

---

### 2. Cards, Avatars, Layout & Shapes

Expressive Wear OS cards, avatars, responsive button groups, Wear Tile scaffolds, shimmer placeholders, and 35 M3E geometric shapes.

| Cards, Avatars & Swipe | 35 Expressive Shapes & Tiles |
| :---: | :---: |
| ![Cards & Swipe](screenshots/cards_swipe.gif) | ![Shapes & Tiles](screenshots/shapes_tiles.png) |

#### • ExpressiveTitleCard, ExpressiveAppCard, ExpressiveCard & Data Cards
Title cards with optional photo gallery mosaics, notification-style app cards, metric data cards, and graph data cards:

```dart
ExpressiveTitleCard(
  title: 'Gallery Mosaic',
  subtitle: '3 photos attached',
  time: '5m',
  layout: ExpressiveTitleCardLayout.inlineTime,
  mediaImages: [img1, img2, img3],
  galleryLayout: ExpressiveCardGalleryLayout.mosaic,
  onTap: () {},
)

ExpressiveAppCard(
  appName: 'Messages',
  appIcon: const HugeIcon(icon: HugeIcons.strokeRoundedBubbleChat),
  time: '2m',
  title: 'Alex',
  body: 'Ready for the 5K run?',
  variant: ExpressiveVariant.outlined,
  onTap: () {},
)
```

#### • ExpressiveAvatar & ExpressivePlaceholder
Image, icon, monogram, and placeholder avatars plus shimmering button/icon/card skeleton placeholders:

```dart
ExpressiveAvatar.monogram(initials: 'PM', size: 36)
ExpressiveAvatar.icon(
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedUser),
  size: 36,
)
const ExpressivePlaceholder.button()
const ExpressivePlaceholder.card(variant: ExpressiveVariant.outlined)
```

#### • Wear Tiles & 35 Expressive Shapes (`ExpressiveTileScaffold`, `ExpressiveShapeContainer`)
Build glanceable Wear OS tiles and render any of the 35 Material 3 Expressive polygon shapes (`cookie9`, `sunny`, `clover4`, `arch`, `burst`, `heart`, and more):

```dart
ExpressiveTileScaffold(
  header: const ExpressiveTileHeader(
    icon: HugeIcon(icon: HugeIcons.strokeRoundedSparkles),
    title: 'Shapes & Tiles',
  ),
  body: const Wrap(
    spacing: 8,
    children: [
      ExpressiveShapeContainer(shape: ExpressiveShapeType.cookie9, size: 38),
      ExpressiveShapeContainer(shape: ExpressiveShapeType.sunny, size: 38),
      ExpressiveShapeContainer(shape: ExpressiveShapeType.clover4, size: 38),
    ],
  ),
  bottom: const ExpressiveBottomLabel(
    label: '35 M3E Shapes',
    value: 'Wear OS Kit',
  ),
)
```

---

### 3. Scroll, Controls & Pickers

Curved scrollbars, rotary-driven list scaling, swipe-to-reveal actions, segmented sliders, full-screen steppers, and wheel pickers.

| Slider & Stepper | Time, Timer & Date Pickers |
| :---: | :---: |
| ![Slider & Stepper](screenshots/slider_stepper.gif) | ![Pickers](screenshots/pickers.gif) |

#### • ExpressiveListView, ExpressiveScrollbar, ExpressiveScrollItem & ExpressiveScrollEdgeButton
60 Hz virtualized Wear OS lists (`ExpressiveListView`, `.builder`, `.separated`) with built-in `ExpressiveScrollbar` (rotary crown inertia + haptics), compositor-accelerated `ExpressiveScrollItem` (`RenderProxyBox` + `RepaintBoundary`, `minScale = 0.75`, optional `minOpacity`, `curve`, and `anchorToCenter` with zero per-pixel rebuilds), and a zero-rebuild `ExpressiveScrollEdgeButton` (`ScaleTransition` + `contentOpacity` `FadeTransition`) that expands at the end of a list:

```dart
ExpressiveListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ExpressiveButton(
    label: items[index],
    onPressed: () {},
  ),
)
```

For custom scroll layouts with `ExpressiveScrollEdgeButton`:

```dart
Stack(
  children: [
    ExpressiveScrollbar(
      controller: _scrollController,
      child: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 72),
        children: [
          ExpressiveScrollItem(
            scrollController: _scrollController,
            minOpacity: 0.65,
            child: ExpressiveButton(label: 'Item 1', onPressed: () {}),
          ),
        ],
      ),
    ),
    Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: ExpressiveScrollEdgeButton(
        controller: _scrollController,
        size: ExpressiveEdgeButtonSize.large,
        direction: Axis.vertical, // Label above icon; defaults to Axis.horizontal
        label: 'List view',
        icon: const HugeIcon(icon: HugeIcons.strokeRoundedMenu01),
        onPressed: () {},
      ),
    ),
  ],
)
```

#### • ExpressiveSwipeToReveal
Swipe left on cards or buttons to reveal primary and secondary actions (or full-swipe to invoke the primary action directly):

```dart
ExpressiveSwipeToReveal(
  primaryAction: ExpressiveSwipeToRevealAction(
    icon: HugeIcons.strokeRoundedDelete02,
    label: 'Delete',
    onPressed: () => deleteItem(),
  ),
  secondaryAction: ExpressiveSwipeToRevealAction(
    icon: HugeIcons.strokeRoundedArchive01,
    role: ExpressiveColorRole.secondary,
    variant: ExpressiveVariant.filledVariant,
    onPressed: () => archiveItem(),
  ),
  child: ExpressiveTitleCard(
    title: 'New Message',
    subtitle: 'Swipe left for actions',
    time: 'Now',
    onTap: () {},
  ),
)
```

#### • ExpressiveSlider & ExpressiveStepper
Segmented inline sliders and full-screen Wear OS steppers with rotary crown support:

```dart
ExpressiveSlider(
  value: sliderValue,
  segments: 5,
  enableRotary: true,
  onChanged: (v) => setState(() => sliderValue = v),
)

ExpressiveStepper(
  value: volume,
  buttonFilled: true,
  invertRotary: false,
  onChanged: (v) => setState(() => volume = v),
  child: Text('${volume.round()}%'),
)
```

#### • ExpressivePicker, ExpressiveTimePicker & ExpressiveDatePicker
Rotary-enabled wheel pickers for 12h/24h time, `HH:MM:SS` timers, and 3-step localized dates:

```dart
ExpressiveTimePicker(
  mode: ExpressiveTimePickerMode.time12h,
  onConfirm: (hour, minute, second) {},
)

ExpressiveTimePicker.timer(
  onConfirm: (hour, minute, second) {},
)

ExpressiveDatePicker(
  onConfirm: (date) {},
)
```

---

### 4. Progress, Indicators, Charts & Media

Full-screen and inline arc progress indicators, linear indicators, curved level/page indicators, mini charts, curved clock text, and a full Wear OS media player.

| Arc & Linear Indicators | Media Player & AOD Mode |
| :---: | :---: |
| ![Indicators & Progress](screenshots/indicators.gif) | ![Media Player](screenshots/media_player.gif) |

#### • ExpressiveArcProgressIndicator & ExpressiveLinearProgressIndicator
Segmented circular/arc indicators (with optional overflow ring) and linear progress bars:

```dart
ExpressiveArcProgressIndicator.fullScreen(
  progress: 0.72,
  segments: 8,
  allowOverflow: true,
)

ExpressiveArcProgressIndicator(
  progress: 0.72,
  segments: 6,
  size: 58,
  child: const HugeIcon(icon: HugeIcons.strokeRoundedFire),
)

ExpressiveLinearProgressIndicator(
  progress: 0.72,
  sizePreset: ExpressiveLinearProgressSize.large,
)

// Indeterminate left-to-right loading animation (no progress required)
const ExpressiveLinearProgressIndicator.indeterminate(
  sizePreset: ExpressiveLinearProgressSize.small,
)
```

#### • ExpressiveLevelIndicator, ExpressivePageIndicator & ExpressiveChart
Curved edge level indicators, vertical/horizontal page dot indicators (`ExpressivePageIndicator`, with optional `controller` + `enableRotary` crown pagination disabled by default), and Wear OS bar/line charts (`ExpressiveChart`).

#### • ExpressiveMediaPlayer
Complete Wear OS media controller featuring scalloped play/pause morphing, album artwork scrim, rotary crown volume control, footer actions, and Ambient (AOD) outline mode:

```dart
ExpressiveMediaPlayer(
  title: 'Starlight Run',
  artist: 'Wear Synth',
  appIcon: const HugeIcon(icon: HugeIcons.strokeRoundedFlash),
  isPlaying: isPlaying,
  progress: 0.78,
  volume: volume,
  onVolumeChanged: (v) => setState(() => volume = v),
  albumArtwork: artwork,
  ambientMode: isAod,
  onPlayPause: () => setState(() => isPlaying = !isPlaying),
  onPrevious: () {},
  onNext: () {},
  footerActions: [
    ExpressiveCompactButton(
      icon: HugeIcon(
        icon: isLiked
            ? HugeIcons.strokeRoundedHeartCheck
            : HugeIcons.strokeRoundedFavourite,
      ),
      variant: isAod
          ? ExpressiveVariant.outlined
          : (isLiked ? ExpressiveVariant.filled : ExpressiveVariant.tonal),
      onPressed: () => setState(() => isLiked = !isLiked),
    ),
    ExpressiveCompactButton(
      label: isAod ? 'Wake' : 'AOD',
      variant: isAod ? ExpressiveVariant.outlined : ExpressiveVariant.tonal,
      onPressed: () => setState(() => isAod = !isAod),
    ),
  ],
)
```

#### • ExpressiveTimeText & ExpressiveCurvedText
Curved top-edge Wear OS clock with optional leading/trailing curved status text:

```dart
const ExpressiveTimeText(
  leadingText: 'M3E',
)
```

#### • ExpressiveMotion
Spring physics tokens powering press feedback, shape morphs, and layout transitions:

| Token | Description | Default |
| :--- | :--- | :--- |
| `fastSpatial` | Quick press feedback & small elements | `Springs.expressiveFastSpatial` |
| `defaultSpatial` | Standard spatial changes & shape morphs | `Springs.expressiveDefaultSpatial` |
| `slowSpatial` | Large elements & chart transitions | `Springs.expressiveSlowSpatial` |
| `fastEffects` | Rapid color & opacity transitions (no overshoot) | `Springs.expressiveFastEffects` |
| `defaultEffects` | Standard color & opacity transitions | `Springs.expressiveDefaultEffects` |

---

### 5. Dialogs, Overlays & Typography

| Dialogs & Overlays |
| :---: |
| ![Dialogs & Overlays](screenshots/dialogs_overlays.gif) |

#### • ExpressiveAlertDialog & showExpressiveDialog
Scrollable, crown-friendly Wear OS alert dialog with angled confirm/dismiss action pair or stacked buttons:

```dart
await showExpressiveDialog<void>(
  context,
  builder: (ctx) => ExpressiveAlertDialog(
    icon: const HugeIcon(icon: HugeIcons.strokeRoundedDelete02),
    title: 'Delete workout?',
    message: 'This action cannot be undone.',
    onDismiss: () => Navigator.of(ctx).pop(),
    onConfirm: () => Navigator.of(ctx).pop(),
  ),
);
```

#### • ExpressiveConfirmationOverlay & ExpressiveOpenOnPhoneOverlay
Full-screen animated confirmation and "Open on phone" overlays with curved text and auto-dismiss:

```dart
await showExpressiveConfirmation(context, text: 'Sent');
await showExpressiveOpenOnPhone(context);
```

#### • ExpressiveFonts
9 curated variable font families bundled locally with zero network requests:

```dart
MaterialApp(
  theme: ExpressiveTheme.dark(
    baseColor: ExpressiveColors.defaultColor,
    fontFamily: ExpressiveFonts.googleSansFlex,
  ),
  home: const HomeScreen(),
);

// Inspect all available font families
final fontsMap = ExpressiveFonts.availableFonts;
```

| Family Constant | Typeface Name | Style Category |
| :--- | :--- | :--- |
| `ExpressiveFonts.googleSansFlex` | Google Sans Flex | Sans-Serif • Clean UI / Modern (Default) |
| `ExpressiveFonts.merriweather` | Merriweather | Serif • Editorial Reading |
| `ExpressiveFonts.montserrat` | Montserrat | Geometric Sans • Punchy Branding |
| `ExpressiveFonts.nunito` | Nunito | Rounded Sans • Friendly & Approachable |
| `ExpressiveFonts.openSans` | Open Sans | Humanist Sans • Neutral Mobile |
| `ExpressiveFonts.orbitron` | Orbitron | Display • Futuristic / Sci-Fi / Numbers |
| `ExpressiveFonts.playfairDisplay` | Playfair Display | High-Contrast Serif • Classical Elegance |
| `ExpressiveFonts.roboto` | Roboto | Neo-Grotesque Sans • Natural Reading |
| `ExpressiveFonts.sourceCodePro` | Source Code Pro | Monospace • Code & Terminals |

---

### 6. Colors & Localization

| Themes, Colors, Fonts & Localization |
| :---: |
| ![Themes, Colors, Fonts & Localization](screenshots/theme_customization.gif) |

#### • ExpressiveColors
Standardized 19-color dynamic palette with key-based resolution and default color:

```dart
final defaultColor = ExpressiveColors.defaultColor; // Colors.teal
final redColor = ExpressiveColors.fromKey('RED');
final colorKey = ExpressiveColors.toKey(Colors.teal); // 'TEAL'
final allColors = ExpressiveColors.palette;
```

#### • Built-in Localization (`ExpressiveLocalizations`)
Provides localized labels for themes, colors, languages, and all Wear OS widget strings across 6 locales: English (`en`), Spanish (`es`), Italian (`it`), German (`de`), French (`fr`), and Portuguese (`pt`).

```dart
final themeName = ThemeMode.system.localizedName(context);      // e.g. "Sistema" / "System"
final languageName = const Locale('it').localizedName(context); // e.g. "Italiano" / "Italian"
final colorName = Colors.teal.localizedName(context);           // e.g. "Turquesa" / "Teal"
```

#### • ExpressiveLanguages
Standardized supported locales and language utilities:

```dart
final defaultLocale = ExpressiveLanguages.defaultLocale; // Locale('en', 'US')
final locales = ExpressiveLanguages.supportedLocales;
final locale = ExpressiveLanguages.fromLanguageCode('es'); // Locale('es', 'ES')
```

#### • Theme Persistence (`ExpressiveTheme` / `ThemeHelper`)
Standardized serialization and deserialization for saving user theme selection to local storage (e.g. `SharedPreferences`, `Hive`):

```dart
final key = ExpressiveTheme.toKey(ThemeMode.dark); // 'DARK'
final themeKey = ThemeMode.system.key;             // 'SYSTEM'
final theme = ExpressiveTheme.fromKey(savedKey);   // ThemeMode

final name = ThemeHelper.getThemeName(themeMode);  // 'LIGHT' | 'DARK' | 'SYSTEM'
final loadedTheme = ThemeHelper.getThemeByName(storedKey, fallback: ThemeMode.light);
```

---

### 7. Cross-Cutting Models

Unified, immutable data models built with `Equatable` for sharing device and package metadata across Wear OS and companion Flutter apps:

#### • AppDeviceInfo
Captures cross-platform hardware and OS specifications (`wearos`, `android`, `ios`, `windows`, `macos`, `linux`), omitting `null` fields in `toJson()` and supporting legacy keys in `fromJson()`:

```dart
final deviceInfo = AppDeviceInfo(
  id: 'watch_01',
  platform: 'wearos',
  model: 'Pixel Watch 3',
  brand: 'Google',
  versionRelease: '14',
  osBuild: 34,
  architecture: 'arm64-v8a',
  processor: 'Snapdragon W5 Gen 1',
  cpuCores: 4,
  physicalRamMb: 2048,
  availableRamMb: 1024,
  isLowRamDevice: false,
  isPhysicalDevice: true,
);

final json = deviceInfo.toJson();
final restored = AppDeviceInfo.fromJson(json);
final modified = deviceInfo.copyWith(isLowRamDevice: true);
```

#### • AppPackageInfo
Encapsulates runtime application package metadata with UTC ISO 8601 timestamps:

```dart
final packageInfo = AppPackageInfo(
  appName: 'My Wear App',
  version: '0.0.4',
  buildNumber: '1',
  updateTime: DateTime.now(),
);

final json = packageInfo.toJson(); // updateTime formatted as ISO 8601 UTC
final restored = AppPackageInfo.fromJson(json);
final modified = packageInfo.copyWith(version: '0.0.3');
```

---

## Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the [issues page](https://github.com/Piero16301/expressive_wear_os/issues).

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
