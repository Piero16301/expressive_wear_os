## 0.2.4

* **Zero-Rebuild Compositor Animations for `ExpressiveScrollEdgeButton` & `ExpressiveEdgeButton`**:
  * Added optional `contentOpacity` (`Animation<double>?`) to `ExpressiveEdgeButton` (`lib/src/buttons/expressive_edge_button.dart`) with a `_wrapContentOpacity` helper that wraps the inner label/icon content in a `FadeTransition` without affecting container opacity or rebuilding the button.
  * Refactored `ExpressiveScrollEdgeButton` (`lib/src/scroll/expressive_scroll_edge_button.dart`) to avoid rebuilding `ExpressiveEdgeButton` on every scroll tick:
    * Split visibility (`_isVisible`, `> 0.02`) and interactivity (`_isInteractive`, `> 0.3`) into dedicated `ValueNotifier<bool>` instances (properly disposed in `dispose()`), scoping `IgnorePointer` updates to `_isInteractive`.
    * Replaced per-frame `Transform.scale`, `foregroundColor.withValues(alpha: ...)`, and icon `FadeTransition` wrappers with compositor-driven `ScaleTransition` (`_scaleAnimation` via `Animation<double>.fromValueListenable(_progress)`) and `contentOpacity` (`_contentOpacityAnimation` mapping `(scale - 0.45) / 0.30` clamped to `0.0–1.0`).
    * Ensured `_updateProgress()` always emits exact `0.0` and `1.0` boundary transitions even when the delta is within the `0.002` threshold.
* **Dependencies**:
  * Bumped `pigeon` dev dependency from `^31.0.0` to `^31.1.0` in `pubspec.yaml`.
* **Tests & Verification**:
  * Added widget regression test in `test/src/scroll/scroll_test.dart` (`'ExpressiveScrollEdgeButton updates scale, fade, and interactivity without rebuilding ExpressiveEdgeButton'`) verifying visibility, `IgnorePointer`, `contentOpacity`, and identical button instance retention across scroll progress (`~0.2`, `~0.6`, and `1.0`).
  * Updated [`README.md`](README.md) and [`SKILL.md`](SKILL.md) (plus the local skill) for `^0.2.4`.
  * Verified with **0** `dart analyze` issues and **136/136** passing package tests.

## 0.2.3

* **Official Wear OS Material 3 Expressive Rotary Physics & `ExpressiveScrollbar` Constants**:
  * Normalized native Android rotary encoder deltas in `ExpressiveWearOsPlugin.kt` (`attachRotaryListener()`) by dividing `scaledVerticalScrollFactor` by `displayMetrics.density` so `ExpressiveRotaryInput.events` emits true logical pixels (`dp`) across all watch densities (`rotarySensitivity` now defaults to `1.0`).
  * Aligned `ExpressiveScrollbar` (`lib/src/scroll/expressive_scrollbar.dart`) with AOSP `androidx.wear.compose.foundation.rotary` (`RotaryScrollable.kt`, `RotaryVelocityTracker.kt`, `Haptics.kt`), `androidx.wear.compose.material3.ScrollIndicator`, and `Scaffold`:
    * Replaced exponential lerp smoothing with a critically-damped `SpringSimulation` (`stiffness = 1500.0`, `dampingRatio = 1.0`, `EdgeVisibilityThreshold = 0.3`).
    * Updated `_RotaryVelocityTracker` to AOSP `VelocityTracker1D` (`Strategy.Impulse`, `100 ms` horizon, `40 ms` stop threshold, `20`-sample history).
    * Implemented `FlingRotaryScrollableBehavior` + `RotaryFlingHandler` (`30 ms` high-res crown / `100 ms` low-res bezel fling timeframe via `isLowRes`, `0.7` fling scale factor, `50.0–8000.0 dp/s` velocity bounds, `0.015` scroll friction, and opposite-sign crown rebound filtering).
    * Added `30 ms` haptic throttling (`defaultHapticThrottle`) with a `25.0 dp` scroll threshold (`defaultHapticScrollThreshold`).
    * Applied official `ScrollIndicatorDefaults` geometry & timing: adaptive `strokeWidth` (`6.0 dp` for `>= 225 dp`, `5.0 dp` for `< 225 dp`), `marginRight = 2.0 dp` (`defaultEdgePadding`), `indicatorGap = 3.0 dp` (`defaultIndicatorGap`), `2000 ms` idle hide delay (`defaultIdleHideDelay`), and `10%` overscroll thumb shrink (`defaultOverscrollShrinkFraction` with `Cubic(0, 0, 0.3, 1)`).
