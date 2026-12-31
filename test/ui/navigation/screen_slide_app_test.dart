import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../app_harness.dart';
import '../find_back_button.dart';
import 'now_playing_harness.dart';
import 'screen_slide_harness.dart';

final _movieScreen = find.byType(MovieScreen);

Finder _screenOf(Movie movie) => find.byWidgetPredicate(
  (widget) => widget is MovieScreen && widget.movie == movie,
);

/// Taps [target] and pumps to the first visible frame of the push it starts.
Future<void> _tapToPush(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pump();
  await tester.pump();
}

/// Expects [entering] at the start of its push while [below] stays at
/// [restingBelow], then at rest after screenEnter.
Future<void> _expectSlidesInOver(
  WidgetTester tester, {
  required Finder entering,
  required Finder below,
  required Rect restingBelow,
}) async {
  expect(slideOpacity(tester, entering), 0);
  expect(slideOffset(tester, entering), AppMotion.slideOffset);
  expect(tester.getRect(below), restingBelow);
  await tester.pump(halfEnter);
  expect(tester.getRect(below), restingBelow);
  await tester.pump(AppMotion.screenEnter - halfEnter);
  expect(slideOffset(tester, entering), 0);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-4: Movies → Movie → Ready each slide in over a still '
      'screen', (tester) async {
    await AppHarness([nowPlayingMovie]).pump(tester);
    final movies = find.byType(MoviesScreen);
    final listRect = tester.getRect(movies);

    await _tapToPush(tester, find.byType(MovieRow));
    await _expectSlidesInOver(
      tester,
      entering: _movieScreen,
      below: movies,
      restingBelow: listRect,
    );

    final movieRect = tester.getRect(_movieScreen);
    await _tapToPush(tester, find.text(MovieScreen.watchLabel));
    await _expectSlidesInOver(
      tester,
      entering: find.byType(ReadyScreen),
      below: _movieScreen,
      restingBelow: movieRect,
    );
  });

  testWidgets('AC-4: the now-playing bar replaces another movie\'s screen '
      'with a slide, and the old one is gone after', (tester) async {
    final app = await playThenLeave(tester);
    await app.openMovie(tester, otherMovie.title);
    final other = _screenOf(otherMovie);
    final otherRect = tester.getRect(other);

    await _tapToPush(tester, nowPlayingBar);
    await _expectSlidesInOver(
      tester,
      entering: _screenOf(nowPlayingMovie),
      below: other,
      restingBelow: otherRect,
    );

    expect(_movieScreen, findsOneWidget);
    expect(other, findsNothing);
  });

  testWidgets('AC-3: the back button fades the Movie screen out sliding '
      'right, over screenExit', (tester) async {
    final app = AppHarness([nowPlayingMovie]);
    await app.pump(tester);
    await app.openMovie(tester, nowPlayingMovie.title);

    await tester.tap(screenBackButton);
    await tester.pump();
    await tester.pump(halfExit);
    final offset = slideOffset(tester, _movieScreen);
    expect(isStrictlyBetween(offset, 0, AppMotion.slideOffset), isTrue);

    await tester.pump(AppMotion.screenExit - halfExit);
    expect(slideOpacity(tester, _movieScreen), 0);
    await tester.pumpAndSettle();
    expect(_movieScreen, findsNothing);
  });
}
