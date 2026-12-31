import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import '../../fakes/sample_movies.dart';
import '../../fakes/sequenced_movie_reader.dart';
import '../loading_dots_finders.dart';
import '../main_screen_harness.dart';

const _step = AppMotion.dotStep;

void main() {
  testWidgets('#326 AC-12: a network failure shows "Can\'t reach the '
      'server"', (tester) async {
    await tester.pumpWidget(
      MainScreenHarness(FakeMovieReader.failing(const MovieNetworkFailure())),
    );
    await tester.pumpAndSettle();

    expect(find.text("Can't reach the server"), findsOneWidget);
  });

  testWidgets('#326 AC-30: Try again goes back to loading with the dots '
      'starting over at three', (tester) async {
    await tester.pumpWidget(
      MainScreenHarness(
        SequencedMovieReader([
          FakeMovieReader.failing(const MovieNetworkFailure()),
          PendingMovieReader(),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    await tester.pump();

    expect(find.byType(MovieListLoadingView), findsOneWidget);
    expect(visibleDots(tester), 3);
    await tester.pump(_step);
    expect(visibleDots(tester), 0);
  });

  testWidgets('#326 AC-31: the loading → list cross-fade still runs while '
      'the dots tick', (tester) async {
    final reader = PendingMovieReader();
    await tester.pumpWidget(MainScreenHarness(reader));
    await tester.pump(_step * 2);
    expect(visibleDots(tester), 1);

    reader.complete(SampleMovies.two);
    await tester.pump();
    await tester.pump(AppMotion.fade ~/ 2);
    expect(find.byType(MovieListLoadingView), findsOneWidget);
    expect(find.byType(MoviesScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(MovieListLoadingView), findsNothing);
    expect(find.text(SampleMovies.haunting.title), findsOneWidget);
  });
}