* **Tests & Verification**:
  * Expanded `test/src/scroll/scroll_test.dart` and `test/src/controls/controls_test.dart` to cover the official Wear OS M3 Expressive rotary physics, velocity history trimming, high-res rebound filtering, low-res bezel mode, adaptive stroke width, overscroll shrink, idle hide timer, controller swap, and timer picker wheels.
  * Updated [`README.md`](README.md) and [`SKILL.md`](SKILL.md) (plus the local skill) for `^0.2.3`.
  * Verified with **0** `dart analyze` issues and **135/135** passing package tests (**99.65%** line coverage: `5381/5400` lines).

## 0.2.2

* **Language Flag Emojis in Localization `.arb` Files**:
  * Appended the corresponding country flag emoji (`🇺🇸`, `🇪🇸`, `🇮🇹`, `🇩🇪`, `🇫🇷`, `🇵🇹`) to all `language*` keys (`languageEnglish`, `languageSpanish`, `languageItalian`, `languageGerman`, `languageFrench`, `languagePortuguese`) across all 6 localization files (`lib/src/l10n/expressive_{de,en,es,fr,it,pt}.arb`) and regenerated `lib/src/l10n/generated/`.
* **Tests & Verification**:
  * Updated `test/src/theme/expressive_localization_extensions_test.dart` assertions to verify the localized language names with flag emojis.
  * Updated [`README.md`](README.md) and [`SKILL.md`](SKILL.md) (plus the local skill) for `^0.2.2`.
  * Verified with **0** `flutter analyze` issues and **131/131** passing package tests.

## 0.2.1

* **Indeterminate `ExpressiveLinearProgressIndicator` Variant**:
  * Converted `ExpressiveLinearProgressIndicator` (`lib/src/indicators/expressive_linear_progress_indicator.dart`) to a `StatefulWidget` and made `progress` optional (`double? progress`), rendering an infinite left-to-right Material 3 two-line sweep animation when `progress == null`.
  * Added the `const ExpressiveLinearProgressIndicator.indeterminate(...)` named constructor (defaulting `progress = null` and `showStopIndicator = false`), the `indeterminateDuration` parameter (default `1800 ms`), and the `isIndeterminate` getter, along with RTL directionality support in both `_LinearProgressPainter` and `_IndeterminateLinearProgressPainter`.
  * Added `ExpressiveLinearProgressIndicator.indeterminate()` to the first showcase page (`example/lib/src/pages/buttons_showcase_page.dart`) and to `example/lib/src/pages/indicators_and_progress_page.dart`.
* **Tests & Verification**:
  * Added indeterminate, dynamic transition, RTL, and edge-branch tests in `test/src/indicators/indicators_test.dart`, `test/src/buttons/buttons_test.dart`, `test/src/text/text_test.dart`, `test/src/controls/controls_test.dart`, and `test/src/foundation/foundation_test.dart`.
  * Updated [`README.md`](README.md) and [`SKILL.md`](SKILL.md) (plus the local skill) for `^0.2.1`.
  * Verified with **0** `flutter analyze` issues and **131/131** passing package tests (**99.55%** total / **99.60%** non-generated line coverage).

## 0.2.0

* **`ExpressiveScrollbar` Wear OS Material 3 Expressive Sweep Angle (`50.dp` Chord Spec)**:
  * Replaced the hardcoded `50°` default track angle in `ExpressiveScrollbar` (`lib/src/scroll/expressive_scrollbar.dart`) with dynamic chord-height calculation matching AOSP `androidx.wear.compose.material3.ScrollIndicator` (`indicatorHeight = 50.dp` via `2 * asin((50 / 2) / usableRadius)`), yielding `~30.19°` on `192 dp` screens, `~25.68°` on `225 dp` screens, and `~24.05°` on `240 dp` screens.
  * Changed `ExpressiveScrollbar.totalAngle` to `double?` (default `null`) while preserving explicit `10°–90°` overrides, and added `ExpressiveScrollbar.defaultIndicatorHeight` and `ExpressiveScrollbar.resolveDefaultSweepAngleRadians(...)`.
