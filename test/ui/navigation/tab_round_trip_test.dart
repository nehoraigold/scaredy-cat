import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/navigation/routes/movie_route.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../material_app_harness.dart';

AppDestination _tabWithTile(String label) => AppDestination(
  label: label,
  glyph: AppGlyph.about,
  builder: (_) => Column(
    children: [
      Text('$label screen'),
      Builder(
        builder: (context) => MovieRow(
          movie: testMovie,
          showsScareCount: true,
          onTap: () => MovieRoute.open(context, testMovie),
        ),
      ),
    ],
  ),
);

int _selectedIndex(WidgetTester tester) =>
    tester.widget<GlassTabBar>(find.byType(GlassTabBar)).selectedIndex;

Future<void> _tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-7: Movies stays selected after Settings, a movie and Back', (
    tester,
  ) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    await _tapAndSettle(tester, find.text('Settings'));
    await _tapAndSettle(tester, find.text('Movies'));

    await app.openMovie(tester, SampleMovies.haunting.title);
    await app.systemBack(tester);

    expect(_selectedIndex(tester), 0);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });

  testWidgets('AC-7: a non-default tab stays selected after a round trip', (
    tester,
  ) async {
    final shell = AppShell(
      destinations: [_tabWithTile('One'), _tabWithTile('Two')],
    );
    await pumpInMaterialApp(tester, shell);
    await _tapAndSettle(tester, find.text('Two'));

    await _tapAndSettle(tester, find.text(testMovie.title));
    expect(find.byType(MovieScreen), findsOneWidget);
    await _systemBack(tester);

    expect(_selectedIndex(tester), 1);
    expect(find.text('Two screen'), findsOneWidget);
  });

  testWidgets('E-5: with no movies, tabs work and root Back is not handled', (
    tester,
  ) async {
    await AppHarness(const []).pump(tester);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);

    await _tapAndSettle(tester, find.text('Settings'));
    await _tapAndSettle(tester, find.text('Movies'));

    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isFalse);
  });

  testWidgets(
    'AC-25, E-6: a failed load survives a tab switch and still retries',
    (tester) async {
      final app = AppHarness(const []);
      app.reader.failNext(const MovieNetworkFailure());
      await app.pump(tester);

      await _tapAndSettle(tester, find.text('Settings'));
      await _tapAndSettle(tester, find.text('Movies'));
      expect(find.text(MovieLoadErrorView.retryLabel), findsOneWidget);

      app.reader.returnNext(SampleMovies.two);
      await _tapAndSettle(tester, find.text(MovieLoadErrorView.retryLabel));

      expect(find.text(SampleMovies.haunting.title), findsOneWidget);
    },
  );
}
