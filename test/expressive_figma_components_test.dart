import 'dart:typed_data';

import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

final Uint8List _kTestPng = Uint8List.fromList(const [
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

Widget _watch(Widget child, {Size size = const Size(240, 240)}) {
  return MaterialApp(
    theme: ExpressiveWearTheme.buildThemeData(
      tokens: const ExpressiveWearTheme(hapticFeedback: false),
    ),
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: Scaffold(
        body: Center(
          child: SizedBox(width: size.width, height: size.height, child: child),
        ),
      ),
    ),
  );
}

void main() {
  group('Official M3E Wear OS components', () {
    testWidgets('Compact, Toggle, Selection and Loading buttons work', (
      tester,
    ) async {
      var compactTapped = false;
      var iconChecked = false;
      var textChecked = false;
      var switchChecked = false;
      var checkboxChecked = false;
      var radioSelected = false;

      await tester.pumpWidget(
        _watch(
          SingleChildScrollView(
            child: Column(
              children: [
                ExpressiveCompactButton(
                  label: 'More',
                  iconData: Icons.add,
                  onPressed: () => compactTapped = true,
                ),
                ExpressiveIconToggleButton(
                  checked: iconChecked,
                  iconData: Icons.mic,
                  onCheckedChange: (v) => iconChecked = v,
                ),
                ExpressiveTextToggleButton(
                  label: 'ON',
                  checked: textChecked,
                  onCheckedChange: (v) => textChecked = v,
                ),
                ExpressiveSwitchButton(
                  label: 'Wi-Fi',
                  checked: switchChecked,
                  onCheckedChange: (v) => switchChecked = v,
                ),
                ExpressiveCheckboxButton(
                  label: 'Sync',
                  checked: checkboxChecked,
                  onCheckedChange: (v) => checkboxChecked = v,
                ),
                ExpressiveRadioButton(
                  label: 'Metric',
                  selected: radioSelected,
                  onSelected: () => radioSelected = true,
                ),
                const ExpressiveLoadingButton(
                  label: 'Loading',
                  iconData: Icons.sync,
                  progress: 0.5,
                ),
                const ExpressivePlaceholder.button(animate: false),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.tap(find.byType(ExpressiveIconToggleButton));
      await tester.tap(find.text('ON'));
      await tester.tap(find.text('Wi-Fi'));
      await tester.tap(find.text('Sync'));
      await tester.ensureVisible(find.text('Metric'));
      await tester.tap(find.text('Metric'));
      await tester.pumpAndSettle();

      expect(compactTapped, isTrue);
      expect(iconChecked, isTrue);
      expect(textChecked, isTrue);
      expect(switchChecked, isTrue);
      expect(checkboxChecked, isTrue);
      expect(radioSelected, isTrue);
    });

    testWidgets('Cards, Avatars, Text, TimeText, and Shapes render', (
      tester,
    ) async {
      final img = MemoryImage(_kTestPng);
      await tester.pumpWidget(
        _watch(
          Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    const ExpressiveListHeader(text: 'Header'),
                    const ExpressiveListSubHeader(
                      text: 'Subheader',
                      iconData: Icons.star,
                    ),
                    const ExpressiveBodyText('Body text'),
                    const ExpressiveCaptionText('Caption text'),
                    ExpressiveAvatar.image(image: img),
                    const ExpressiveAvatar.monogram(initials: 'AB'),
                    ExpressiveTitleCard(
                      title: 'Gallery Card',
                      iconData: Icons.photo,
                      mediaImages: [img, img, img],
                      galleryLayout: ExpressiveCardGalleryLayout.mosaic,
                    ),
                    const ExpressiveCard(child: Text('Free Card')),
                    const ExpressiveShapeContainer(
                      shape: ExpressiveShapeType.cookie9,
                    ),
                  ],
                ),
              ),
              ExpressiveTimeText(time: DateTime(2026, 12, 5, 10, 9)),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Gallery Card'), findsOneWidget);
      expect(find.text('Free Card'), findsOneWidget);
    });

    testWidgets('Indicators, Slider, Stepper, SwipeToReveal render', (
      tester,
    ) async {
      var sliderVal = 0.4;
      var stepperVal = 50.0;
      await tester.pumpWidget(
        _watch(
          Stack(
            children: [
              const ExpressiveArcProgressIndicator.fullScreen(
                progress: 1.2,
                segments: 6,
                allowOverflow: true,
                animate: false,
              ),
              const ExpressiveLevelIndicator(value: 0.5, animate: false),
              const ExpressivePageIndicator(pageCount: 7, currentPage: 2),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ExpressiveLinearProgressIndicator(
                    progress: 0.6,
                    animate: false,
                  ),
                  ExpressiveSlider(
                    value: sliderVal,
                    segments: 5,
                    onChanged: (v) => sliderVal = v,
                  ),
                  ExpressiveSwipeToReveal(
                    primaryAction: ExpressiveSwipeToRevealAction(
                      icon: HugeIcons.strokeRoundedDelete02,
                      onPressed: () {},
                    ),
                    child: const ExpressiveButton(label: 'Swipe me'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Swipe me'), findsOneWidget);

      await tester.pumpWidget(
        _watch(
          ExpressiveStepper(
            value: stepperVal,
            onChanged: (v) => stepperVal = v,
            child: const Text('50%'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedAdd01));
      expect(stepperVal, 60.0);
    });

    testWidgets('Pickers, Dialog, Overlays, and MediaPlayer render', (
      tester,
    ) async {
      var confirmedTime = false;
      await tester.pumpWidget(
        _watch(
          ExpressiveTimePicker(onConfirm: (_, _, _) => confirmedTime = true),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedTick01));
      await tester.pumpAndSettle();
      expect(confirmedTime, isTrue);

      var confirmedTimer = false;
      await tester.pumpWidget(
        _watch(
          ExpressiveTimePicker.timer(
            onConfirm: (_, _, _) => confirmedTimer = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedTick01));
      await tester.pumpAndSettle();
      expect(confirmedTimer, isTrue);

      var confirmedDate = false;
      await tester.pumpWidget(
        _watch(ExpressiveDatePicker(onConfirm: (_) => confirmedDate = true)),
      );
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedArrowRight01));
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedArrowRight01));
      await tester.pumpAndSettle();
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedTick01));
      await tester.pumpAndSettle();
      expect(confirmedDate, isTrue);

      await tester.pumpWidget(
        _watch(
          ExpressiveAlertDialog(
            title: 'Confirm?',
            message: 'Proceed now',
            onConfirm: () {},
            onDismiss: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Confirm?'), findsOneWidget);

      await tester.pumpWidget(
        _watch(
          const ExpressiveConfirmationOverlay(
            text: 'Saved',
            autoDismissDuration: null,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _watch(
          ExpressiveMediaPlayer(
            title: 'Track 1',
            artist: 'Artist',
            isPlaying: true,
            progress: 0.5,
            onPlayPause: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Track 1'), findsOneWidget);
    });
  });
}