* **Native Wear OS Material 3 Expressive UI Haptics (`ExpressiveHapticType` & `ExpressiveHaptics`)**:
  * Added `ExpressiveHapticType` (`clockTick`, `toggleOn`, `toggleOff`, `contextClick`, `segmentFrequentTick`, `gestureEnd`, `gestureThresholdActivate`, `longPress`, `confirm`, `reject`) and `performHaptic` to Pigeon (`pigeon/messages.dart`), `ExpressiveWearOsPlatform`, `PigeonExpressiveWearOs`, and Android `ExpressiveWearOsPlugin.kt` using official `HapticFeedbackConstants` with safe API-level fallbacks.
  * Updated `ExpressiveHaptics` (`lib/src/foundation/expressive_wear_theme.dart`) to dispatch native Wear OS haptics instead of Flutter's heavy `lightImpact`/`mediumImpact` vibrations, adding `toggle`, `contextClick`, `segmentTick`, `gestureEnd`, `gestureThreshold`, `confirm`, and `reject`.
  * Aligned component haptics with `androidx.wear.compose.material3`: standard button/card taps no longer buzz by default (unless `hapticFeedback: true` is passed); switches/checkboxes/toggles emit `TOGGLE_ON`/`TOGGLE_OFF`; radio buttons emit `CONTEXT_CLICK`; sliders/steppers emit `SEGMENT_FREQUENT_TICK`/`GESTURE_END`; `ExpressiveSwipeToReveal` emits `GESTURE_THRESHOLD_ACTIVATE` when crossing reveal/full-swipe thresholds; `ExpressiveConfirmationOverlay` and `ExpressiveOpenOnPhoneOverlay` emit `CONFIRM`/`REJECT`; and `ExpressiveMediaPlayer` emits `TOGGLE_ON`/`TOGGLE_OFF` on play/pause and `CLOCK_TICK` on previous/next.
* **First-Tap & Stepper Rotary Fixes**:
  * Fixed `ExpressiveInteractiveSurface` (`lib/src/foundation/expressive_interactive_surface.dart`) swallowing the first tap on physical devices by initializing `_scaleController` and `_morphController` eagerly in `initState()` and keeping the widget tree topology invariant during press animations.
  * Fixed inverted rotary crown direction in `ExpressiveStepper` (`lib/src/controls/expressive_stepper.dart`) so clockwise rotation increases the value (matching `ExpressiveSlider`), and added `invertRotary` (default `false`).
  * Added a manual back `ExpressiveIconButton` to the full-screen stepper modal in `example/lib/src/pages/slider_and_stepper_page.dart`.
* **Tests & Verification**:
  * Added unit and widget regression tests in `test/src/scroll/scroll_test.dart`, `test/src/foundation/foundation_test.dart`, `test/src/controls/controls_test.dart`, and `test/expressive_wear_os_pigeon_test.dart`.
  * Updated [`README.md`](README.md) and [`SKILL.md`](SKILL.md) (plus the local skill) for `^0.2.0`.
  * Verified with **0** `dart analyze` issues and **129/129** passing package tests (**99.43%** total / **99.48%** non-generated line coverage, plus `example` widget test).

## 0.1.1

* **`ExpressiveInteractiveSurface` Navigation & `TickerMode` Reset Fix**:
  * Added `_resetToRestingState()` in `_ExpressiveInteractiveSurfaceState` (`lib/src/foundation/expressive_interactive_surface.dart`) to reset `_pressed = false`, stop and restore `_scaleController` and `_morphController` to `1.0`, and clear `_colorTween` / `_shapeTween` so `_currentColor()` and `_currentShape()` resolve directly to the resting state (`widget.backgroundColor` and `_targetShape(pressed: false)`).
  * Hooked `didChangeDependencies()` to call `_resetToRestingState()` when `!TickerMode.valuesOf(context).enabled` while pressed or animating (preventing frozen mid-morph pressed shapes when an opaque route covers the surface and is later popped).
  * Hooked `deactivate()` to clear press state/tweens, stop active controllers, and schedule resetting controller values to `1.0` post-frame when mounted, avoiding `setState()` during `build`.
  * Updated `_startMorph()` to stop `_morphController` and clear tweens when `beginColor == targetColor && beginShape == targetShape` (preventing same-frame down/up taps from continuing the initial press morph toward `pressedRadius`).
* **Tests & Verification**:
  * Added navigation/pop regression widget test in `test/src/foundation/foundation_test.dart` verifying `Material.shape` immediately returns to `ExpressiveShapes.full` and scale to `1.0` after covering and popping a route.
  * Updated [`README.md`](README.md) and [`SKILL.md`](SKILL.md) (plus the local skill) for `^0.1.1`.
  * Verified with **0** `dart analyze` issues and **120/120** passing tests.

