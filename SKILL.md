---
name: expressive-wear-os
description: Use this skill to implement, style, or migrate Flutter Wear OS applications using expressive_wear_os (Material 3 Expressive Wear OS design system with unified Expressive* components, native rotary crown input & haptics, 35 shapes, curved text, themes, variable fonts, localization, and cross-cutting models).
---

# Expressive Wear OS — AI Agent Skill & Implementation Guide

`expressive_wear_os` is a Flutter plugin and Material 3 Expressive UI kit purpose-built for **Wear OS**. It exposes a unified `Expressive*` API (`package:expressive_wear_os/expressive_wear_os.dart`) combining round-screen Wear OS ergonomics, native rotary crown input and haptic feedback, spring physics motion, 35 expressive polygon shapes, curved clock/status text, a full Wear OS media player with Ambient (AOD) mode, 9 bundled variable fonts, 19 dynamic colors, 6-language localizations, and cross-cutting device/package models.

> **IMPORTANT API RULE**: Always import `package:expressive_wear_os/expressive_wear_os.dart` and use **only** the public `Expressive*` components, helpers, tokens, and models documented below. Never import or reference internal package files under `lib/src/`.

Use this guide to:
1. Initialize or configure themes (`light`, `dark`, `system`), 19 dynamic colors, 9 bundled variable fonts, and 6-language localizations in any Flutter Wear OS app.
2. Build new Wear OS screens, tiles, media players, pickers, and dialogs using `Expressive*` components with native rotary crown support.
3. Migrate and replace standard Flutter widgets (Material/Cupertino) with `expressive_wear_os` Material 3 Expressive equivalents.

---

## 1. Quick Setup & Dependencies

Ensure `pubspec.yaml` includes `expressive_wear_os` and `hugeicons`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  expressive_wear_os: ^0.2.4
  hugeicons: ^4.5.0
```

> **CRITICAL RULE FOR ICONS**: All `Expressive*` components are designed to pair with **HugeIcons**. Prefer `HugeIcon` over Flutter's default `Icons.xxx`:
> ```dart
> import 'package:hugeicons/hugeicons.dart';
>
> const HugeIcon(
>   icon: HugeIcons.strokeRoundedSparkles,
>   color: Colors.white,
>   size: 20,
> )
> ```

---

## 2. Wear OS Foundation: Rotary Crown, Haptics & Breakpoints

### 2.1 Native Rotary Input & Haptics (`ExpressiveRotaryInput` & `ExpressiveRotaryListener`)
`ExpressiveScrollbar`, `ExpressiveSlider`, `ExpressiveStepper`, `ExpressivePicker`, `ExpressiveTimePicker`, `ExpressiveDatePicker`, and `ExpressiveMediaPlayer` subscribe to the Wear OS rotary crown when active/enabled. `ExpressivePageIndicator` also supports optional rotary pagination via `controller` + `enableRotary: true` (default `false`).

> **ROTARY CROWN RULE FOR PAGINATION**: When using `ExpressivePageIndicator` with `enableRotary: true`, do **not** place `ExpressiveScrollbar`, `ExpressiveSlider`, `ExpressiveStepper`, or `ExpressiveMediaPlayer` (with rotary volume) inside its child pages—otherwise both the page indicator and the inner widget will compete for the same rotary crown events. Keep `enableRotary: false` (default) whenever inner pages have rotary-controlled widgets.

For custom rotary widgets, use `ExpressiveRotaryListener` and `ExpressiveRotaryInput`:

```dart
ExpressiveRotaryListener(
  stepThreshold: 28.0,
  onlyWhenCurrentRoute: true,
  onRotaryDelta: (delta) {
    // Raw pixel delta (positive = clockwise / down)
  },
  onStep: (direction) {
    ExpressiveRotaryInput.performHaptic(
      context,
      type: ExpressiveRotaryHapticType.tick, // .tick, .limit, .axisTick
    );
  },
  child: const MyCustomDial(),
);
```

For standard Wear OS Material 3 Expressive UI haptics (already wired into toggles, radios, sliders, steppers, swipe-to-reveal, overlays, and media player), use `ExpressiveHaptics`:
- `ExpressiveHaptics.toggle(context, checked: ...)` (`TOGGLE_ON` / `TOGGLE_OFF`)
- `ExpressiveHaptics.contextClick(context)` (`CONTEXT_CLICK`)
- `ExpressiveHaptics.segmentTick(context)` / `ExpressiveHaptics.gestureEnd(context)` (`SEGMENT_FREQUENT_TICK` / `GESTURE_END`)
- `ExpressiveHaptics.gestureThreshold(context)` (`GESTURE_THRESHOLD_ACTIVATE`)
- `ExpressiveHaptics.confirm(context)` / `ExpressiveHaptics.reject(context)` (`CONFIRM` / `REJECT`)
- `ExpressiveHaptics.tap(context)` / `ExpressiveHaptics.longPress(context)` (`CLOCK_TICK` / `LONG_PRESS`)
```

