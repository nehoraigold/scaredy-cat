import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/application/session_ownership.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/domain/scare_visibility_policy.dart';
import 'package:scaredy_cat/ui/components/movie_details.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/scare_summary.dart';
import 'package:scaredy_cat/ui/components/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/formatting/movie_detail_lines.dart';
import 'package:scaredy_cat/ui/navigation/now_playing_slot.dart';
import 'package:scaredy_cat/ui/navigation/ready_route.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_scare_list.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_title_row.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

class MovieScreen extends StatelessWidget {
  final Movie movie;

  const MovieScreen(this.movie, {super.key});

  static const watchLabel = 'Watch Movie';
  static const watchHint =
      'Tap when the movie itself begins, after trailers and ads.';

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final playing = context.watch<MovieSelection>().value;
    final ownership = SessionOwnership.of(
      movie,
      selected: playing,
      status: playback.status,
    );
    final policy = context.watch<ScareVisibilitySettings>().policy;
    if (ownership == SessionOwnership.own) {
      return Scaffold(
        body: SafeArea(
          child: MovieTimerLayout(
            movie.title,
            playback,
            visibility: policy.playback,
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: _idleLayout(
          context,
          policy,
          onWatch: () => unawaited(_watch(context, ownership, playing)),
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

  Widget _idleLayout(
    BuildContext context,
    ScareVisibilityPolicy policy, {
    required VoidCallback onWatch,
  }) {
    final details = MovieDetailLines.of(movie);
    final blocks = <Widget>[
      MovieTitleRow(movie.title),
      if (details.isNotEmpty) MovieDetails(details),
      ..._idleBlocks(context, policy.prep, onWatch),
      if (policy.prep.futureTimestamps)
        MovieScareList(
          jumpScares: JumpScareSchedule(movie.jumpScares).inTimeOrder,
          visibility: policy.prep,
          initiallyExpanded: policy.prepListStartsExpanded,
        ),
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

  List<Widget> _idleBlocks(
    BuildContext context,
    ScareVisibility visibility,
    VoidCallback onWatch,
  ) {
    final tally = JumpScareTally(movie.jumpScares);
    return [
      if (visibility.count && !tally.isEmpty) ScareSummary(tally),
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