## 0.1.0

* **60 Hz Wear OS Scroll & Rendering Performance Overhaul**:
  * Rewrote `ExpressiveScrollItem` (`lib/src/scroll/expressive_scroll_item.dart`) as a `SingleChildRenderObjectWidget` backed by `RenderExpressiveScrollItem` (`RenderProxyBox`) wrapping its `child` in an internal `RepaintBoundary` and applying scale/opacity via `LayerHandle<TransformLayer>` and `LayerHandle<OpacityLayer>` directly in `paint()` — eliminating per-frame widget rebuilds, layout passes, and card/image re-rasterization during scroll while adding viewport culling and a center-deadzone fast path.
  * Eliminated per-pixel `setState()` in `ExpressiveScrollbar` (`lib/src/scroll/expressive_scrollbar.dart`) by passing `controller` directly as `repaint` to `_CircularScrollIndicatorPainter`, isolating the indicator in a `RepaintBoundary`, and driving fade-in/out with `AnimationController` + `FadeTransition`.
  * Consolidated `ExpressiveInteractiveSurface` (`lib/src/foundation/expressive_interactive_surface.dart`) animations with lazy `AnimationController` allocation (zero controllers allocated for resting list items) and cached child subtrees, fixing `_startMorph` state ordering so press shape morphs always animate smoothly from the previous state.
  * Cached laid-out `TextPainter` instances in `ExpressiveCurvedText` (`lib/src/text/expressive_time_text.dart`) and wrapped its `CustomPaint` in a `RepaintBoundary`.
  * Replaced `setState()` and `Opacity` in `ExpressiveScrollEdgeButton` (`lib/src/scroll/expressive_scroll_edge_button.dart`) with `ValueNotifier<double>` + `ValueListenableBuilder`, `RepaintBoundary`, and `FadeTransition`.
  * Isolated `CustomPaint` in `RepaintBoundary` across indicators, charts, loading/confirmation rings, slider, and media player, and replaced animated `Opacity` in `ExpressivePicker` with `FadeTransition`.
* **New `ExpressiveListView` Component**:
  * Added `ExpressiveListView` (`lib/src/scroll/expressive_list_view.dart`, exported from `lib/expressive_wear_os.dart`) with default, `.builder`, and `.separated` constructors for lazy virtualized Wear OS lists with built-in `ExpressiveScrollItem` scaling/opacity and optional `ExpressiveScrollbar` + rotary crown support.
* **Tests & Verification**:
  * Added regression and coverage tests in `test/src/scroll/scroll_test.dart`, `test/src/foundation/foundation_test.dart`, and `test/src/text/text_test.dart`.
  * Verified with **0** `dart analyze` issues and **119/119** passing tests at **99.43%** line coverage (`5081/5110` lines).

## 0.0.4

* **Proportional `ExpressiveEdgeButtonSize` Widths & Vertical Layout**:
  * Added proportional `minWidth` / `maxWidth` presets to `ExpressiveEdgeButtonSize` (`extraSmall`/`small`: `98–128`, `medium`: `108–136`, `large`: `120–148`, `extraLarge`: `136–164`), clamped to the available screen width while preserving explicit `width` overrides.
  * Added `Axis direction` (default `Axis.horizontal`) to `ExpressiveEdgeButton` and `ExpressiveScrollEdgeButton` so Wear OS Material 3 Expressive edge buttons across all sizes can render `label` centered above the icon (`Axis.vertical`) with `fromLTRB(16, 8, 16, 10)` padding, `labelMedium`/`labelSmall` typography, and `iconSize` defaulting to `18` (`20` in horizontal mode).
  * Added a `4 dp` bottom margin inside `ExpressiveScrollEdgeButton` so the lower contour sits cleanly above the circular watch bezel across all `ExpressiveEdgeButtonSize` presets.
  * Updated `ScrollShowcasePage` (`example/lib/src/pages/scroll_showcase_page.dart`) with a `large` vertical `ExpressiveScrollEdgeButton` (`"List view"`).
  * Added widget tests in `test/src/buttons/buttons_test.dart` and `test/src/scroll/scroll_test.dart` covering horizontal/vertical layout, all `ExpressiveEdgeButtonSize` width bounds, explicit `width`, and `ExpressiveScrollEdgeButton` propagation.
  * Verified with **0** `flutter analyze` issues across package and `example/` and **113** passing package tests (+ example widget test).

