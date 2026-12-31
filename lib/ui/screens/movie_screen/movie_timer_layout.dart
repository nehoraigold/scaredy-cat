import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/spoilers/timer_visibility.dart';
import 'package:scaredy_cat/ui/components/end_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/primary_action_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/session_exit.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_header.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_hold_guard.dart';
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

  static const _padding = EdgeInsets.only(
    top: AppSpacing.headerTop,
    bottom: AppSpacing.timerBottom,
  );

  // The constraints give the height inside the safe areas. MediaQuery can't:
  // the SafeArea above has already removed the insets from it.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _content(
      context,
      isShort: constraints.maxHeight < AppTimerLayout.shortHeight,
      isCompact: constraints.maxHeight < AppTimerLayout.oneRowHeight,
    ),
  );

  Widget _content(
    BuildContext context, {
    required bool isShort,
    required bool isCompact,
  }) => TimerHoldGuard(
    child: Padding(
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: MovieTimerDial.sides,
            child: _header(context, isShort: isShort),
          ),
          Expanded(
            child: MovieTimerDial(
              playback,
              visibility: visibility,
              isCompact: isCompact,
            ),
          ),
          Padding(
            padding: MovieTimerDial.sides,
            child: FadeSwitcher(
              child: _bottomBlock(context, isCompact: isCompact),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context, {required bool isShort}) => TimerHeader(
    title: title,
    maxLines: isShort || _isLargeText(context) ? 1 : 2,
    maxTextScale: isShort
        ? AppTimerLayout.shortTitleMaxTextScale
        : double.infinity,
    onEndMovie: _onEndMovie(context),
  );

  static bool _isLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) >= AppTypography.largeTextScale;

  /// "Back to movies" once the movie is over, otherwise the adjust row and
  /// the play/pause control.
  Widget _bottomBlock(BuildContext context, {required bool isCompact}) {
    if (playback.status == PlaybackStatus.finished) {
      return PrimaryActionButton(
        label: backToMoviesLabel,
        onPressed: () => SessionExit.leave(context),
      );
    }
    return MovieTimerControls(playback, isCompact: isCompact);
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
