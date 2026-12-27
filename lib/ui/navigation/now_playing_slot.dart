import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/navigation/movie_route.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The now-playing bar while a movie is playing, paused or finished, and
/// nothing otherwise, fading between the two.
class NowPlayingSlot extends StatelessWidget {
  const NowPlayingSlot({this.gapBelow = AppSpacing.dockGap, super.key});

  /// See [NowPlayingBar.gapBelow].
  final double gapBelow;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.fade,
    child: _content(context),
  );

  // The selection is always the playing movie, because selecting another one
  // resets playback.
  Widget _content(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final movie = context.watch<MovieSelection>().value;
    final countdown = playback.countdown;
    final phase = PlaybackPhase.of(playback.status, countdown);
    if (movie == null || phase == PlaybackPhase.notStarted) {
      return const SizedBox.shrink();
    }
    return NowPlayingBar(
      title: movie.title,
      phase: phase,
      countdown: countdown,
      progress: playback.progress,
      onTap: () => MovieRoute.resume(context, movie),
      gapBelow: gapBelow,
    );
  }
}