## 0.0.3

* **`ExpressiveScrollItem` Center-Anchored Scaling & Tall-Item Support**:
  * Updated `ExpressiveScrollItem` (`lib/src/scroll/expressive_scroll_item.dart`) to anchor `Transform.scale` toward the viewport center (`Alignment.bottomCenter` in the upper half, `Alignment.topCenter` in the lower half, smoothly interpolated across center) via `anchorToCenter` (default `true`), eliminating empty gaps between adjacent items.
  * Measured distance from each item's nearest edge to the viewport center (`|signedDelta| - itemHeight / 2`) so tall cards (`120–180 dp`+) remain at `maxScale` while crossing the center instead of shrinking prematurely.
  * Updated default `minScale` from `0.5` to `0.75` and added optional `minOpacity` (default `1.0`) and `curve` (default `Curves.easeInOut`) parameters for smooth `TransformingLazyColumn`-style transitions without mutating layout height or causing `ScrollMetrics` jitter.
* **Example & Verification**:
  * Added `ScrollShowcasePage` (`example/lib/src/pages/scroll_showcase_page.dart`) demonstrating `ExpressiveScrollItem` with compact `52 dp` buttons/toggles and `128–148 dp` cards inside `ExpressiveScrollbar`.
  * Added widget tests in `test/src/scroll/scroll_test.dart` covering center anchoring, compact and tall items, `maxScrollExtent` stability, `minOpacity`, `curve`, and `anchorToCenter: false`.
  * Updated [`README.md`](README.md) and [`SKILL.md`](SKILL.md) (plus the local skill) for `^0.0.3` and the new `ExpressiveScrollItem` options.
  * Verified with **0** `flutter analyze` issues across package and `example/` and **111** passing package tests (+ example widget test).

## 0.0.2

* **`ExpressivePageIndicator` Optional Rotary Crown Support**:
  * Added optional `controller` (`PageController?`), `onPageChanged` (`ValueChanged<int>?`), `enableRotary` (`bool`, default `false`), `invertRotary` (`bool`, default `false`), `focusNode`, and `rotaryStepThreshold` (`double`, default `28.0`) to `ExpressivePageIndicator`.
  * Integrated `ExpressiveRotaryListener` and `ExpressiveRotaryInput.performHaptic` (`tick` on page change, `limit` at page bounds) while keeping `enableRotary: false` by default so inner `ExpressiveScrollbar`, `ExpressiveSlider`, `ExpressiveStepper`, and `ExpressiveMediaPlayer` widgets don't compete for rotary events.
  * Added widget tests in `test/src/indicators/indicators_test.dart` covering disabled default, rotary navigation, `tick`/`limit` haptics, and `invertRotary`.
* **Code Quality & CI Refinements**:
  * Deduplicated shared implementation in `ExpressiveSwitchButton`/`ExpressiveCheckboxButton` (`_ToggleSelectionButton`), `ExpressiveBodyText`/`ExpressiveCaptionText` (`_ExpressiveParagraphText`), and `ExpressiveChart.line` to resolve CodeFactor duplication checks.
  * Removed template `// TODO:` markers from `example/android/app/build.gradle.kts`.
  * Replaced the archived `VeryGoodOpenSource/very_good_coverage@v3` action in `.github/workflows/deploy.yaml` with an inline `lcov.info` coverage threshold check.
  * Updated `.github/cspell.json` dictionary words so `cspell` passes with **0** issues across all Markdown files.
* **Documentation & AI Agent Skill**:
  * Updated [`README.md`](README.md) with 10 Wear OS visual showcases (`screenshots/`) and `ExpressiveMediaPlayer` AOD footer examples.
  * Updated [`SKILL.md`](SKILL.md) (and the global skill) with the explicit `ROTARY CROWN RULE FOR PAGINATION` guidance and `^0.0.2` setup examples.
  * Verified with **0** `flutter analyze` issues and **99.56%** test line coverage (`4779/4800` lines across 108 tests).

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
  * Added `ExpressiveArcProgressIndicator` (inline and `.fullScreen()`, segmented and overflow support), `ExpressiveLinearProgressIndicator`, `ExpressiveLevelIndicator`, `ExpressivePageIndicator` (with optional `controller` + `enableRotary` crown pagination, disabled by default), and `ExpressiveChart`.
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
