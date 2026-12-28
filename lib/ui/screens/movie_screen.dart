import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/session_ownership.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/tap_feedback.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/components/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/navigation/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/navigation/now_playing_slot.dart';
import 'package:scaredy_cat/ui/navigation/ready_route.dart';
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
    if (ownership == SessionOwnership.own) {
      return LeaveOnSessionEnd(
        movie: movie,
        child: Scaffold(
          body: ScreenBackground(
            gradient: AppGradients.timerBackground,
            child: SafeArea(child: MovieTimerLayout(movie.title, playback)),
          ),
        ),
      );
    }
    return Scaffold(
      extendBody: true,
      body: ScreenBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            MovieIdleLayout(
              movie,
              onWatch: () => unawaited(_watch(context, ownership, playing)),
            ),
            const BottomFade(),
          ],
        ),
      ),
      // Movie has no tab bar, so the now-playing bar sits where it would.
      bottomNavigationBar: const FloatingBottomBar(
        child: NowPlayingSlot(gapBelow: NowPlayingBar.noGap),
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
