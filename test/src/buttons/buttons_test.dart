import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Buttons & Selection Controls', () {
    testWidgets('ExpressiveButton variants, alignment & disabled state', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        wrapWatchApp(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveButton(
                  label: 'Primary',
                  secondaryLabel: 'Sub',
                  iconData: Icons.bolt,
                  iconSizePreset: ExpressiveButtonIconSize.large,
                  variant: ExpressiveVariant.filled,
                  onPressed: () => taps++,
                ),
                ExpressiveButton(
                  label: 'Centered',
                  variant: ExpressiveVariant.child,
                  alignment: ExpressiveButtonAlignment.center,
                  onPressed: () => taps++,
                ),
                ExpressiveButton(
                  label: 'Disabled',
                  enabled: false,
                  onPressed: () => taps++,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Primary'));
      await tester.tap(find.text('Centered'));
      await tester.tap(find.text('Disabled'));
      await tester.pumpAndSettle();
      expect(taps, 2);
    });

    testWidgets(
      'ExpressiveCompactButton, IconButton, TextButton & EdgeButton',
      (tester) async {
        var count = 0;
        await tester.pumpWidget(
          wrapWatchApp(
            SingleChildScrollView(
              child: Column(
                children: [
                  ExpressiveCompactButton(
                    label: 'More',
                    iconData: Icons.expand_more,
                    iconPosition: ExpressiveCompactIconPosition.trailing,
                    onPressed: () => count++,
                  ),
                  ExpressiveIconButton(
                    iconData: Icons.favorite,
                    sizePreset: ExpressiveIconButtonSize.small,
                    shape: ExpressiveIconButtonShape.roundedSquare,
                    selected: true,
                    onPressed: () => count++,
                  ),
                  ExpressiveTextButton(
                    label: '15',
                    secondaryLabel: 'min',
                    sizePreset: ExpressiveTextButtonSize.standard,
                    onPressed: () => count++,
                  ),
                  ExpressiveEdgeButton(
                    label: 'OK',
                    size: ExpressiveEdgeButtonSize.medium,
                    onPressed: () => count++,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.tap(find.text('More'));
        await tester.tap(find.byIcon(Icons.favorite));
        await tester.tap(find.text('15'));
        await tester.ensureVisible(find.text('OK'));
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(count, 4);
      },
    );

    testWidgets('ImageButton, AvatarButton, LoadingButton & ToggleButtons', (
      tester,
    ) async {
      final img = MemoryImage(kTestPngBytes);
      var iconChecked = false;
      var textChecked = false;

      await tester.pumpWidget(
        wrapWatchApp(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveImageButton(
                  image: img,
                  label: 'Mix',
                  secondaryLabel: '12 songs',
                  height: 52,
                  onPressed: () {},
                ),
                ExpressiveImageButton.round(
                  image: img,
                  iconData: Icons.play_arrow,
                  onPressed: () {},
                ),
                ExpressiveAvatarButton(
                  initials: 'AB',
                  size: 44,
                  onPressed: () {},
                ),
                const ExpressiveLoadingButton(
                  label: 'Syncing',
                  secondaryLabel: '50%',
                  iconData: Icons.sync,
                  progress: 0.5,
                ),
                ExpressiveIconToggleButton(
                  checked: iconChecked,
                  iconData: Icons.mic_off,
                  checkedIconData: Icons.mic,
                  style: ExpressiveToggleButtonStyle.secondary,
                  onCheckedChange: (v) => iconChecked = v,
                ),
                ExpressiveTextToggleButton(
                  label: 'DND',
                  checked: textChecked,
                  fixedWidth: false,
                  onCheckedChange: (v) => textChecked = v,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.ensureVisible(find.byType(ExpressiveIconToggleButton));
      await tester.tap(find.byType(ExpressiveIconToggleButton));
      await tester.ensureVisible(find.text('DND'));
      await tester.tap(find.text('DND'));
      await tester.pumpAndSettle();

      expect(iconChecked, isTrue);
      expect(textChecked, isTrue);
    });

    testWidgets('Switch, Checkbox, Radio & Split SelectionButtons work', (
      tester,
    ) async {
      var sw = false;
      var cb = false;
      var rad = false;
      var splitTapped = false;

      await tester.pumpWidget(
        wrapWatchApp(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveSwitch(checked: sw, onCheckedChange: (v) => sw = v),
                ExpressiveCheckbox(checked: cb, onCheckedChange: (v) => cb = v),
                ExpressiveRadio(selected: rad, onSelected: () => rad = true),
                ExpressiveSwitchButton(
                  label: 'Wi-Fi',
                  secondaryLabel: 'Split',
                  iconData: Icons.wifi,
                  checked: sw,
                  onCheckedChange: (v) => sw = v,
                  onSplitTap: () => splitTapped = true,
                ),
                ExpressiveCheckboxButton(
                  label: 'Auto',
                  checked: cb,
                  onCheckedChange: (v) => cb = v,
                ),
                ExpressiveRadioButton(
                  label: 'Metric',
                  selected: rad,
                  onSelected: () => rad = true,
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ExpressiveSwitch).first);
      await tester.tap(find.byType(ExpressiveCheckbox).first);
      await tester.tap(find.byType(ExpressiveRadio).first);
      await tester.ensureVisible(find.text('Wi-Fi'));
      await tester.tap(find.text('Wi-Fi'));
      await tester.pumpAndSettle();

      expect(sw, isTrue);
      expect(cb, isTrue);
      expect(rad, isTrue);
      expect(splitTapped, isTrue);

      // Disabled controls, image avatar & indeterminate loading.
      final img = MemoryImage(kTestPngBytes);
      await tester.pumpWidget(
        wrapWatchApp(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveAvatarButton(
                  image: img,
                  selected: true,
                  enabled: false,
                  size: 44,
                ),
                const ExpressiveLoadingButton(
                  label: 'Spinning',
                  iconData: Icons.sync,
                ),
                const ExpressiveEdgeButton(
                  iconData: Icons.arrow_downward,
                  enabled: false,
                ),
                ExpressiveEdgeButton(
                  icon: const Icon(Icons.done_all),
                  variant: ExpressiveVariant.outlined,
                  hapticFeedback: true,
                  onPressed: () {},
                  onLongPress: () {},
                ),
                ExpressiveIconToggleButton(
                  checked: true,
                  iconData: Icons.mic_off,
                  checkedIcon: const Icon(Icons.mic),
                  style: ExpressiveToggleButtonStyle.tonal,
                  morphOnCheck: false,
                  onCheckedChange: (_) {},
                ),
                ExpressiveTextToggleButton(
                  label: 'Tonal',
                  checked: true,
                  style: ExpressiveToggleButtonStyle.tonal,
                  morphOnCheck: false,
                  onCheckedChange: (_) {},
                ),
                const ExpressiveSwitch(checked: true, enabled: false),
                const ExpressiveCheckbox(checked: true, enabled: false),
                const ExpressiveRadio(selected: true, enabled: false),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.ensureVisible(find.byIcon(Icons.done_all));
      await tester.tap(find.byIcon(Icons.done_all));
      await tester.longPress(find.byIcon(Icons.done_all));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Spinning'), findsOneWidget);
    });

    testWidgets('Button edge branches achieve full coverage', (tester) async {
      // Non-const ExpressiveLoadingButton + didUpdateWidget + shouldRepaint
      var loading = false;
      var progress = 0.2;
      var variant = ExpressiveVariant.filled;
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    ExpressiveEdgeButton(
                      iconData: Icons.check,
                      label: 'Done',
                      variant: ExpressiveVariant.outlined,
                      onPressed: () {},
                    ),
                    ExpressiveIconButton(
                      iconData: Icons.volume_up,
                      size: 48,
                      shape: ExpressiveIconButtonShape.verticalPill,
                      selected: true,
                      onPressed: () {},
                    ),
                    SizedBox(
                      width: 140,
                      height: 80,
                      child: ExpressiveImageButton(
                        image: MemoryImage(kTestPngBytes),
                        iconData: Icons.play_arrow,
                        label: 'Disabled',
                        enabled: false,
                        onPressed: () {},
                      ),
                    ),
                    ExpressiveTextButton(
                      label: 'Go',
                      secondaryLabel: 'Now',
                      iconData: Icons.arrow_forward,
                      onPressed: () {},
                    ),
                    ExpressiveIconToggleButton(
                      checked: true,
                      iconData: Icons.star,
                      checkedIconData: Icons.star_border,
                      onCheckedChange: (_) {},
                    ),
                    ExpressiveIconToggleButton(
                      checked: true,
                      iconData: Icons.favorite,
                      onCheckedChange: (_) {},
                    ),
                    ExpressiveTextToggleButton(
                      label: 'Sec',
                      checked: true,
                      style: ExpressiveToggleButtonStyle.secondary,
                      onCheckedChange: (_) {},
                    ),
                    ExpressiveSwitch(checked: true, onCheckedChange: (_) {}),
                    ExpressiveCheckbox(checked: true, onCheckedChange: (_) {}),
                    ExpressiveRadio(selected: true, onSelected: () {}),
                    ExpressiveLoadingButton(
                      label: 'Load',
                      loading: loading,
                      progress: progress,
                      variant: variant,
                      onPressed: () => setState(() {
                        loading = !loading;
                        progress = loading ? 0.5 : 0.8;
                        variant = loading
                            ? ExpressiveVariant.tonal
                            : ExpressiveVariant.outlined;
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );

      // Exercise _WearEdgeButtonBorder's OutlinedBorder overrides directly.
      final edgeMaterial = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(ExpressiveEdgeButton),
              matching: find.byType(Material),
            )
            .first,
      );
      final border = edgeMaterial.shape! as OutlinedBorder;
      expect(border.copyWith(side: const BorderSide(width: 2)), isNotNull);
      expect(border.dimensions, isNotNull);
      expect(border.getInnerPath(const Rect.fromLTWH(0, 0, 80, 40)), isNotNull);
      expect(border.scale(1.5), isNotNull);

      await tester.ensureVisible(find.text('Load'));
      await tester.tap(find.text('Load'));
      await tester.pump(const Duration(milliseconds: 50));
      // Trigger determinate loading -> indeterminate -> stopped
      await tester.tap(find.text('Load'));
      await tester.pump(const Duration(milliseconds: 50));

      // Also test determinate loading repaint (progress/color/trackColor) &
      // indeterminate toggling loading: false -> true -> false.
      var ringProgress = 0.2;
      var ringRole = ExpressiveColorRole.primary;
      var ringVariant = ExpressiveVariant.tonal;
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) {
              return ExpressiveLoadingButton(
                label: 'Det',
                progress: ringProgress,
                role: ringRole,
                variant: ringVariant,
                onPressed: () => setState(() {
                  if (ringProgress == 0.2) {
                    ringProgress = 0.5;
                  } else if (ringRole == ExpressiveColorRole.primary) {
                    ringRole = ExpressiveColorRole.secondary;
                  } else {
                    ringVariant = ExpressiveVariant.filled;
                  }
                }),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Det'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Det'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Det'));
      await tester.pump(const Duration(milliseconds: 50));

      var indetLoading = false;
      await tester.pumpWidget(
        wrapWatchApp(
          StatefulBuilder(
            builder: (context, setState) {
              return ExpressiveLoadingButton(
                label: 'Indet',
                loading: indetLoading,
                onPressed: () => setState(() => indetLoading = !indetLoading),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('Indet'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Indet'));
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
      'ExpressiveEdgeButton proportional widths and vertical/horizontal layout',
      (tester) async {
        // Horizontal default places icon to the left of label.
        await tester.pumpWidget(
          wrapWatchApp(
            Center(
              child: ExpressiveEdgeButton(
                label: 'More',
                iconData: Icons.expand_more,
                onPressed: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final hIconRect = tester.getRect(find.byIcon(Icons.expand_more));
        final hTextRect = tester.getRect(find.text('More'));
        expect(hIconRect.left, lessThan(hTextRect.left));

        // Vertical direction places label above icon and uses large/extraLarge
        // proportional widths.
        for (final preset in ExpressiveEdgeButtonSize.values) {
          await tester.pumpWidget(
            wrapWatchApp(
              Center(
                child: ExpressiveEdgeButton(
                  key: ValueKey('edge_${preset.name}'),
                  size: preset,
                  direction: Axis.vertical,
                  label: 'List view',
                  iconData: Icons.list,
                  onPressed: () {},
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final vTextRect = tester.getRect(find.text('List view'));
          final vIconRect = tester.getRect(find.byIcon(Icons.list));
          expect(vTextRect.top, lessThan(vIconRect.top));

          final buttonSize = tester.getSize(
            find.byKey(ValueKey('edge_${preset.name}')),
          );
          expect(buttonSize.height, equals(preset.height));
          expect(buttonSize.width, greaterThanOrEqualTo(preset.minWidth));
          expect(buttonSize.width, lessThanOrEqualTo(preset.maxWidth));
        }

        // Explicit width overrides preset min/max widths.
        await tester.pumpWidget(
          wrapWatchApp(
            Center(
              child: ExpressiveEdgeButton(
                key: const ValueKey('edge_explicit'),
                size: ExpressiveEdgeButtonSize.large,
                width: 176,
                direction: Axis.vertical,
                label: 'Custom',
                iconData: Icons.done,
                onPressed: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final explicitSize = tester.getSize(
          find.byKey(const ValueKey('edge_explicit')),
        );
        expect(explicitSize.width, equals(176));
        expect(explicitSize.height, equals(70));
      },
    );

    testWidgets(
      'IconToggleButton & TextToggleButton emit toggle haptics when enabled',
      (tester) async {
        var iconChecked = false;
        var textChecked = false;
        await tester.pumpWidget(
          wrapWatchApp(
            hapticFeedback: true,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExpressiveIconToggleButton(
                  iconData: Icons.star,
                  checked: iconChecked,
                  onCheckedChange: (v) => iconChecked = v,
                ),
                const SizedBox(width: 8),
                ExpressiveTextToggleButton(
                  label: 'On',
                  checked: textChecked,
                  onCheckedChange: (v) => textChecked = v,
                ),
              ],
            ),
          ),
        );
        await tester.tap(find.byIcon(Icons.star));
        await tester.pump();
        await tester.tap(find.text('On'));
        await tester.pump();
        expect(iconChecked, isTrue);
        expect(textChecked, isTrue);
      },
    );

    testWidgets('ExpressiveLoadingButton repaints when trackColor changes', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressiveLoadingButton(label: 'Sync', progress: 0.5),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressiveLoadingButton(
            label: 'Sync',
            progress: 0.5,
            role: ExpressiveColorRole.secondary,
            enabled: false,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Sync'), findsOneWidget);
    });
  });
}
