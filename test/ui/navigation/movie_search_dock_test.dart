import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_dock.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';

Duration? _dockFade(WidgetTester tester) => tester
    .widget<AnimatedSwitcher>(
      find
          .descendant(
            of: find.byType(MovieSearchDock),
            matching: find.byType(AnimatedSwitcher),
          )
          .first,
    )
    .duration;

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

  testWidgets('AC-22: the swap fades with AppMotion.fade', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(_dockFade(tester), AppMotion.fade);
  });

  testWidgets('AC-22: with animations off the swap is instant', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await AppHarness(SampleMovies.two).pump(tester);

    expect(_dockFade(tester), Duration.zero);
    await openSearch(tester);
    await closeSearch(tester);
    expect(_dockFade(tester), Duration.zero);
  });
}
