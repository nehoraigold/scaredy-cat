import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/ui/components/playback_progress.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// `MovieScreen` once the timer has started. The bottom block is pinned, in
/// thumb reach at any text size; only the content above scrolls.
class MovieTimerLayout extends StatelessWidget {
  const MovieTimerLayout(this.title, this.playback, {super.key});

  final String title;
  final PlaybackController playback;

  static const backToMoviesLabel = 'Back to movies';

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.screenEdge),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _topBlock()),
        _bottomBlock(context),
      ],
    ),
  );

  // A minimum height instead of SliverFillRemaining, which measures intrinsic
  // heights that a LayoutBuilder can't report.
  Widget _topBlock() => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: _topContent(_isLargeText(context)),
      ),
    ),
  );

  // spaceBetween over an empty last child keeps the timer centered between
  // the title and the controls, where it sat before they were pinned; the
  // symmetric padding adds the md gap above the controls without moving it.
  // At large text the top gap goes, so the block fits a phone.
  Widget _topContent(bool isLargeText) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ScreenHeader(title: title, maxLines: isLargeText ? 1 : 2),
      Padding(
        padding: EdgeInsets.only(
          top: isLargeText ? 0 : AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        child: _timer(),
      ),
      const SizedBox.shrink(),
    ],
  );

  static bool _isLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) >= AppTypography.largeTextScale;

  Widget _timer() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ScareCountdownHero(
        phase: PlaybackPhase.of(playback.status, playback.countdown),
        countdown: playback.countdown,
      ),
      const SizedBox(height: AppSpacing.xl),
      PlaybackProgress(progress: playback.progress, elapsed: playback.elapsed),
    ],
  );

  /// "Back to movies" once the movie is over, otherwise the adjust row and
  /// the play/pause control.
  Widget _bottomBlock(BuildContext context) {
    if (playback.status == PlaybackStatus.finished) {
      return PrimaryActionButton(
        label: backToMoviesLabel,
        onPressed: () => _backToMovies(context),
      );
    }
    return MovieTimerControls(playback);
  }

  // Once this route has popped, a second tap in the same frame would
  // otherwise pop the app shell too. The session is cleared only after the
  // exit transition, so the screen doesn't flip to its idle layout while it
  // slides out, and the now-playing bar hides on the list.
  void _backToMovies(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    Navigator.of(context).pop();
    unawaited(route.completed.then((_) => playback.dismissFinished()));
  }
}
