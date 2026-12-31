import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import '../../fakes/sample_movies.dart';
import 'reader_app_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_slide_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

final _retry = find.text(MovieLoadErrorView.retryLabel);

void main() {
  final states = <String, (MovieReader Function(), Finder)>{
    'loading view': (
      PendingMovieReader.new,
      find.textContaining(MovieListLoadingView.message),
    ),
    'load error': (
      () => FakeMovieReader.failing(const MovieNetworkFailure()),
      _retry,
    ),
  };
  states.forEach((name, state) {
    testWidgets('E-11: a tap slides the $name away and back', (tester) async {
      final (createReader, view) = state;
      await pumpAppReading(tester, createReader());
      await tester.pump(AppMotion.fade);
      expect(view, findsOneWidget);

      await slideFor(tester, 'Settings', ms(60));
      expectSlidAt(tester, slidePosition(ms(60)));
      expect(view, findsOneWidget);
      await tester.pump(AppMotion.move);
      expectAtRestOn(tester, 'Settings');

      await slideFor(tester, 'Movies', AppMotion.move);
      expect(selectedTab(tester), 0);
      expectSlidAt(tester, 0);
      expect(isShown('Settings'), isFalse);
      expect(view, findsOneWidget);
    });
  });

  testWidgets('E-11: Try again still works after a slide away and back', (
    tester,
  ) async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());
    await pumpAppReading(tester, reader);
    await slideFor(tester, 'Settings', AppMotion.move);
    await slideFor(tester, 'Movies', AppMotion.move);

    reader.returnNext(SampleMovies.two);
    await tester.tap(_retry);
    await tester.pumpAndSettle();

    expect(find.byType(MovieRow), findsNWidgets(SampleMovies.two.length));
  });
}
