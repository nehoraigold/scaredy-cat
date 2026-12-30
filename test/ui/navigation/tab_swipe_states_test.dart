import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';
import 'package:scaredy_cat/ui/components/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import 'reader_app_harness.dart';
import 'tab_state_harness.dart';
import 'tab_swipe_harness.dart';

/// Swipes by [fraction] of the width and waits out the settle with timed
/// pumps, because the loading view's dots never stop animating.
Future<void> _swipe(WidgetTester tester, double fraction) async {
  await tester.timedDrag(
    swipePages,
    Offset(fraction * pageWidth(tester), 0),
    const Duration(seconds: 2),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  final states = <String, (MovieReader Function(), Finder)>{
    'loading': (
      PendingMovieReader.new,
      find.textContaining(MovieListLoadingView.message),
    ),
    'empty': (
      () => FakeMovieReader.returning(const []),
      find.text(MoviesScreen.emptyTitle),
    ),
    'error': (
      () => FakeMovieReader.failing(const MovieNetworkFailure()),
      find.text(MovieLoadErrorView.retryLabel),
    ),
  };

  states.forEach((name, state) {
    final (reader, view) = state;
    testWidgets('E-5: on the $name view the swipe goes to Settings and back', (
      tester,
    ) async {
      await pumpAppReading(tester, reader());
      await tester.pump(const Duration(milliseconds: 100));
      expect(view, findsOneWidget);

      await _swipe(tester, -0.6);
      expectAtRestOn(tester, 'Settings');
      expect(view, findsNothing, reason: 'Movies is offstage');

      await _swipe(tester, 0.6);
      expect(selectedTab(tester), 0);
      expect(shownTabs(), isNot(contains('Settings')));
      expect(view, findsOneWidget);
    });
  });
}
