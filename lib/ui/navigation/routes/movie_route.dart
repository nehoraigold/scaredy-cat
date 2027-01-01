import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/navigation/routes/screen_slide_route.dart';
import 'package:scaredy_cat/ui/navigation/routes/start_background_warning_check.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

/// The page that shows one movie, pushed over the app shell. Opening it
/// never changes playback: only Watch Movie does.
///
/// Each visit gets its own background warning check, disposed with the route.
/// It's created only once the page builds its warning cards, so opening a
/// timer never reads the permission.
class MovieRoute extends ScreenSlideRoute<void> {
  MovieRoute._(Movie movie, {super.cutsIn})
    : super(
        builder: (_) => ChangeNotifierProvider(
          create: startBackgroundWarningCheck,
          child: MovieScreen(movie),
        ),
      );

  /// Pushes [movie]'s screen, unless this context's route is no longer on
  /// top.
  static void open(BuildContext context, Movie movie) {
    if (!_isOnTop(context)) return;
    Navigator.of(context).push(MovieRoute._(movie));
  }

  /// Shows the screen of [movie], the one already playing. From another
  /// movie's screen it replaces that screen, so the stack doesn't grow.
  static void resume(BuildContext context, Movie movie) {
    if (!_isOnTop(context)) return;
    final navigator = Navigator.of(context);
    if (ModalRoute.of(context) is MovieRoute) {
      navigator.pushReplacement(MovieRoute._(movie));
    } else {
      navigator.push(MovieRoute._(movie));
    }
  }

  /// Cuts to the timer of [movie], whose session continues from an earlier
  /// run of the app, unless this context's route is no longer on top.
  static void restore(BuildContext context, Movie movie) {
    if (!_isOnTop(context)) return;
    Navigator.of(context).push(MovieRoute._(movie, cutsIn: true));
  }

  // A second tap in the same frame would otherwise push a second route.
  static bool _isOnTop(BuildContext context) =>
      ModalRoute.isCurrentOf(context) == true;
}
