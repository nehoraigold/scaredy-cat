import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/components/motion/reducible_animated_size.dart';
import 'package:scaredy_cat/ui/components/motion/sized_to_incoming_layout.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/navigation/routes/movie_route.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The now-playing bar while a movie is playing, paused or finished, and
/// nothing otherwise. The bar fades in rising and leaves by fading only.
class NowPlayingSlot extends StatelessWidget {
  const NowPlayingSlot({
    this.gapBelow = AppSpacing.dockGap,
    this.ownMovie,
    super.key,
  });

  /// See [NowPlayingBar.gapBelow].
  final double gapBelow;

  /// The movie whose own screen this is. It gets no bar here, because once it
  /// plays, its timer takes this screen over. Null on every other screen.
  final Movie? ownMovie;

  // The bar owns its margin, so the margin grows and collapses with it.
  @override
  Widget build(BuildContext context) => ReducibleAnimatedSize(
    duration: AppMotion.fade,
    alignment: Alignment.bottomCenter,
    clipBehavior: Clip.none,
    child: AnimatedSwitcher(
      duration: AppMotion.duration(context, AppMotion.fade),
      transitionBuilder: FadeRiseTransition.builder,
      layoutBuilder: SizedToIncomingLayout.bottom,
      child: _content(context),
    ),
  );

  // The selection is always the playing movie, because selecting another one
  // resets playback.
  Widget _content(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final movie = context.watch<MovieSelection>().value;
    final countdown = playback.countdown;
    final phase = PlaybackPhase.of(playback.status, countdown);
    if (movie == null ||
        identical(movie, ownMovie) ||
        phase == PlaybackPhase.notStarted) {
      return const SizedBox.shrink();
    }
    return NowPlayingBar(
      title: movie.title,
      phase: phase,
      countdown: countdown,
      scareFilter: playback.scareFilter,
      progress: playback.progress,
      onTap: () => MovieRoute.resume(context, movie),
      onTogglePlayback: phase == PlaybackPhase.finished
          ? null
          : playback.toggle,
      gapBelow: gapBelow,
    );
  }
}
