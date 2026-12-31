import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notices.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/composition_root/movie_results_providers.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/fake_saved_movie_list_reader.dart';
import '../../fakes/nothing_to_restore.dart';
import '../../fakes/recording_refresh_failure_reporter.dart';
import '../../fakes/sample_movies.dart';

/// A movie list whose state the test sets, for changes the real
/// controller doesn't make yet, such as a refresh.
class _ScriptedMovieList extends MovieListController {
  _ScriptedMovieList(this._shown)
    : super(
        FakeMovieReader.returning([]),
        saved: FakeSavedMovieListReader(),
        failures: RecordingRefreshFailureReporter(),
        canRefresh: false,
      );

  MovieListState _shown;

  @override
  MovieListState get state => _shown;

  void show(MovieListState state) {
    _shown = state;
    notifyListeners();
  }
}

void main() {
  testWidgets('AC-27: a new list on the loaded view updates in place, with '
      'no fade', (tester) async {
    final movieList = _ScriptedMovieList(
      MovieListLoaded([SampleMovies.haunting]),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MovieSelection()),
          ChangeNotifierProvider(create: (_) => MovieSearch()),
          ChangeNotifierProvider(create: (_) => MovieRefreshNotices()),
          ChangeNotifierProvider(create: (_) => nothingToRestore()),
          Provider<ScareVisibility>.value(value: ScareVisibility.everything),
          ChangeNotifierProvider<MovieListController>.value(value: movieList),
          ...MovieResultsProviders.build(),
        ],
        child: const MaterialApp(home: Scaffold(body: MainScreen())),
      ),
    );

    await tester.pumpAndSettle();

    movieList.show(MovieListLoaded(SampleMovies.two));
    await tester.pump();

    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
