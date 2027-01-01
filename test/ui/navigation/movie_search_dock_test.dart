import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';

void main() {
  testWidgets('AC-20: search opens while the list is loading', (tester) async {
    await tester.pumpWidget(AppHarness(SampleMovies.two).build());
    expect(find.textContaining(MovieListLoadingView.message), findsOneWidget);

    await searchMovies(tester, 'haunt');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(shownTitles(tester), [SampleMovies.haunting.title]);
  });

  testWidgets('AC-20: search opens on a failed list and filters once it '
      'loads', (tester) async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());
    await AppHarness.reading(reader).pump(tester);
    expect(find.byType(MovieLoadErrorView), findsOneWidget);

    await searchMovies(tester, 'quiet');
    expect(tester.takeException(), isNull);
    expect(find.text(MoviesScreen.emptyTitle), findsNothing);

    reader.returnNext(SampleMovies.two);
    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    await tester.pumpAndSettle();

    expect(shownTitles(tester), [SampleMovies.quietFilm.title]);
  });
}
