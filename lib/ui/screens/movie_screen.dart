import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/session_ownership.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/movie_details.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/scare_summary.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/components/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/formatting/movie_detail_lines.dart';
import 'package:scaredy_cat/ui/navigation/now_playing_slot.dart';
import 'package:scaredy_cat/ui/navigation/ready_route.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_title_row.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

class MovieScreen extends StatelessWidget {
  final Movie movie;

  const MovieScreen(this.movie, {super.key});

  static const watchLabel = 'Watch Movie';
  static const watchHint =
      'Tap when the movie itself begins, after trailers and ads.';
  static const jumpScaresHeading = 'Jump scares';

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
      return Scaffold(
        body: ScreenBackground(
          gradient: AppGradients.timerBackground,
          child: SafeArea(child: MovieTimerLayout(movie.title, playback)),
        ),
      );
    }
    return Scaffold(
      body: ScreenBackground(
        child: SafeArea(
          child: _idleLayout(
            context,
            onWatch: () => unawaited(_watch(context, ownership, playing)),
          ),
        ),
      ),
      bottomNavigationBar: const SafeArea(top: false, child: NowPlayingSlot()),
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
    if (ownership == SessionOwnership.taken && playing != null) {
      final confirmed = await SwitchMovieSheet.show(
        context,
        playingTitle: playing.title,
      );
      if (!confirmed || !context.mounted) return;
    }
    ReadyRoute.open(context, movie);
  }

  Widget _idleLayout(BuildContext context, {required VoidCallback onWatch}) {
    final jumpScares = JumpScareSchedule(movie.jumpScares).inTimeOrder;
    final details = MovieDetailLines.of(movie);
    final blocks = <Widget>[
      MovieTitleRow(movie.title),
      if (details.isNotEmpty) MovieDetails(details),
      ..._idleBlocks(context, onWatch),
      if (jumpScares.isNotEmpty) const SectionHeading(jumpScaresHeading),
      for (final jumpScare in jumpScares) JumpScareTile(jumpScare),
    ];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: ListView.separated(
        itemCount: blocks.length,
        itemBuilder: (_, index) => blocks[index],
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.stackGap),
      ),
    );
  }

  List<Widget> _idleBlocks(BuildContext context, VoidCallback onWatch) {
    final tally = JumpScareTally(movie.jumpScares);
    return [
      if (!tally.isEmpty) ScareSummary(tally),
      PrimaryActionButton(
        label: watchLabel,
        icon: Icons.play_arrow_rounded,
        onPressed: onWatch,
      ),
      Text(
        watchHint,
        textAlign: TextAlign.center,
        style: AppTypography.muted(Theme.of(context)),
      ),
    ];
  }
}
