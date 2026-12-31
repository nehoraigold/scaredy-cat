import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/session_ownership.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/domain/spoilers/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_names.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_screen_frame.dart';
import 'package:scaredy_cat/ui/navigation/routes/ready_route.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/leave_on_session_end.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';

class MovieScreen extends StatelessWidget {
  final Movie movie;

  const MovieScreen(this.movie, {super.key});

  static const watchLabel = MovieIdleLayout.watchLabel;
  static const watchHint = MovieIdleLayout.watchHint;
  static const jumpScaresHeading = MovieIdleLayout.jumpScaresHeading;

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final playing = context.watch<MovieSelection>().value;
    final ownership = SessionOwnership.of(
      movie,
      selected: playing,
      status: playback.status,
    );
    final visibility = context.watch<ScareVisibility>();
    if (ownership == SessionOwnership.own) {
      return _timer(playback, visibility.timer);
    }
    return NowPlayingScreenFrame.scrollAwareFade(
      builder: (_) => MovieIdleLayout(
        movie,
        contentLabels: ContentLabelNames.of(movie.contentLabels),
        visibility: visibility.moviePage,
        onWatch: () => unawaited(_watch(context, ownership, playing)),
      ),
    );
  }

  Widget _timer(PlaybackController playback, TimerVisibility visibility) {
    final layout = MovieTimerLayout(
      movie.title,
      playback,
      visibility: visibility,
    );
    return LeaveOnSessionEnd(
      movie: movie,
      child: Scaffold(
        body: ScreenBackground(
          gradient: AppGradients.timerBackground,
          child: SafeArea(child: layout),
        ),
      ),
    );
  }

  // Browsing never touches playback, so replacing a session that is still
  // running needs the viewer's say-so first.
  Future<void> _watch(
    BuildContext context,
    SessionOwnership ownership,
    Movie? playing,
  ) async {
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<TapFeedback>().confirmTap();
    if (ownership == SessionOwnership.taken && playing != null) {
      final confirmed = await SwitchMovieSheet.show(
        context,
        playingTitle: playing.title,
      );
      if (!confirmed || !context.mounted) return;
    }
    ReadyRoute.open(context, movie);
  }
}
