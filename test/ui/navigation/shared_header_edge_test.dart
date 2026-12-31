import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import '../../fakes/reduce_motion_settings.dart';
import '../app_harness.dart';
import '../main_screen_harness.dart';
import 'screen_slide_harness.dart';
import 'shared_header_harness.dart';

final _start = find.text(ReadyScreen.startLabel);

/// Expects Ready on top of exactly one Movie screen, with no error.
void _expectReadyOverMovie(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  expect(readyScreen, findsOneWidget);
  expect(find.byType(MovieRow), findsNothing);
}

void main() {
  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-8 under $name: push and pop are cuts with no shuttle', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await openMovieScreen(tester);
      final rest = headerRects(tester);

      await tester.tap(watchButton);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.descendant(of: readyScreen, matching: headerBack), findsOne);
      expect(flyingBackButtons(tester), 0);
      expectHeaderAtRest(tester, rest);

      await tester.tap(headerBack);
      await tester.pump();
      expect(readyScreen, findsNothing);
      expect(flyingBackButtons(tester), 0);
      expectHeaderAtRest(tester, rest);
    });
  }

  testWidgets('AC-9 and E-10: Start flies no header, and the timer has no '
      'Hero and pops with a slide', (tester) async {
    await openMovieScreen(tester);
    await tester.tap(watchButton);
    await tester.pumpAndSettle();

    await tester.tap(_start);
    await tester.pump();
    await tester.pump(halfFade);
    expect(flyingBackButtons(tester), 0);
    expect(slideOffset(tester, readyScreen), 0);
    await tester.pumpAndSettle();
    expect(find.byType(Hero), findsNothing);

    await tester.tap(headerBack);
    await tester.pump();
    await tester.pump(halfExit);
    expect(flyingBackButtons(tester), 0);
    expect(slideOffset(tester, movieScreen), greaterThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('AC-10 and E-6: the list has no Hero, and Movie\'s header '
      'still slides and fades in', (tester) async {
    await AppHarness([sharedMovie]).pump(tester);
    expect(find.byType(Hero), findsNothing);

    await tapToPush(tester, find.byType(MovieRow));
    final startX = tester.getTopLeft(headerBack).dx;
    expect(effectiveOpacity(tester, headerBack), lessThan(1));
    expect(flyingBackButtons(tester), 0);
    await tester.pumpAndSettle();

    expect(startX - tester.getTopLeft(headerBack).dx, AppMotion.slideOffset);
  });

  testWidgets('E-4: a double tap on Watch Movie pushes one Ready', (
    tester,
  ) async {
    await openMovieScreen(tester);
    await tester.tap(watchButton);
    await tester.pump();
    await tester.tap(watchButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    _expectReadyOverMovie(tester);
  });

  testWidgets('E-4: Back during the push returns to Movie at rest', (
    tester,
  ) async {
    await openMovieScreen(tester);
    final rest = headerRects(tester);
    await tapToPush(tester, watchButton);
    await tester.pump(halfEnter);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(readyScreen, findsNothing);
    expectHeaderAtRest(tester, rest);
  });

  testWidgets('E-4: Watch Movie during the pop opens Ready again', (
    tester,
  ) async {
    await openMovieScreen(tester);
    final rest = headerRects(tester);
    await tester.tap(watchButton);
    await tester.pumpAndSettle();

    await tester.tap(headerBack);
    await tester.pump();
    await tester.pump(halfExit);
    await tester.tap(watchButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    _expectReadyOverMovie(tester);
    expectHeaderAtRest(tester, rest);
  });

  testWidgets('E-5: a tap on the flying back button does nothing, and one '
      'tap after pops once', (tester) async {
    await openMovieScreen(tester);
    await tapToPush(tester, watchButton);
    await tester.pump(halfEnter);

    await tester.tap(headerBack, warnIfMissed: false);
    await tester.pumpAndSettle();
    _expectReadyOverMovie(tester);

    await tester.tap(headerBack);
    await tester.pumpAndSettle();
    expect(readyScreen, findsNothing);
    expect(movieScreen, findsOneWidget);
  });

  testWidgets('E-7: after one movie\'s round trip, another\'s header flies '
      'alone', (tester) async {
    final app = await openMovieScreen(
      tester,
      movies: [sharedMovie, otherMovie],
    );
    await tester.tap(watchButton);
    await tester.pumpAndSettle();
    await app.systemBack(tester);
    await app.systemBack(tester);
    await app.openMovie(tester, otherMovie.title);

    await tapToPush(tester, watchButton);
    await tester.pump(halfEnter);
    expect(flyingBackButtons(tester), 1);
    expect(
      find.descendant(of: headerTitle, matching: find.text('Quiet Film')),
      findsOne,
    );
    await tester.pumpAndSettle();
    _expectReadyOverMovie(tester);
  });

  testWidgets('E-11: the list while loading and after an error has no Hero', (
    tester,
  ) async {
    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));
    await tester.pump();
    expect(find.byType(MovieListLoadingView), findsOneWidget);
    expect(find.byType(Hero), findsNothing);

    const failure = MovieNetworkFailure();
    await tester.pumpWidget(
      MainScreenHarness(
        FakeMovieReader.failing(failure),
        key: const ValueKey(failure),
      ),
    );
    await tester.pump();
    expect(find.byType(MovieLoadErrorView), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.byType(Hero), findsNothing);
  });
}
