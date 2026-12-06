import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Media Controls', () {
    testWidgets(
      'ExpressiveMediaPlayer handles play/pause, AOD, loading & rotary volume',
      (tester) async {
        final original = ExpressiveWearOsPlatform.instance;
        final fake = FakeRotaryPlatform();
        ExpressiveWearOsPlatform.instance = fake;
        addTearDown(() async {
          ExpressiveWearOsPlatform.instance = original;
          await fake.dispose();
        });

        var playing = true;
        var aod = false;
        var vol = 0.5;
        final artwork = MemoryImage(kTestPngBytes);

        await tester.pumpWidget(
          wrapWatchApp(
            StatefulBuilder(
              builder: (context, setState) => ExpressiveMediaPlayer(
                title: 'Track',
                artist: 'Artist',
                appIconData: Icons.music_note,
                isPlaying: playing,
                progress: 0.75,
                volume: vol,
                ambientMode: aod,
                albumArtwork: artwork,
                onVolumeChanged: (v) => setState(() => vol = v),
                onPlayPause: () => setState(() => playing = !playing),
                onPrevious: () {},
                onNext: () {},
                footerActions: [
                  ExpressiveCompactButton(
                    label: 'AOD',
                    onPressed: () => setState(() => aod = !aod),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Track'), findsOneWidget);
        expect(findHugeIcon(HugeIcons.strokeRoundedPause), findsOneWidget);

        // Rotary adjusts volume upward (+delta).
        fake.controller.add(30);
        await tester.pump();
        expect(vol, closeTo(0.58, 0.01));

        // Tap Play/Pause -> morphs to circle + play icon.
        await tester.tap(find.byType(ExpressiveMediaPlayButton));
        await tester.pumpAndSettle();
        expect(findHugeIcon(HugeIcons.strokeRoundedPlay), findsOneWidget);

        // Toggle AOD mode.
        await tester.tap(find.text('AOD'));
        await tester.pumpAndSettle();
        expect(aod, isTrue);

        // Loading header placeholder.
        await tester.pumpWidget(
          wrapWatchApp(
            const ExpressiveMediaHeader(title: 'Hidden', loading: true),
          ),
        );
        expect(find.byType(ExpressivePlaceholder), findsNWidgets(2));

        // Progress 0, 1, _ScallopMorphBorder overrides, & rotary limit haptic.
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveMediaPlayer(
              title: 'Max',
              isPlaying: false,
              progress: 0,
              volume: 1,
              onVolumeChanged: (_) {},
              onPlayPause: () {},
            ),
          ),
        );
        fake.controller.add(30);
        await tester.pump();

        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveMediaPlayButton(
              isPlaying: true,
              progress: 1,
              onPressed: () {},
            ),
          ),
        );
        await tester.pump();

        final mat = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(ExpressiveMediaPlayButton),
                matching: find.byType(Material),
              )
              .first,
        );
        final border = mat.shape! as OutlinedBorder;
        expect(border.copyWith(), isNotNull);
        expect(border.copyWith(side: const BorderSide(width: 2)), isNotNull);
        expect(border.dimensions, isNotNull);
        expect(
          border.getInnerPath(const Rect.fromLTWH(0, 0, 40, 40)),
          isNotNull,
        );
        expect(border.scale(1.5), isNotNull);
        expect(border.hashCode, isNonZero);
      },
    );
  });
}
