import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of the Wear OS media player with scalloped play/pause, album
/// artwork, rotary volume, and Ambient (AOD) mode.
class MediaPlayerShowcasePage extends StatefulWidget {
  const new({required this.artwork, super.key});

  final ImageProvider artwork;

  @override
  State<MediaPlayerShowcasePage> createState() =>
      _MediaPlayerShowcasePageState();
}

class _MediaPlayerShowcasePageState extends State<MediaPlayerShowcasePage> {
  bool _playing = true;
  bool _aod = false;
  bool _liked = false;
  double _volume = 0.55;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);

    return ExpressiveMediaPlayer(
      title: 'Starlight Run',
      artist: 'Wear Synth',
      appIcon: const HugeIcon(icon: HugeIcons.strokeRoundedFlash),
      isPlaying: _playing,
      progress: 0.78,
      volume: _volume,
      onVolumeChanged: (v) => setState(() => _volume = v),
      albumArtwork: widget.artwork,
      ambientMode: _aod,
      onPlayPause: () => setState(() => _playing = !_playing),
      onPrevious: () {},
      onNext: () {},
      footerActions: [
        ExpressiveCompactButton(
          selected: _liked,
          backgroundColor: _aod && _liked
              ? scheme.primary.withValues(alpha: 0.14)
              : null,
          borderSide: _aod && _liked
              ? BorderSide(color: scheme.primary, width: 1.5)
              : null,
          icon: AnimatedSwitcher(
            duration: ExpressiveMotion.fastDuration,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: ExpressiveSpringCurve(tokens.motion.fastSpatial),
              ),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: HugeIcon(
              key: ValueKey(_liked),
              icon: _liked
                  ? HugeIcons.strokeRoundedHeartCheck
                  : HugeIcons.strokeRoundedFavourite,
              color: _aod && _liked ? scheme.primary : null,
            ),
          ),
          variant: _aod
              ? ExpressiveVariant.outlined
              : (_liked ? ExpressiveVariant.filled : ExpressiveVariant.tonal),
          onPressed: () => setState(() => _liked = !_liked),
        ),
        ExpressiveCompactButton(
          label: _aod ? 'Wake' : 'AOD',
          variant: _aod ? ExpressiveVariant.outlined : ExpressiveVariant.tonal,
          onPressed: () => setState(() => _aod = !_aod),
        ),
      ],
    );
  }
}
