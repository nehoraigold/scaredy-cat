import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/session_ownership.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/screen_parts/announce_if_current.dart';

/// Starts a movie's timer from its own screen: everything a tap on Watch
/// Movie does.
abstract final class SessionStart {
  /// Said by screen readers, because no new screen opens to tell them.
  static const announcement = 'Timer started';

  // The session is read at the tap, not taken from the last build, so a
  // second tap in the same frame finds the movie already started.
  static Future<void> watch(BuildContext context, Movie movie) async {
    if (ModalRoute.isCurrentOf(context) != true) return;
    final playing = context.read<MovieSelection>().value;
    final ownership = SessionOwnership.of(
      movie,
      selected: playing,
      status: context.read<PlaybackController>().status,
    );
    if (ownership == SessionOwnership.own) return;
    context.read<TapFeedback>().confirmTap();
    if (ownership == SessionOwnership.taken && playing != null) {
      final confirmed = await SwitchMovieSheet.show(
        context,
        playingTitle: playing.title,
      );
      if (!confirmed || !context.mounted) return;
    }
    _start(context, movie);
  }

  // Checks the route again, because the viewer may have left while the
  // switch sheet was open.
  static void _start(BuildContext context, Movie movie) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<MovieSelection>().select(movie);
    context.read<PlaybackController>().start();
    announceIfCurrent(context, announcement);
  }
}
