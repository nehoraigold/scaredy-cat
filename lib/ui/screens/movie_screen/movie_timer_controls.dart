import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/adjust_and_announce.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/beside_playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/skip_amount_of.dart';

/// The timer's pinned bottom block: play/pause between the arrows that move
/// the time back and forward, each by its own saved amount. Each tap gets the
/// light tap haptic, and moving the time also tells screen readers where it
/// moved to.
class MovieTimerControls extends StatelessWidget {
  const MovieTimerControls(
    this.playback, {
    required this.onChangeSkip,
    super.key,
  });

  final PlaybackController playback;

  /// Called when an arrow is held. What it returns follows the finger.
  final HoldSlide? Function(SkipDirection) onChangeSkip;

  @override
  Widget build(BuildContext context) => BesidePlaybackControl(
    back: _arrow(context, SkipDirection.back, isEnabled: playback.canMoveBack),
    middle: PlaybackControl(
      isPlaying: playback.isPlaying,
      onPressed: () => _confirm(context, playback.toggle),
    ),
    forward: _arrow(
      context,
      SkipDirection.forward,
      isEnabled: playback.canMoveForward,
    ),
  );

  Widget _arrow(
    BuildContext context,
    SkipDirection direction, {
    required bool isEnabled,
  }) {
    final amount = watchSkipAmount(context, direction).amount;
    final offset = direction.offsetOf(amount);
    return SkipButton(
      offset: offset,
      onPressed: isEnabled
          ? () => _confirm(
              context,
              () => adjustAndAnnounce(context, playback, offset),
            )
          : null,
      onHold: () => onChangeSkip(direction),
    );
  }

  /// The one place a playback control pairs its tap with the tap haptic.
  static void _confirm(BuildContext context, VoidCallback action) {
    context.read<TapFeedback>().confirmTap();
    action();
  }
}