### 2.2 Wear OS Screen Breakpoints (`ExpressiveBreakpoints`)
Wear OS adapts density across the `225dp` breakpoint (`ExpressiveScreenSize.small` vs `.large`):

```dart
final isLarge = ExpressiveBreakpoints.isLarge(context);
final tier = ExpressiveBreakpoints.of(context);
```

---

## 3. Theme, Typography, Colors, Localization & Models

### 3.1 Applying `ExpressiveTheme`
Replace standard `ThemeData` inside `MaterialApp` (`ExpressiveWearTheme` tokens are attached automatically):

```dart
import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:material_ui/material_ui.dart';

class MyWearApp extends StatelessWidget {
  const MyWearApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expressive Wear App',
      theme: ExpressiveTheme.light(
        baseColor: ExpressiveColors.defaultColor,
        fontFamily: ExpressiveFonts.defaultFont,
      ),
      darkTheme: ExpressiveTheme.dark(
        baseColor: ExpressiveColors.defaultColor,
        fontFamily: ExpressiveFonts.defaultFont,
      ),
      themeMode: ExpressiveTheme.defaultTheme, // ThemeMode.system
      localizationsDelegates: ExpressiveLocalizations.localizationsDelegates,
      supportedLocales: ExpressiveLanguages.supportedLocales,
      home: const HomeScreen(),
    );
  }
}
```

Access Wear OS tokens anywhere via `ExpressiveWearTheme.of(context)` (provides `shapes`, `motion`, `typography`, `colorTokens`, `hapticFeedback`).

### 3.2 Bundled Variable Fonts (`ExpressiveFonts`)
9 bundled variable font families ready to use with zero network requests:

| Constant | Font Name | Best For |
| :--- | :--- | :--- |
| `ExpressiveFonts.googleSansFlex` | Google Sans Flex | Modern, clean UI & headings (`defaultFont`) |
| `ExpressiveFonts.merriweather` | Merriweather | Serif • Editorial reading |
| `ExpressiveFonts.montserrat` | Montserrat | Geometric, punchy branding & cards |
| `ExpressiveFonts.nunito` | Nunito | Rounded sans • Friendly & playful |
| `ExpressiveFonts.openSans` | Open Sans | Humanist sans • Neutral UI |
| `ExpressiveFonts.orbitron` | Orbitron | Futuristic, tech, numbers |
| `ExpressiveFonts.playfairDisplay` | Playfair Display | High-contrast classical serif |
| `ExpressiveFonts.roboto` | Roboto | Neo-grotesque sans • Standard copy |
| `ExpressiveFonts.sourceCodePro` | Source Code Pro | Monospace • Code & telemetry |

```dart
final allFonts = ExpressiveFonts.availableFonts; // static const Map<String, String>
```

### 3.3 Color Palette & Helpers (`ExpressiveColors`)
```dart
final defaultColor = ExpressiveColors.defaultColor; // Colors.teal
final redColor = ExpressiveColors.fromKey('RED');
final colorKey = ExpressiveColors.toKey(Colors.teal); // 'TEAL'
final palette = ExpressiveColors.palette; // 19 curated colors
```

### 3.4 Built-in Localization (`ExpressiveLocalizations` & `ExpressiveLanguages`)
Supports 6 locales (`en`, `es`, `it`, `de`, `fr`, `pt`):

