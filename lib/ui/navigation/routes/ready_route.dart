import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/warnings/background_warning_check.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/navigation/routes/start_background_warning_check.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

/// The page between a movie and its timer, pushed over the Movie screen.
///
/// Each visit gets its own [BackgroundWarningCheck], disposed with the
/// route, so a permission changed in the phone settings shows on the next
/// visit.
class ReadyRoute extends ScreenSlideRoute<void> {
  ReadyRoute._(Movie movie)
    : super(
        builder: (_) => ChangeNotifierProvider(
          create: startBackgroundWarningCheck,
          child: ReadyScreen(movie),
        ),
      );

  /// Selects [movie] for playback and pushes its Ready screen, unless this
  /// context's route is no longer on top. Selecting a different movie ends
  /// the current session, so callers ask first while another movie plays.
  static void open(BuildContext context, Movie movie) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<MovieSelection>().select(movie);
    Navigator.of(context).push(ReadyRoute._(movie));
  }
}
