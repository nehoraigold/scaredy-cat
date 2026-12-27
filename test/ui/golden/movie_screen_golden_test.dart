import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../expand_scare_list.dart';
import 'golden_test_case.dart';

/// Both types, so the images show both icons and both labels.
const _movie = Movie(
  title: 'The Haunting',
  jumpScares: [
    JumpScare(
      time: Duration(seconds: 5),
      description: 'A door slams behind her',
      type: JumpScareType.major,
    ),
    JumpScare(
      time: Duration(seconds: 65),
      description: 'A face in the mirror',
      type: JumpScareType.minor,
    ),
  ],
);

final _screen = find.byType(MovieScreen);

Future<AppHarness> _openMovie(
  WidgetTester tester, [
  Movie movie = _movie,
]) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  return app;
}

void main() {
  // #108 AC-46: prep shows no summary and starts with the list collapsed.
  testGolden(
    '#104 AC-24, E-10, #108 AC-46: idle, Watch, hint and collapsed list',
    goldenFile: 'goldens/movie_screen_idle.png',
    subject: _screen,
    pumpState: (tester) async {
      await _openMovie(tester);
      final page = find.byType(Scaffold);
      expect(page, findsOneWidget);
      expect(tester.widget<Scaffold>(page).backgroundColor, isNull);
    },
  );

  testGolden(
    '#104 AC-25, #108 AC-46: the list expanded, with the first tile open',
    goldenFile: 'goldens/movie_screen_tile_expanded.png',
    subject: _screen,
    pumpState: (tester) async {
      await _openMovie(tester);
      await expandScareList(tester);
      final tile = find.byType(JumpScareTile).first;
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#104 AC-26: idle at 2x text',
    goldenFile: 'goldens/movie_screen_idle_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openMovie(tester);
    },
  );

  testGolden(
    '#104 AC-27, #108: a movie with no scares keeps the collapsed header',
    goldenFile: 'goldens/movie_screen_no_scares.png',
    subject: _screen,
    pumpState: (tester) =>
        _openMovie(tester, movieWithScaresAt('Quiet Film', const [])),
  );
}
