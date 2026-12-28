import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/ui/components/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/navigation/movie_route.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The now-playing bar while a movie is playing, paused or finished, and
/// nothing otherwise. The bar fades in rising and leaves by fading only.
class NowPlayingSlot extends StatelessWidget {
  const NowPlayingSlot({this.gapBelow = AppSpacing.dockGap, super.key});

  /// See [NowPlayingBar.gapBelow].
  final double gapBelow;

  @override
  Widget build(BuildContext context) => _resizing(
    context,
    AnimatedSwitcher(
      duration: AppMotion.duration(context, AppMotion.fade),
      transitionBuilder: FadeRiseTransition.builder,
      layoutBuilder: _sizedToIncoming,
      child: _content(context),
    ),
  );

  // The bar owns its margin, so the margin grows and collapses with it.
  // AnimatedSize asserts with a zero duration, so reduced motion skips it.
  static Widget _resizing(BuildContext context, Widget child) {
    if (AppMotion.isReduced(context)) return child;
    return AnimatedSize(
      duration: AppMotion.fade,
      curve: AppMotion.standard,
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      child: child,
    );
  }

  // Outgoing bars are positioned, so the slot's height follows the incoming
  // child at once and AnimatedSize carries it; the full width keeps a leaving
  // bar wide when nothing replaces it.
  static Widget _sizedToIncoming(Widget? current, List<Widget> previous) =>
      SizedBox(
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            for (final child in previous)
              // Pinned to the sides and bottom, at its own height.
              Positioned.fill(top: null, child: child),
            ?current,
          ],
        ),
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
      onTogglePlayback: phase == PlaybackPhase.finished
          ? null
          : playback.toggle,
      gapBelow: gapBelow,
    );
  }
}
