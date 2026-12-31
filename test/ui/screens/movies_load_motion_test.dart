import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import '../../fakes/sample_movies.dart';
import '../../fakes/sequenced_movie_reader.dart';
import '../main_screen_harness.dart';
import '../navigation/screen_slide_harness.dart';
import 'timer_phase_motion_harness.dart';

final _loading = find.byType(MovieListLoadingView);
final _failed = find.byType(MovieLoadErrorView);
final _list = find.byType(MoviesScreen);

/// Pumps the frame a state change lands in, then to the middle of its fade.
Future<void> _toMidFade(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(halfFade);
}

void _expectCrossFading(
  WidgetTester tester, {
  required Finder leaving,
  required Finder entering,
}) {
  expect(leaving, findsOneWidget);
  expect(entering, findsOneWidget);
  expect(isStrictlyBetween(fadeOpacity(tester, leaving), 0, 1), isTrue);
  expect(isStrictlyBetween(fadeOpacity(tester, entering), 0, 1), isTrue);
}

void main() {
  testWidgets('AC-25: loading fades out as the list fades in, with no '
      'stagger and a still cat', (tester) async {
    final reader = PendingMovieReader();
    await tester.pumpWidget(MainScreenHarness(reader));
    final cat = find.descendant(
      of: _loading,
      matching: find.byType(ScaredyCatLogo),
    );
    final catRect = tester.getRect(cat);

    reader.complete(SampleMovies.two);
    await _toMidFade(tester);
    _expectCrossFading(tester, leaving: _loading, entering: _list);
    expect(tester.getRect(cat), catRect);
    final rows = find.byType(MovieRow);
    final rowOpacities = {
      for (final row in rows.evaluate())
        fadeOpacity(tester, find.byWidget(row.widget)),
    };
    expect(rowOpacities, {fadeOpacity(tester, _list)}, reason: 'no stagger');
    expect(
      find.ancestor(of: rows.first, matching: find.byType(FadeRiseTransition)),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
    expect(_loading, findsNothing);
    expect(_list, findsOneWidget);
  });

  testWidgets('AC-26: loading → failed and retry → loading fade the same '
      'way', (tester) async {
    final reader = SequencedMovieReader([
      FakeMovieReader.failing(const MovieNetworkFailure()),
      PendingMovieReader(),
    ]);
    await tester.pumpWidget(MainScreenHarness(reader));
    await _toMidFade(tester);
    _expectCrossFading(tester, leaving: _loading, entering: _failed);
    await tester.pumpAndSettle();

    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    await _toMidFade(tester);
    _expectCrossFading(tester, leaving: _failed, entering: _loading);
    // Not pumpAndSettle: the loading dots keep ticking while the load waits.
    await tester.pump(AppMotion.fade);
    expect(_failed, findsNothing);
  });

  testWidgets('AC-28: an empty list fades in without a crash', (tester) async {
    await tester.pumpWidget(MainScreenHarness(FakeMovieReader.returning([])));
    await _toMidFade(tester);
    _expectCrossFading(tester, leaving: _loading, entering: _list);

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_loading, findsNothing);
  });
}