```dart
// Context extensions
final themeLabel = ThemeMode.system.localizedName(context);
final localeLabel = const Locale('it').localizedName(context);
final colorLabel = Colors.teal.localizedName(context);

// Locale utilities
final defaultLocale = ExpressiveLanguages.defaultLocale; // Locale('en', 'US')
final locales = ExpressiveLanguages.supportedLocales;
final resolved = ExpressiveLanguages.fromLanguageCode('es'); // Locale('es', 'ES')
```

### 3.5 Theme Persistence (`ExpressiveTheme` / `ThemeHelper`)
```dart
final key = ExpressiveTheme.toKey(ThemeMode.dark); // 'DARK'
final directKey = ThemeMode.system.key;            // 'SYSTEM'
final theme = ExpressiveTheme.fromKey(key);        // ThemeMode
final name = ThemeHelper.getThemeName(theme);
final mode = ThemeHelper.getThemeByName(name, fallback: ThemeMode.light);
```

### 3.6 Cross-Cutting Models (`AppDeviceInfo`, `AppPackageInfo`)
Immutable `Equatable` models with `toJson()` (omits `null` fields), `fromJson()` (supports legacy keys), and `copyWith()`:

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

final packageInfo = AppPackageInfo(
  appName: 'Expressive Wear',
  version: '0.1.0',
  buildNumber: '1',
  updateTime: DateTime.now(),
);
```

---

## 4. Motion, Shapes & Interactive Surfaces

### 4.1 Spring Motion (`ExpressiveMotion` & `ExpressiveSpringCurve`)
```dart
const expressiveMotion = ExpressiveMotion();          // Expressive springs (default)
const standardMotion = ExpressiveMotion.standard();   // Minimal-bounce springs

// Use springs with implicit animations:
final curve = ExpressiveSpringCurve(expressiveMotion.defaultSpatial);
```

### 4.2 Tactile Surface (`ExpressiveInteractiveSurface`)
Low-level pressable container with spring scale compression, shape morphing, and optional haptic feedback used by all `Expressive*` buttons and cards.

### 4.3 35 Material 3 Expressive Shapes (`ExpressiveShapeType`, `ExpressiveShapeContainer`, `ExpressivePolygonBorder`)
```dart
const ExpressiveShapeContainer(
  shape: ExpressiveShapeType.cookie9, // 35 M3E shapes: sunny, clover4, arch, burst, heart, ...
  size: 40,
  child: HugeIcon(icon: HugeIcons.strokeRoundedSparkles),
)
```

---

## 5. Components Catalog & Usage (`Expressive*`)

### 5.1 Buttons & Selection Controls

#### • `ExpressiveButton`
Variants (`ExpressiveVariant`): `.filled`, `.filledVariant`, `.tonal`, `.outlined`, `.child`.
Supports `label`, `secondaryLabel`, `icon`, `iconSizePreset` (`ExpressiveButtonIconSize`), `alignment` (`ExpressiveButtonAlignment`), `role` (`ExpressiveColorRole`), and `onPressed`.

```dart
ExpressiveButton(
  label: 'Start Run',
  secondaryLabel: 'Outdoor GPS',
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedWorkoutRun),
  iconSizePreset: ExpressiveButtonIconSize.large,
  variant: ExpressiveVariant.filled,
  onPressed: () {},
)
```

#### • `ExpressiveCompactButton`, `ExpressiveEdgeButton` & `ExpressiveLoadingButton`
```dart
ExpressiveCompactButton(
  label: 'Show more',
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedArrowDown01),
  iconPosition: ExpressiveCompactIconPosition.trailing,
  variant: ExpressiveVariant.filledVariant,
  onPressed: () {},
)

ExpressiveEdgeButton(
  label: 'Confirm',
  size: ExpressiveEdgeButtonSize.small,
  // Optional: fade label & icon without affecting container opacity or rebuilding.
  // contentOpacity: myOpacityAnimation,
  onPressed: () {},
)

ExpressiveLoadingButton(
  label: 'Syncing watch...',
  secondaryLabel: 'Please wait',
  onPressed: () {},
)
```

#### • `ExpressiveIconButton`, `ExpressiveTextButton`, `ExpressiveAvatarButton` & `ExpressiveImageButton`
```dart
ExpressiveIconButton(
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedSettings01),
  sizePreset: ExpressiveIconButtonSize.small,
  shape: ExpressiveIconButtonShape.circle,
  variant: ExpressiveVariant.outlined,
  onPressed: () {},
)

