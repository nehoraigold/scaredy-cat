import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/adjust_and_announce.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The timer's pinned bottom block: the adjust row above the play/pause
/// control. Each tap gets the light tap haptic, and moving the time also
/// tells screen readers where it moved to.
class MovieTimerControls extends StatelessWidget {
  const MovieTimerControls(this.playback, {required this.isCompact, super.key});

  final PlaybackController playback;

  /// Whether the screen is short, so the adjust row keeps to one line.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final feedback = context.read<TapFeedback>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdjustTimeRow(
          canMoveBack: playback.canMoveBack,
          canMoveForward: playback.canMoveForward,
          onAdjust: (offset) => _confirm(
            feedback,
            () => adjustAndAnnounce(context, playback, offset),
          ),
          isCompact: isCompact,
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: PlaybackControl(
            isPlaying: playback.isPlaying,
            onPressed: () => _confirm(feedback, playback.toggle),
          ),
        ),
      ],
    );
  }

  /// The one place a playback control pairs its action with the tap haptic.
  static void _confirm(TapFeedback feedback, VoidCallback action) {
    feedback.confirmTap();
    action();
  }
}
