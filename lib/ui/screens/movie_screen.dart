import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/session_ownership.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/spoilers/movie_page_visibility.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/domain/spoilers/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_names.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_screen_frame.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/leave_on_session_end.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/session_start.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_handover.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

class MovieScreen extends StatelessWidget {
  final Movie movie;

  const MovieScreen(this.movie, {super.key});

  static const watchLabel = MovieIdleLayout.watchLabel;
  static const watchHint = MovieIdleLayout.watchHint;
  static const jumpScaresHeading = MovieIdleLayout.jumpScaresHeading;

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final ownership = SessionOwnership.of(
      movie,
      selected: context.watch<MovieSelection>().value,
      status: playback.status,
    );
    final visibility = context.watch<ScareVisibility>();
    final showsTimer = ownership == SessionOwnership.own;
    return TimerHandover(
      showsTimer: showsTimer,
      child: showsTimer
          ? _timer(context, playback, visibility.timer)
          : _page(context, visibility.moviePage),
    );
  }

  Widget _page(BuildContext context, MoviePageVisibility visibility) =>
      NowPlayingScreenFrame(
        ownMovie: movie,
        builder: (_) => MovieIdleLayout(
          movie,
          contentLabels: ContentLabelNames.of(movie.contentLabels),
          visibility: visibility,
          onWatch: () => unawaited(SessionStart.watch(context, movie)),
        ),
      );

  Widget _timer(
    BuildContext context,
    PlaybackController playback,
    TimerVisibility visibility,
  ) {
    final layout = MovieTimerLayout(
      movie.title,
      playback,
      visibility: visibility,
    );
    return LeaveOnSessionEnd(
      movie: movie,
      child: Scaffold(
        body: ScreenBackground(
          gradient: AppLook.of(context).gradients.timerBackground,
          child: SafeArea(child: layout),
        ),
      ),
    );
  }
}
