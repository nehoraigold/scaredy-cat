import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/application/playback/session_restorer.dart';
import 'package:scaredy_cat/ui/navigation/routes/movie_route.dart';

/// Opens the timer of the session restored at launch, if the Movies tab is on
/// screen and not being searched when the restore finishes. It never jumps
/// later. Draws nothing.
class RestoredTimerOpener extends StatefulWidget {
  const RestoredTimerOpener({super.key});

  @override
  State<RestoredTimerOpener> createState() => _RestoredTimerOpenerState();
}

class _RestoredTimerOpenerState extends State<RestoredTimerOpener> {
  late final SessionRestorer _restorer;

  // A listener, not a dependency: a push isn't allowed during a build, and
  // waiting for the next frame would flash the Movies list.
  @override
  void initState() {
    super.initState();
    _restorer = context.read<SessionRestorer>()..addListener(_open);
  }

  void _open() {
    final movie = _restorer.restoredMovie;
    if (movie == null || !_isBrowsingMovies()) return;
    MovieRoute.restore(context, movie);
  }

  bool _isBrowsingMovies() =>
      TickerMode.valuesOf(context).enabled &&
      !context.read<MovieSearch>().isOpen;

  @override
  void dispose() {
    _restorer.removeListener(_open);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
