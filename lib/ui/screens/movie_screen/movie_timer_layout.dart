import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/end_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/session_exit.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_header.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// `MovieScreen` once the timer has started: the header and the bottom block
/// are pinned, in thumb reach at any text size, and the ring fills the space
/// between them.
class MovieTimerLayout extends StatelessWidget {
  const MovieTimerLayout(
    this.title,
    this.playback, {
    required this.visibility,
    super.key,
  });

  final String title;
  final PlaybackController playback;
  final TimerVisibility visibility;

  static const backToMoviesLabel = 'Back to movies';

  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.headerTop,
    AppSpacing.screenEdge,
    AppSpacing.timerBottom,
  );

  // The constraints give the height inside the safe areas. MediaQuery can't:
  // the SafeArea above has already removed the insets from it.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final isShort = constraints.maxHeight < AppTimerLayout.shortHeight;
      return _content(
        context,
        titleMaxLines: isShort || _isLargeText(context) ? 1 : 2,
      );
    },
  );

  Widget _content(BuildContext context, {required int titleMaxLines}) =>
      Padding(
        padding: _padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TimerHeader(
              title: title,
              maxLines: titleMaxLines,
              onEndMovie: _onEndMovie(context),
            ),
            Expanded(child: MovieTimerDial(playback, visibility: visibility)),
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
        onPressed: () => SessionExit.leave(context),
      );
    }
    return MovieTimerControls(playback);
  }

  /// End movie while playing or paused. A finished movie ends with "Back to
  /// movies" instead, so the menu leaves together with the bottom block.
  VoidCallback? _onEndMovie(BuildContext context) {
    if (playback.status == PlaybackStatus.finished) return null;
    return () => unawaited(_endMovie(context));
  }

  // Asks first, since ending can't be undone; the timer keeps running behind
  // the sheet.
  Future<void> _endMovie(BuildContext context) async {
    if (ModalRoute.isCurrentOf(context) != true) return;
    final confirmed = await EndMovieSheet.show(context, title: title);
    if (!confirmed || !context.mounted) return;
    SessionExit.leave(context);
  }
}