ExpressiveTextButton(
  label: 'OK',
  sizePreset: ExpressiveTextButtonSize.small,
  onPressed: () {},
)

ExpressiveImageButton(
  image: coverImage,
  label: 'Morning Mix',
  secondaryLabel: '24 tracks',
  height: 56,
  onPressed: () {},
)

ExpressiveImageButton.round(
  image: coverImage,
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedPlay),
  sizePreset: ExpressiveIconButtonSize.small,
  onPressed: () {},
)
```

#### • Toggle & Selection Buttons / Standalone Controls
```dart
ExpressiveIconToggleButton(
  checked: micOn,
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedMicOff01),
  checkedIcon: const HugeIcon(icon: HugeIcons.strokeRoundedMic01),
  onCheckedChange: (v) => setState(() => micOn = v),
)

ExpressiveTextToggleButton(
  label: 'DND',
  checked: dnd,
  style: ExpressiveToggleButtonStyle.secondary,
  onCheckedChange: (v) => setState(() => dnd = v),
)

ExpressiveSwitchButton(
  label: 'Wi-Fi',
  secondaryLabel: wifi ? 'Connected' : 'Off',
  icon: const HugeIcon(icon: HugeIcons.strokeRoundedWifi01),
  checked: wifi,
  onCheckedChange: (v) => setState(() => wifi = v),
  onSplitTap: () => openWifiDetails(),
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

// Standalone controls:
ExpressiveSwitch(checked: wifi, onCheckedChange: (v) {})
ExpressiveCheckbox(checked: autoDetect, onCheckedChange: (v) {})
ExpressiveRadio(selected: unitIndex == 0, onSelected: () {})
```

---

### 5.2 Cards, Avatars, Placeholders & Wear Tiles

#### • `ExpressiveCard`, `ExpressiveTitleCard`, `ExpressiveAppCard`, `ExpressiveDataCard`, `ExpressiveGraphDataCard`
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

ExpressiveCard(
  child: const ExpressiveBodyText('Generic container', padding: EdgeInsets.zero),
)
```

#### • `ExpressiveAvatar` & `ExpressivePlaceholder`
```dart
ExpressiveAvatar.image(image: photo, size: 36)
const ExpressiveAvatar.icon(icon: HugeIcon(icon: HugeIcons.strokeRoundedUser), size: 36)
const ExpressiveAvatar.monogram(initials: 'PM', size: 36)
const ExpressiveAvatar.placeholder(size: 36)

const ExpressivePlaceholder.button()
const ExpressivePlaceholder.iconButton(sizePreset: ExpressiveIconButtonSize.small)
const ExpressivePlaceholder.card(variant: ExpressiveVariant.outlined)
```

#### • `ExpressiveButtonGroup`, `ExpressiveTileScaffold`, `ExpressiveTileHeader` & `ExpressiveBottomLabel`
```dart
ExpressiveTileScaffold(
  header: const ExpressiveTileHeader(
    icon: HugeIcon(icon: HugeIcons.strokeRoundedSparkles),
    title: 'Daily Summary',
  ),
  body: const Center(child: Text('7,420 steps')),
  bottom: const ExpressiveBottomLabel(label: 'Goal', value: '10,000'),
)
```

---

### 5.3 Scroll, Controls & Pickers

#### • `ExpressiveListView` (Recommended for 60 Hz Virtualized Lists)
Drop-in lazy virtualized Wear OS list combining `ListView`, `ExpressiveScrollItem` (zero-rebuild compositor scaling/opacity), and optional `ExpressiveScrollbar` + rotary crown support:
```dart
ExpressiveListView.builder(
  itemCount: items.length,
  minOpacity: 0.65,
  itemBuilder: (context, index) => ExpressiveButton(
    label: items[index],
    onPressed: () {},
  ),
)

// Also supports default `ExpressiveListView(children: [...])` and `ExpressiveListView.separated(...)`.
```

#### • `ExpressiveScrollbar`, `ExpressiveScrollItem` & `ExpressiveScrollEdgeButton`
```dart
Stack(
  children: [
    ExpressiveScrollbar(
      controller: _controller,
      // Uses official Wear OS M3 Expressive spring physics, 30ms high-res
      // crown fling detection (set isLowRes: true for 100ms bezels),
      // adaptive 5dp/6dp strokeWidth, 2dp edge padding, and 2000ms idle hide.
      child: ListView(
        controller: _controller,
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 72),
        children: [
          const ExpressiveListHeader(text: 'Settings'),
          ExpressiveScrollItem(
            scrollController: _controller,
            minOpacity: 0.65, // Optional edge fade; minScale defaults to 0.75
            child: ExpressiveButton(label: 'Display', onPressed: () {}),
          ),
        ],
      ),
    ),
    Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: ExpressiveScrollEdgeButton(
        // Uses compositor-driven ScaleTransition + contentOpacity FadeTransition
        // with zero ExpressiveEdgeButton rebuilds per scroll frame.
        controller: _controller,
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

#### • `ExpressiveSwipeToReveal`
```dart
ExpressiveSwipeToReveal(
  primaryAction: ExpressiveSwipeToRevealAction(
    icon: HugeIcons.strokeRoundedDelete02,
    label: 'Delete',
    onPressed: () {},
  ),
  secondaryAction: ExpressiveSwipeToRevealAction(
    icon: HugeIcons.strokeRoundedArchive01,
    role: ExpressiveColorRole.secondary,
    variant: ExpressiveVariant.filledVariant,
    onPressed: () {},
  ),
  child: ExpressiveTitleCard(title: 'Message', onTap: () {}),
)
```

#### • `ExpressiveSlider` & `ExpressiveStepper`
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

#### • `ExpressivePicker`, `ExpressiveTimePicker` & `ExpressiveDatePicker`
```dart
ExpressiveTimePicker(
  mode: ExpressiveTimePickerMode.time12h, // .time24h, .time12h, .timer
  onConfirm: (h, m, s) {},
)

ExpressiveTimePicker.timer(
  onConfirm: (h, m, s) {},
)

ExpressiveDatePicker(
  order: ExpressiveDatePickerOrder.dayMonthYear,
  onConfirm: (date) {},
)
```

---

### 5.4 Indicators, Charts, Media & Curved Text

#### • `ExpressiveArcProgressIndicator`, `ExpressiveLinearProgressIndicator`, `ExpressiveLevelIndicator`, `ExpressivePageIndicator` & `ExpressiveChart`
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
const ExpressiveLinearProgressIndicator.indeterminate()

ExpressivePageIndicator(
  pageCount: 5,
  currentPage: currentPage,
  // Optional rotary crown pagination (keep enableRotary: false if child pages
  // contain ExpressiveScrollbar, ExpressiveSlider, ExpressiveStepper, or
  // ExpressiveMediaPlayer to avoid competing for rotary events):
  // controller: pageController,
  // enableRotary: true,
)
```

> **Note**: Only enable `enableRotary: true` on `ExpressivePageIndicator` when child pages are non-rotary (e.g., static Wear OS Tiles or cards without `ExpressiveScrollbar`, `ExpressiveSlider`, `ExpressiveStepper`, or `ExpressiveMediaPlayer`).

#### • `ExpressiveMediaPlayer`
```dart
ExpressiveMediaPlayer(
  title: 'Starlight Run',
  artist: 'Wear Synth',
  appIcon: const HugeIcon(icon: HugeIcons.strokeRoundedFlash),
  isPlaying: playing,
  progress: 0.78,
  volume: volume,
  onVolumeChanged: (v) => setState(() => volume = v),
  albumArtwork: artwork,
  ambientMode: aod,
  onPlayPause: () => setState(() => playing = !playing),
  onPrevious: () {},
  onNext: () {},
  footerActions: [
    ExpressiveCompactButton(
      icon: HugeIcon(
        icon: liked
            ? HugeIcons.strokeRoundedHeartCheck
            : HugeIcons.strokeRoundedFavourite,
      ),
      variant: aod
          ? ExpressiveVariant.outlined
          : (liked ? ExpressiveVariant.filled : ExpressiveVariant.tonal),
      onPressed: () => setState(() => liked = !liked),
    ),
    ExpressiveCompactButton(
      label: aod ? 'Wake' : 'AOD',
      variant: aod ? ExpressiveVariant.outlined : ExpressiveVariant.tonal,
      onPressed: () => setState(() => aod = !aod),
    ),
  ],
)
```

#### • `ExpressiveTimeText`, `ExpressiveCurvedText` & Text Styles
```dart
const ExpressiveTimeText(leadingText: 'M3E')
const ExpressiveListHeader(text: 'Section Title')
const ExpressiveListSubHeader(text: 'Subsection')
const ExpressiveBodyText('Body copy')
const ExpressiveCaptionText('Caption note')
```

---

### 5.5 Dialogs & Overlays

```dart
await showExpressiveDialog<void>(
  context,
  builder: (ctx) => ExpressiveAlertDialog(
    icon: const HugeIcon(icon: HugeIcons.strokeRoundedDelete02),
    title: 'Delete workout?',
    message: 'This action cannot be undone.',
    onDismiss: () => Navigator.of(ctx).pop(),
    onConfirm: () async {
      Navigator.of(ctx).pop();
      await showExpressiveConfirmation(context, text: 'Deleted');
    },
  ),
);

await showExpressiveOpenOnPhone(context);
```

---

## 6. Migration & Replacement Guide

| Legacy Flutter / Material Widget | `expressive_wear_os` Equivalent |
| :--- | :--- |
| `ElevatedButton` / `FilledButton` | `ExpressiveButton(variant: ExpressiveVariant.filled, ...)` |
| `OutlinedButton` / `TextButton` | `ExpressiveButton(variant: ExpressiveVariant.outlined)` / `ExpressiveTextButton(...)` |
| `ActionChip` / small pill button | `ExpressiveCompactButton(...)` |
| Bottom sticky confirm button | `ExpressiveEdgeButton(...)` / `ExpressiveScrollEdgeButton(...)` |
| `IconButton` | `ExpressiveIconButton(...)` / `ExpressiveIconToggleButton(...)` |
| `Switch` / `SwitchListTile` | `ExpressiveSwitch(...)` / `ExpressiveSwitchButton(...)` |
| `Checkbox` / `CheckboxListTile` | `ExpressiveCheckbox(...)` / `ExpressiveCheckboxButton(...)` |
| `Radio` / `RadioListTile` | `ExpressiveRadio(...)` / `ExpressiveRadioButton(...)` |
| `Slider` | `ExpressiveSlider(...)` / `ExpressiveStepper(...)` |
| `Dismissible` | `ExpressiveSwipeToReveal(...)` |
| `Card` / `ListTile` | `ExpressiveCard(...)` / `ExpressiveTitleCard(...)` / `ExpressiveAppCard(...)` |
| `CircleAvatar` | `ExpressiveAvatar.image(...)` / `.icon(...)` / `.monogram(...)` |
| `Scrollbar` + `ListView` | `ExpressiveListView.builder(...)` or `ExpressiveScrollbar(...)` + `ExpressiveScrollItem(...)` |
| `CircularProgressIndicator` | `ExpressiveArcProgressIndicator(...)` / `.fullScreen(...)` |
| `LinearProgressIndicator` | `ExpressiveLinearProgressIndicator(...)` / `.indeterminate()` |
| `AlertDialog` / `showDialog` | `ExpressiveAlertDialog(...)` / `showExpressiveDialog(...)` |
| `SnackBar` / Toast confirmation | `showExpressiveConfirmation(...)` / `showExpressiveOpenOnPhone(...)` |
| `showTimePicker` / `CupertinoTimerPicker` | `ExpressiveTimePicker(...)` / `ExpressiveTimePicker.timer(...)` |
| `showDatePicker` | `ExpressiveDatePicker(...)` |
| `ThemeData(...)` | `ExpressiveTheme.light(...)` / `ExpressiveTheme.dark(...)` |
| `GoogleFonts.xxx()` | `ExpressiveFonts.xxx` |
| `Icon(Icons.xxx)` | `HugeIcon(icon: HugeIcons.xxx)` |
