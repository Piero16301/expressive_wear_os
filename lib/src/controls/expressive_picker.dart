import 'dart:async';

import 'package:expressive_wear_os/src/buttons/expressive_edge_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_breakpoints.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_motion.dart';
import 'package:expressive_wear_os/src/foundation/expressive_rotary_input.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:expressive_wear_os/src/l10n/expressive_localizations_helper.dart';
import 'package:expressive_wear_os/src/messages.g.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Single scrollable wheel column (`Picker` — `Type=Single Column` in Figma)
/// with top/bottom fade mask and smooth, continuous Wear OS rotary crown
/// tracking + magnetic snap-to-item physics.
class ExpressivePicker extends StatefulWidget {
  const new({
    required this.itemCount,
    required this.itemBuilder,
    this.initialItem = 0,
    this.onSelectedItemChanged,
    this.focused = true,
    this.overAndUnderCenterOpacity,
    this.enableRotary = true,
    this.rotarySensitivity = 0.72,
    this.looping = true,
    this.itemExtent = 40,
    this.label,
    this.width,
    this.height = 112,
    super.key,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index, bool selected)
  itemBuilder;
  final int initialItem;
  final ValueChanged<int>? onSelectedItemChanged;
  final bool focused;

  /// Optional override for the opacity of wheel items above and below the
  /// selected center item. Defaults to `0.55` when [focused] is true and `0.0`
  /// otherwise.
  final double? overAndUnderCenterOpacity;

  /// Whether the Wear OS rotary crown drives this picker while [focused] is
  /// true.
  final bool enableRotary;

  /// Multiplier applied to raw rotary pixel deltas so the wheel glides
  /// smoothly as you turn the crown before snapping to the nearest item.
  /// Defaults to `0.72` (calibrated for high-resolution Wear OS crowns).
  final double rotarySensitivity;
  final bool looping;
  final double itemExtent;
  final String? label;
  final double? width;
  final double height;

  @override
  State<ExpressivePicker> createState() => _ExpressivePickerState();
}

class _ExpressivePickerState extends State<ExpressivePicker> {
  late final FixedExtentScrollController _controller;
  late int _selectedIndex;
  Timer? _snapTimer;
  bool _limitHapticFired = false;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialItem.clamp(0, widget.itemCount - 1);
    _controller = FixedExtentScrollController(initialItem: _selectedIndex);
  }

