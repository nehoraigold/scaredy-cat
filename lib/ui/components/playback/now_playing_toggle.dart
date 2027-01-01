import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_progress_ring.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_now_playing_layout.dart';

/// The now-playing bar's progress ring as a play/pause button: a 48 dp tap
/// box centered on the ring, with the glyph inside it. It draws what
/// [isPlaying] says and keeps no state of its own.
class NowPlayingToggle extends StatelessWidget {
  const NowPlayingToggle({
    required this.progress,
    required this.isPlaying,
    required this.onPressed,
    super.key,
  });

  static const resumeLabel = 'Resume movie';

  /// See [NowPlayingProgressRing.progress].
  final double progress;
  final bool isPlaying;

  /// Null once the movie has finished: a bare ring, with no glyph, no tap and
  /// no semantics node, so the bar's own tap covers it.
  final VoidCallback? onPressed;

  // The box keeps its size without a button, so finishing shifts nothing.
  @override
  Widget build(BuildContext context) {
    final onPressed = this.onPressed;
    return SizedBox.square(
      dimension: AppNowPlayingLayout.nowPlayingToggle,
      child: onPressed == null
          ? Center(child: NowPlayingProgressRing(progress: progress))
          : _button(context, onPressed),
    );
  }

  Widget _button(BuildContext context, VoidCallback onPressed) => Semantics(
    container: true,
    button: true,
    label: isPlaying ? PlaybackControl.pauseLabel : resumeLabel,
    onTap: onPressed,
    excludeSemantics: true,
    // Silent: mid-movie, a vibration would feel like a false scare.
    child: SilentTapTarget(
      onTap: onPressed,
      excludeFromSemantics: true,
      builder: (context, isPressed) => Stack(
        alignment: Alignment.center,
        children: [
          _pressedDisc(context, isPressed),
          NowPlayingProgressRing(progress: progress),
          _glyph(context),
        ],
      ),
    ),
  );

  static Widget _pressedDisc(BuildContext context, bool isPressed) =>
      PressedFill(
        isPressed: isPressed,
        color: AppLook.of(context).glass.ringTrack,
        shape: BoxShape.circle,
        child: const SizedBox.square(
          dimension: AppNowPlayingLayout.nowPlayingRing,
        ),
      );

  // Keyed by the glyph, so play ⇄ pause cross-fades while the semantics
  // label switches at once.
  Widget _glyph(BuildContext context) {
    final glyph = isPlaying ? AppGlyph.pause : AppGlyph.play;
    return FadeSwitcher(
      child: GlyphIcon(
        glyph,
        key: ValueKey(glyph),
        color: Theme.of(context).colorScheme.onSurface,
        size: const Size.square(AppNowPlayingLayout.nowPlayingToggleIcon),
      ),
    );
  }
}
