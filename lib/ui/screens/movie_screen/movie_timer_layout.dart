import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/ui/components/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// `MovieScreen` once the timer has started: the header and the bottom block
/// are pinned, in thumb reach at any text size, and the ring fills the space
/// between them.
class MovieTimerLayout extends StatelessWidget {
  const MovieTimerLayout(this.title, this.playback, {super.key});

  final String title;
  final PlaybackController playback;

  static const backToMoviesLabel = 'Back to movies';

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.headerTop,
    AppSpacing.screenEdge,
    AppSpacing.timerBottom,
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: _padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: title, maxLines: _isLargeText(context) ? 1 : 2),
        Expanded(child: MovieTimerDial(playback)),
        FadeSwitcher(child: _bottomBlock(context)),
      ],
    ),
  );

  static bool _isLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) >= AppTypography.largeTextScale;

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
