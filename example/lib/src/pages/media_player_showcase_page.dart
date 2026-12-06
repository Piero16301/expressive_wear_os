import 'package:expressive_wear_os/expressive_wear_os.dart';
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
    return ExpressiveMediaPlayer(
      title: 'Starlight Run',
      artist: 'Wear Synth',
      appIconData: Icons.bolt,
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
          iconData: _liked ? Icons.favorite : Icons.favorite_border,
          variant: _aod ? ExpressiveVariant.outlined : ExpressiveVariant.tonal,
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