  @override
  void didUpdateWidget(covariant ExpressivePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemCount != oldWidget.itemCount && widget.itemCount > 0) {
      final clamped = _selectedIndex.clamp(0, widget.itemCount - 1);
      if (clamped != _selectedIndex) {
        _selectedIndex = clamped;
        if (_controller.hasClients) {
          _controller.jumpToItem(clamped);
        }
      }
    }
  }

  @override
  void dispose() {
    _snapTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _handleRotaryDelta(double delta) {
    if (!mounted || widget.itemCount <= 0 || !_controller.hasClients) return;
    final position = _controller.position;
    final scaled = delta * widget.rotarySensitivity;
    final nextPixels = position.pixels + scaled;

    if (!widget.looping) {
      final minPx = position.minScrollExtent;
      final maxPx = position.maxScrollExtent;
      final clamped = nextPixels.clamp(minPx, maxPx);
      if ((clamped == minPx && scaled < 0) ||
          (clamped == maxPx && scaled > 0)) {
        if (!_limitHapticFired) {
          _limitHapticFired = true;
          unawaited(
            ExpressiveRotaryInput.performHaptic(
              context,
              type: ExpressiveRotaryHapticType.limit,
            ),
          );
        }
      } else {
        _limitHapticFired = false;
      }
      _controller.jumpTo(clamped);
    } else {
      _controller.jumpTo(nextPixels);
    }

    // Smoothly snap to the nearest item shortly after the crown stops turning.
    _snapTimer?.cancel();
    _snapTimer = Timer(const Duration(milliseconds: 110), () {
      if (!mounted || !_controller.hasClients) return;
      final nearest = (_controller.offset / widget.itemExtent).round();
      final target = widget.looping
          ? nearest
          : nearest.clamp(0, widget.itemCount - 1);
      _controller.animateToItem(
        target,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);

    final wheel = ExpressiveRotaryListener(
      enabled: widget.enableRotary && widget.focused,
      onRotaryDelta: _handleRotaryDelta,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.white,
              Colors.white,
              Colors.transparent,
            ],
            stops: [0.0, 0.24, 0.76, 1.0],
          ).createShader(bounds),
          blendMode: BlendMode.dstIn,
          child: ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: widget.itemExtent,
            physics: widget.focused
                ? const FixedExtentScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            diameterRatio: 1.6,
            overAndUnderCenterOpacity:
                widget.overAndUnderCenterOpacity ??
                (widget.focused ? 0.55 : 0.0),
            onSelectedItemChanged: (index) {
              final normalized = widget.itemCount > 0
                  ? index % widget.itemCount
                  : 0;
              setState(() => _selectedIndex = normalized);
              unawaited(ExpressiveRotaryInput.performHaptic(context));
              widget.onSelectedItemChanged?.call(normalized);
            },
            childDelegate: widget.looping
                ? ListWheelChildLoopingListDelegate(
                    children: List<Widget>.generate(widget.itemCount, (i) {
                      return Center(
                        child: widget.itemBuilder(
                          context,
                          i,
                          i == _selectedIndex,
                        ),
                      );
                    }),
                  )
                : ListWheelChildBuilderDelegate(
                    childCount: widget.itemCount,
                    builder: (context, i) => Center(
                      child: widget.itemBuilder(
                        context,
                        i,
                        i == _selectedIndex,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );

    if (widget.label == null) return wheel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label!,
          style: tokens.typography.titleSmall.copyWith(
            color: widget.focused ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        wheel,
      ],
    );
  }
}

/// Configuration mode for [ExpressiveTimePicker].
enum ExpressiveTimePickerMode {
  /// 12-hour clock (`HH : MM  AM/PM`).
  time12h,

  /// 24-hour clock (`HH : MM`).
  time24h,

  /// Timer / duration (`HH : MM : SS`).
  timer,
}

/// Wear OS Time & Timer Picker matching the official Google Figma `Pickers`
/// page (`Time Picker 12`, `Time Picker 24`, `Time Picker 24 + Seconds` /
/// Timer) with dynamic column header label, large Figma numerals, white
/// focused column, primary unfocused columns, bottom [ExpressiveEdgeButton]
/// confirm action, and smooth continuous rotary crown tracking.
class ExpressiveTimePicker extends StatefulWidget {
  const new({
    required this.onConfirm,
    this.mode,
    this.initialHour = 10,
    this.initialMinute = 9,
    this.initialSecond = 0,
    this.use24HourFormat = false,
    this.showSeconds = false,
    this.title,
    this.hourLabel,
    this.minuteLabel,
    this.secondLabel,
    this.periodLabel,
    this.rotarySensitivity = 0.72,
    super.key,
  });

  /// Convenience constructor configured for Timer selection (`HH : MM : SS`).
  const new timer({
    required this.onConfirm,
    this.initialHour = 0,
    this.initialMinute = 5,
    this.initialSecond = 0,
    this.title,
    this.hourLabel,
    this.minuteLabel,
    this.secondLabel,
    this.rotarySensitivity = 0.72,
    super.key,
  }) : mode = ExpressiveTimePickerMode.timer,
       use24HourFormat = true,
       showSeconds = true,
       periodLabel = null;

  final void Function(int hour, int minute, int second) onConfirm;

  /// Explicit picker mode (`time12h`, `time24h`, or `timer`). When null,
  /// inferred from [showSeconds] and [use24HourFormat].
  final ExpressiveTimePickerMode? mode;
  final int initialHour;
  final int initialMinute;
  final int initialSecond;
  final bool use24HourFormat;
  final bool showSeconds;

  /// Optional fixed header label. When omitted, displays the focused column's
  /// localized label (`Hour`, `Minute`, `Second`, `AM/PM`).
  final String? title;
  final String? hourLabel;
  final String? minuteLabel;
  final String? secondLabel;
  final String? periodLabel;
  final double rotarySensitivity;

  @override
  State<ExpressiveTimePicker> createState() => _ExpressiveTimePickerState();
}

class _ExpressiveTimePickerState extends State<ExpressiveTimePicker> {
  late int _hour;
  late int _minute;
  late int _second;
  late bool _isPm;
  int _focusedColumn = 0;

  ExpressiveTimePickerMode get _effectiveMode =>
      widget.mode ??
      (widget.showSeconds
          ? ExpressiveTimePickerMode.timer
          : (widget.use24HourFormat
                ? ExpressiveTimePickerMode.time24h
                : ExpressiveTimePickerMode.time12h));

  bool get _is12h => _effectiveMode == ExpressiveTimePickerMode.time12h;
  bool get _isTimer => _effectiveMode == ExpressiveTimePickerMode.timer;

  @override
  void initState() {
    super.initState();
    _isPm = widget.initialHour >= 12;
    _hour = _is12h
        ? (widget.initialHour % 12 == 0 ? 12 : widget.initialHour % 12)
        : widget.initialHour % 24;
    _minute = widget.initialMinute % 60;
    _second = widget.initialSecond % 60;
  }

  String _activeLabel(BuildContext context) {
    if (widget.title != null) return widget.title!;
    final l10n = resolveExpressiveLocalizations(context);
    return switch (_focusedColumn) {
      0 => widget.hourLabel ?? l10n.timePickerHour,
      1 => widget.minuteLabel ?? l10n.timePickerMinute,
      2 =>
        _isTimer
            ? (widget.secondLabel ?? l10n.timePickerSecond)
            : (widget.periodLabel ?? l10n.timePickerPeriod),
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final isLarge = ExpressiveBreakpoints.isLarge(context);
    final l10n = resolveExpressiveLocalizations(context);
    final dim = ExpressiveWearColorTokens.fromScheme(scheme);

    final isThreeCol = _isTimer || _is12h;
    final fontSize = isThreeCol
        ? (isLarge ? 32.0 : 28.0)
        : (isLarge ? 38.0 : 34.0);
    final numStyle = tokens.typography.numeralSmall.copyWith(
      fontSize: fontSize,
      height: 1,
      fontWeight: FontWeight.w600,
    );

    Widget numberItem(
      String text, {
      required bool isColFocused,
      required bool isSelected,
    }) {
      final color = isColFocused
          ? (isSelected ? scheme.onSurface : scheme.onSurfaceVariant)
          : dim.primaryDim;
      return Text(text, style: numStyle.copyWith(color: color));
    }

    final hourCount = _is12h ? 12 : 24;
    final colW = isThreeCol ? (isLarge ? 56.0 : 48.0) : (isLarge ? 70.0 : 60.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final edgeHeight = ExpressiveEdgeButtonSize.small.height;
        const headerSpace = 30.0;
        final available = constraints.maxHeight.isFinite
            ? (constraints.maxHeight - edgeHeight - headerSpace - 4).clamp(
                64.0,
                isLarge ? 124.0 : 104.0,
              )
            : (isLarge ? 116.0 : 100.0);
        final itemExtent = (available / 2.6).clamp(32.0, 44.0);

        return SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _activeLabel(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: tokens.typography.titleSmall.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _focusedColumn = 0),
                    child: ExpressivePicker(
                      width: colW,
                      height: available,
                      itemExtent: itemExtent,
                      rotarySensitivity: widget.rotarySensitivity,
                      itemCount: hourCount,
                      initialItem: _is12h ? _hour - 1 : _hour,
                      focused: _focusedColumn == 0,
                      onSelectedItemChanged: (i) =>
                          setState(() => _hour = _is12h ? i + 1 : i),
                      itemBuilder: (context, i, sel) {
                        final v = _is12h ? i + 1 : i;
                        return numberItem(
                          v.toString().padLeft(2, '0'),
                          isColFocused: _focusedColumn == 0,
                          isSelected: sel,
                        );
                      },
                    ),
                  ),
                  Text(':', style: numStyle.copyWith(color: dim.primaryDim)),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _focusedColumn = 1),
                    child: ExpressivePicker(
                      width: colW,
                      height: available,
                      itemExtent: itemExtent,
                      rotarySensitivity: widget.rotarySensitivity,
                      itemCount: 60,
                      initialItem: _minute,
                      focused: _focusedColumn == 1,
                      onSelectedItemChanged: (i) => setState(() => _minute = i),
                      itemBuilder: (context, i, sel) => numberItem(
                        i.toString().padLeft(2, '0'),
                        isColFocused: _focusedColumn == 1,
                        isSelected: sel,
                      ),
                    ),
                  ),
                  if (_isTimer) ...[
                    Text(':', style: numStyle.copyWith(color: dim.primaryDim)),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _focusedColumn = 2),
                      child: ExpressivePicker(
                        width: colW,
                        height: available,
                        itemExtent: itemExtent,
                        rotarySensitivity: widget.rotarySensitivity,
                        itemCount: 60,
                        initialItem: _second,
                        focused: _focusedColumn == 2,
                        onSelectedItemChanged: (i) =>
                            setState(() => _second = i),
                        itemBuilder: (context, i, sel) => numberItem(
                          i.toString().padLeft(2, '0'),
                          isColFocused: _focusedColumn == 2,
                          isSelected: sel,
                        ),
                      ),
                    ),
                  ] else if (_is12h) ...[
                    const SizedBox(width: 4),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _focusedColumn = 2),
                      child: ExpressivePicker(
                        width: isLarge ? 54 : 46,
                        height: available,
                        itemExtent: itemExtent,
                        rotarySensitivity: widget.rotarySensitivity,
                        itemCount: 2,
                        looping: false,
                        initialItem: _isPm ? 1 : 0,
                        focused: _focusedColumn == 2,
                        onSelectedItemChanged: (i) =>
                            setState(() => _isPm = i == 1),
                        itemBuilder: (context, i, sel) => Text(
                          i == 0 ? l10n.timePickerAm : l10n.timePickerPm,
                          style: tokens.typography.titleLarge.copyWith(
                            fontSize: isLarge ? 24 : 20,
                            fontWeight: FontWeight.w600,
                            color: _focusedColumn == 2
                                ? (sel
                                      ? scheme.onSurface
                                      : scheme.onSurfaceVariant)
                                : dim.primaryDim,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              ExpressiveEdgeButton(
                icon: const HugeIcon(icon: HugeIcons.strokeRoundedTick01),
                variant: ExpressiveVariant.filled,
                onPressed: () {
                  final finalHour = _is12h
                      ? (_hour % 12) + (_isPm ? 12 : 0)
                      : _hour;
                  widget.onConfirm(finalHour, _minute, _second);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Column order for [ExpressiveDatePicker] matching Figma's 3 date layouts.
enum ExpressiveDatePickerOrder { monthDayYear, dayMonthYear, yearMonthDay }

/// Resolves the localized [ExpressiveDatePickerOrder] for [locale].
ExpressiveDatePickerOrder resolveDatePickerOrder(Locale? locale) {
  if (locale == null) return ExpressiveDatePickerOrder.dayMonthYear;
  final lang = locale.languageCode.toLowerCase();
  final country = (locale.countryCode ?? '').toUpperCase();
  if (const {'ja', 'ko', 'zh', 'hu', 'lt', 'eu'}.contains(lang)) {
    return ExpressiveDatePickerOrder.yearMonthDay;
  }
  if (lang == 'en' &&
      (country.isEmpty || const {'US', 'PH', 'CA'}.contains(country))) {
    return ExpressiveDatePickerOrder.monthDayYear;
  }
  return ExpressiveDatePickerOrder.dayMonthYear;
}

/// 3-step Wear OS Date Picker matching the official Google Figma `Pickers`
/// page (`Date Picker`): centers one large focused wheel at a time with the
/// adjacent step peeking cleanly on the left/right edges, resolves
/// day/month/year order automatically from [Localizations], uses a Tonal
/// `ExpressiveEdgeButton` (`>`) for steps 1–2 and a Filled
/// `ExpressiveEdgeButton` (`✓`) for step 3.
class ExpressiveDatePicker extends StatefulWidget {
  const new({
    required this.onConfirm,
    this.initialDate,
    this.minYear = 1970,
    this.maxYear = 2050,
    this.order,
    this.monthNames,
    this.dayLabel,
    this.monthLabel,
    this.yearLabel,
    this.rotarySensitivity = 0.72,
    super.key,
  });

  final ValueChanged<DateTime> onConfirm;
  final DateTime? initialDate;
  final int minYear;
  final int maxYear;

  /// Explicit column order. When null, automatically resolved from
  /// `Localizations.maybeLocaleOf(context)`.
  final ExpressiveDatePickerOrder? order;

  /// Optional 12-element list of month abbreviations. Defaults to localized
  /// English/Spanish names.
  final List<String>? monthNames;
  final String? dayLabel;
  final String? monthLabel;
  final String? yearLabel;
  final double rotarySensitivity;

  @override
  State<ExpressiveDatePicker> createState() => _ExpressiveDatePickerState();
}

enum _DatePart { day, month, year }

class _ExpressiveDatePickerState extends State<ExpressiveDatePicker> {
  late int _year;
  late int _month;
  late int _day;
  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDate ?? DateTime.now();
    _year = d.year.clamp(widget.minYear, widget.maxYear);
    _month = d.month;
    _day = d.day;
  }

  int get _daysInMonth => DateTime(_year, _month + 1, 0).day;

  List<String> _shortMonthNames(Locale? locale) {
    DateFormat formatter;
    try {
      final tag = locale?.toLanguageTag();
      final lang = locale?.languageCode;
      final resolvedLocale = (tag != null && DateFormat.localeExists(tag))
          ? tag
          : (lang != null && DateFormat.localeExists(lang))
          ? lang
          : 'en';
      formatter = DateFormat.MMM(resolvedLocale);
    } on Exception {
      formatter = DateFormat.MMM();
    }
    return List<String>.generate(12, (index) {
      final raw = formatter
          .format(DateTime(2026, index + 1))
          .replaceAll('.', '');
      if (raw.isEmpty) return raw;
      return '${raw[0].toUpperCase()}${raw.substring(1)}';
    }, growable: false);
  }

  List<_DatePart> _partsFor(ExpressiveDatePickerOrder order) => switch (order) {
    ExpressiveDatePickerOrder.monthDayYear => const [
      _DatePart.month,
      _DatePart.day,
      _DatePart.year,
    ],
    ExpressiveDatePickerOrder.dayMonthYear => const [
      _DatePart.day,
      _DatePart.month,
      _DatePart.year,
    ],
    ExpressiveDatePickerOrder.yearMonthDay => const [
      _DatePart.year,
      _DatePart.month,
      _DatePart.day,
    ],
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final isLarge = ExpressiveBreakpoints.isLarge(context);
    final l10n = resolveExpressiveLocalizations(context);
    final locale = Localizations.maybeLocaleOf(context);
    final effectiveOrder = widget.order ?? resolveDatePickerOrder(locale);
    final parts = _partsFor(effectiveOrder);
    final months = widget.monthNames ?? _shortMonthNames(locale);
    final yearCount = (widget.maxYear - widget.minYear + 1).clamp(1, 200);
    final dim = ExpressiveWearColorTokens.fromScheme(scheme);

    String partTitle(_DatePart p) => switch (p) {
      _DatePart.day => widget.dayLabel ?? l10n.datePickerDay,
      _DatePart.month => widget.monthLabel ?? l10n.datePickerMonth,
      _DatePart.year => widget.yearLabel ?? l10n.datePickerYear,
    };

    final valueStyle = tokens.typography.numeralMedium.copyWith(
      fontSize: isLarge ? 38.0 : 34.0,
      height: 1,
      fontWeight: FontWeight.w600,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final edgeHeight = ExpressiveEdgeButtonSize.small.height;
        const headerSpace = 30.0;
        final available = constraints.maxHeight.isFinite
            ? (constraints.maxHeight - edgeHeight - headerSpace - 4).clamp(
                64.0,
                isLarge ? 124.0 : 104.0,
              )
            : (isLarge ? 116.0 : 100.0);
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final itemExtent = (available / 2.5).clamp(34.0, 46.0);
        final activePart = parts[_stepIndex];
        final peekX = availableWidth * 0.40;

        Widget buildWheel(
          _DatePart p, {
          required bool isFocused,
          required double focusFactor,
        }) {
          final selectedColor = Color.lerp(
            dim.primaryDim,
            scheme.onSurface,
            focusFactor,
          )!;
          final overUnderOpacity = (focusFactor * 0.55).clamp(0.0, 1.0);

          return switch (p) {
            _DatePart.month => ExpressivePicker(
              key: const ValueKey('date_month'),
              width: isLarge ? 110 : 94,
              height: available,
              itemExtent: itemExtent,
              focused: isFocused,
              overAndUnderCenterOpacity: overUnderOpacity,
              rotarySensitivity: widget.rotarySensitivity,
              itemCount: 12,
              initialItem: _month - 1,
              onSelectedItemChanged: (i) => setState(() {
                _month = i + 1;
                _day = _day.clamp(1, _daysInMonth);
              }),
              itemBuilder: (context, i, sel) => Text(
                months[i],
                style: valueStyle.copyWith(
                  color: sel ? selectedColor : scheme.onSurfaceVariant,
                ),
              ),
            ),
            _DatePart.day => ExpressivePicker(
              key: const ValueKey('date_day'),
              width: isLarge ? 92 : 80,
              height: available,
              itemExtent: itemExtent,
              focused: isFocused,
              overAndUnderCenterOpacity: overUnderOpacity,
              rotarySensitivity: widget.rotarySensitivity,
              itemCount: _daysInMonth,
              initialItem: _day - 1,
              onSelectedItemChanged: (i) => setState(() => _day = i + 1),
              itemBuilder: (context, i, sel) => Text(
                (i + 1).toString().padLeft(2, '0'),
                style: valueStyle.copyWith(
                  color: sel ? selectedColor : scheme.onSurfaceVariant,
                ),
              ),
            ),
            _DatePart.year => ExpressivePicker(
              key: const ValueKey('date_year'),
              width: isLarge ? 124 : 108,
              height: available,
              itemExtent: itemExtent,
              focused: isFocused,
              overAndUnderCenterOpacity: overUnderOpacity,
              rotarySensitivity: widget.rotarySensitivity,
              itemCount: yearCount,
              initialItem: (_year - widget.minYear).clamp(0, yearCount - 1),
              looping: false,
              onSelectedItemChanged: (i) => setState(() {
                _year = widget.minYear + i;
                _day = _day.clamp(1, _daysInMonth);
              }),
              itemBuilder: (context, i, sel) => Text(
                '${widget.minYear + i}',
                style: valueStyle.copyWith(
                  color: sel ? selectedColor : scheme.onSurfaceVariant,
                ),
              ),
            ),
          };
        }

        final isLastStep = _stepIndex == 2;

        return SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: AnimatedSwitcher(
                  duration: ExpressiveMotion.fastDuration,
                  child: Text(
                    partTitle(activePart),
                    key: ValueKey(activePart),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: tokens.typography.titleSmall.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: available,
                child: ClipRect(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: _stepIndex.toDouble()),
                    duration: ExpressiveMotion.defaultDuration,
                    curve: ExpressiveSpringCurve(tokens.motion.defaultEffects),
                    builder: (context, animatedStep, _) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          for (var idx = 0; idx < parts.length; idx++)
                            Builder(
                              builder: (context) {
                                final offset = idx - animatedStep;
                                final absOffset = offset.abs();
                                final focusFactor = (1.0 - absOffset).clamp(
                                  0.0,
                                  1.0,
                                );
                                final scale = 0.48 + 0.52 * focusFactor;
                                final opacity = absOffset <= 1.0
                                    ? (0.50 + 0.50 * focusFactor)
                                    : (0.50 *
                                          (1.0 - (absOffset - 1.0)).clamp(
                                            0.0,
                                            1.0,
                                          ));
                                final dx = offset * peekX;
                                final isCurrent = idx == _stepIndex;

                                var child = buildWheel(
                                  parts[idx],
                                  isFocused: isCurrent,
                                  focusFactor: focusFactor,
                                );

                                if (!isCurrent) {
                                  final canTap = absOffset <= 1.25;
                                  child = IgnorePointer(
                                    ignoring: !canTap,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: canTap
                                          ? () =>
                                                setState(() => _stepIndex = idx)
                                          : null,
                                      child: child,
                                    ),
                                  );
                                }

                                return Transform.translate(
                                  offset: Offset(dx, 0),
                                  child: Transform.scale(
                                    scale: scale,
                                    child: FadeTransition(
                                      opacity: AlwaysStoppedAnimation<double>(
                                        opacity.clamp(0.0, 1.0),
                                      ),
                                      child: child,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              ExpressiveEdgeButton(
                icon: HugeIcon(
                  icon: isLastStep
                      ? HugeIcons.strokeRoundedTick01
                      : HugeIcons.strokeRoundedArrowRight01,
                ),
                variant: isLastStep
                    ? ExpressiveVariant.filled
                    : ExpressiveVariant.tonal,
                onPressed: () {
                  if (!isLastStep) {
                    setState(() => _stepIndex++);
                  } else {
                    widget.onConfirm(DateTime(_year, _month, _day));
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
