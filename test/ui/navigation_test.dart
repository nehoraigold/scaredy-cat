import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import 'find_back_button.dart';
import 'material_app_harness.dart';
import 'watch_movie.dart';

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

void main() {
  group('AC-10: select a movie, start the timer and go back', () {
    testWidgets('EC-11: a movie tile opens it, and Watch Movie selects it', (
      tester,
    ) async {
      final selection = MovieSelection();
      await pumpInMaterialApp(
        tester,
        const MoviesScreen(),
        movies: [testMovie],
        selection: selection,
      );

      await tester.tap(find.text(testMovie.title));
      await tester.pumpAndSettle();
      expect(find.byType(MovieScreen), findsOneWidget);
      expect(selection.value, isNull);

      await openReadyScreen(tester);
      expect(selection.value, same(testMovie));
    });

    testWidgets('AC-10: Back keeps the selection and the running timer', (
      tester,
    ) async {
      final selection = MovieSelection();
      final playback = await pumpInMaterialApp(
        tester,
        const MoviesScreen(),
        movies: [testMovie],
        selection: selection,
      );
      await tester.tap(find.text(testMovie.title));
      await tester.pumpAndSettle();

      await watchMovie(tester);
      expect(find.byTooltip(PlaybackControl.pauseLabel), findsOneWidget);
      await tester.tap(screenBackButton);
      await tester.pumpAndSettle();

      expect(find.byType(MoviesScreen), findsOneWidget);
      expect(selection.value, same(testMovie));
      expect(playback.isPlaying, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('E-6: tapping a movie tile twice keeps a single route', (
    tester,
  ) async {
    final selection = MovieSelection();
    await pumpInMaterialApp(
      tester,
      const MoviesScreen(),
      movies: [testMovie],
      selection: selection,
    );

    await tester.tap(find.text(testMovie.title));
    await tester.tap(find.text(testMovie.title), warnIfMissed: false);
    await tester.pumpAndSettle();
    _navigator(tester).pop();
    await tester.pumpAndSettle();

    expect(selection.value, isNull);
    expect(_navigator(tester).canPop(), isFalse);
  });
}
