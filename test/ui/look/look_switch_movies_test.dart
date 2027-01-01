import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../../fakes/sort_filter_movies.dart';
import '../screens/movies_screen_harness.dart';
import '../watch_movie.dart';
import 'look_harness.dart';

final _labeled = buildMovie(
  title: 'Red Film',
  year: '1963',
  jumpScares: [scareAt(seconds(60)), scareAt(seconds(120))],
  runtime: seconds(180),
  contentLabels: {ContentLabel.gore},
);

Future<LookHarness> _list(WidgetTester tester, AppLook look) async {
  final app = LookHarness([_labeled, ...SortFilterMovies.all], look: look);
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

Future<LookHarness> _listWithBar(WidgetTester tester, AppLook look) async {
  final app = await _list(tester, look);
  await app.openMovie(tester, _labeled.title);
  await watchMovie(tester);
  app.clock.tickAt(seconds(40));
  await tester.pumpAndSettle();
  await app.systemBack(tester);
  return app;
}

Future<LookHarness> _searching(
  WidgetTester tester,
  AppLook look,
  String query,
) async {
  final app = await _list(tester, look);
  await searchMovies(tester, query);
  await tester.pumpAndSettle();
  return app;
}

Future<LookHarness> _loading(WidgetTester tester, AppLook look) async {
  final reader = FakeMovieReader.returning(const [])..held = Completer();
  final app = LookHarness.reading(reader, look: look);
  await app.pump(tester);
  await tester.pump(const Duration(milliseconds: 700));
  return app;
}

Future<LookHarness> _failed(WidgetTester tester, AppLook look) async {
  final app = LookHarness.reading(
    FakeMovieReader.failing(const MovieNetworkFailure()),
    look: look,
  );
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

Future<LookHarness> _page(WidgetTester tester, AppLook look) async {
  final app = await _list(tester, look);
  await app.openMovie(tester, _labeled.title);
  final row = find.byType(JumpScareTile).first;
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
  return app;
}

Future<LookHarness> _scarelessPage(WidgetTester tester, AppLook look) async {
  final app = LookHarness([SortFilterMovies.lostReel], look: look);
  await app.pump(tester);
  await app.openMovie(tester, SortFilterMovies.lostReel.title);
  return app;
}

final _states = <String, ReachState>{
  'the movie list': _list,
  'the list and the now-playing bar, its ring partly filled': _listWithBar,
  'search, open with text': (tester, look) => _searching(tester, look, 'a'),
  'search with no match': (tester, look) => _searching(tester, look, 'zzz'),
  'the loading list': _loading,
  'the load error': _failed,
  'the Movie page with a scare row open': _page,
  'the Movie page with no jump scares': _scarelessPage,
};

void main() {
  _states.forEach((name, reach) {
    testWidgets('#541 AC-7, AC-9: $name follows the look in one frame', (
      tester,
    ) async {
      await expectSwitchesInOneFrame(tester, reach);
    });
  });

  testWidgets('#541 AC-7, AC-9: solid glass follows the look in one frame', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await expectSwitchesInOneFrame(tester, _listWithBar);
  });
}
