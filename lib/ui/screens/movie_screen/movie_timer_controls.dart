import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/components/skip_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/adjust_and_announce.dart';

/// The timer's pinned bottom block: play/pause between the arrows that move
/// the time back and forward by [skip]. Each tap gets the light tap haptic,
/// and moving the time also tells screen readers where it moved to.
class MovieTimerControls extends StatelessWidget {
  const MovieTimerControls(this.playback, {super.key});

  static const skip = Duration(seconds: 5);

  final PlaybackController playback;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _arrow(context, -skip, isEnabled: playback.canMoveBack),
      PlaybackControl(
        isPlaying: playback.isPlaying,
        onPressed: () => _confirm(context, playback.toggle),
      ),
      _arrow(context, skip, isEnabled: playback.canMoveForward),
    ],
  );

  Widget _arrow(
    BuildContext context,
    Duration offset, {
    required bool isEnabled,
  }) => Expanded(
    child: Center(
      child: SkipButton(
        offset: offset,
        onPressed: isEnabled
            ? () => _confirm(
                context,
                () => adjustAndAnnounce(context, playback, offset),
              )
            : null,
      ),
    ),
  );

  /// The one place a playback control pairs its action with the tap haptic.
  static void _confirm(BuildContext context, VoidCallback action) {
    context.read<TapFeedback>().confirmTap();
    action();
  }
}
