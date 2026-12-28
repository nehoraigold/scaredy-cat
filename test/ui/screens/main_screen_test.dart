import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import '../../fakes/sample_movies.dart';
import '../main_screen_harness.dart';

const _loadingText = 'Loading movies...';

void main() {
  testWidgets('AC-26: shows only the loading text while pending', (
    tester,
  ) async {
    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));

    expect(find.text(_loadingText), findsOneWidget);
    expect(find.text(SampleMovies.haunting.title), findsNothing);
    expect(find.byType(MovieLoadErrorView), findsNothing);
  });

  testWidgets('AC-27: shows every loaded title', (tester) async {
    await tester.pumpWidget(
      MainScreenHarness(FakeMovieReader.returning(SampleMovies.two)),
    );
    await tester.pump();

    for (final movie in SampleMovies.two) {
      expect(find.text(movie.title), findsOneWidget);
    }
  });

  testWidgets('AC-28: an empty list renders without the error view', (
    tester,
  ) async {
    await tester.pumpWidget(MainScreenHarness(FakeMovieReader.returning([])));
    // #229: the loading view fades out.
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieLoadErrorView), findsNothing);
    expect(find.text(_loadingText), findsNothing);
  });

  testWidgets('AC-30: moves from loading to the error view', (tester) async {
    final reader = PendingMovieReader();
    await tester.pumpWidget(MainScreenHarness(reader));
    expect(find.text(_loadingText), findsOneWidget);

    reader.fail(const MovieNetworkFailure());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieLoadErrorView), findsOneWidget);
    expect(find.text(_loadingText), findsNothing);
  });

  testWidgets('E-1: a movie without year or director still renders', (
    tester,
  ) async {
    const bare = Movie(id: 'test-bare', title: 'Bare', jumpScares: []);
    await tester.pumpWidget(
      MainScreenHarness(FakeMovieReader.returning([bare])),
    );
    await tester.pump();

    expect(find.text('Bare'), findsOneWidget);
  });

  testWidgets('E-5: extra frames while loading start no extra reads', (
    tester,
  ) async {
    final reader = PendingMovieReader();
    await tester.pumpWidget(MainScreenHarness(reader));

    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(reader.callCount, 1);
  });

  testWidgets('AC-9: MainScreen', (tester) async {
    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));

    expect(tester.takeException(), isNull);
    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.text(MovieListLoadingView.message), findsOneWidget);
  });
}
