import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_indicator.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_space.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/sample_movies.dart';
import 'app_harness.dart';

/// Pulls the Movies list and reads what the pull to refresh shows.
abstract final class PullToRefreshDriver {
  /// Long enough for a released pull to spring back to the held space.
  static const springBack = Duration(milliseconds: 600);

  /// A backend build whose last good download, of The Haunting only, was
  /// [savedAge] ago, and whose next download returns both sample films.
  static AppHarness backendApp({Duration savedAge = const Duration(hours: 1)}) {
    final app = AppHarness(SampleMovies.two);
    return app
      ..saved = FakeSavedMovieListReader.holding([
        SampleMovies.haunting,
      ], savedAt: app.wallClock.current.subtract(savedAge));
  }

  static Finder get list => find.byType(CustomScrollView);

  static Finder get indicator => find.byType(PullRefreshIndicator);

  /// The space the list is held down by, 0 at rest.
  static double holdExtent(WidgetTester tester) => tester
      .renderObject<RenderSliver>(
        find.byType(PullRefreshSpace, skipOffstage: false),
      )
      .geometry!
      .scrollExtent;

  /// Drags the list down by [distance] in steps, a frame each, and keeps
  /// the finger down.
  static Future<TestGesture> pull(
    WidgetTester tester, {
    double distance = 300,
  }) async {
    final gesture = await tester.startGesture(tester.getCenter(list));
    const steps = 10;
    for (var step = 0; step < steps; step++) {
      await gesture.moveBy(Offset(0, distance / steps));
      await tester.pump();
    }
    return gesture;
  }

  /// Pulls by [distance], lets go and waits for the list to spring back,
  /// plus a frame for a refresh that started to show its result.
  static Future<void> pullAndRelease(
    WidgetTester tester, {
    double distance = 300,
  }) async {
    final gesture = await pull(tester, distance: distance);
    await gesture.up();
    await tester.pump();
    await tester.pump(springBack);
    await tester.pump();
  }

  /// Waits out the one-second hold, then lets the slide back run.
  static Future<void> finishRefresh(WidgetTester tester) async {
    await tester.pump(AppMotion.refreshTurn);
    await tester.pumpAndSettle();
  }
}
