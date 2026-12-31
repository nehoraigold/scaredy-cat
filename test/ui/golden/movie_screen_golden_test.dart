import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/movie_builder.dart';
import '../app_harness.dart';
import 'golden_test_case.dart';

/// Both types, so the images show both icons and both labels.
final _movie = buildMovie(
  title: 'The Haunting',
  jumpScares: const [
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

/// The bundled data's movie with no scares, so the header has every line.
final _noScares = buildMovie(
  title: 'The Blair Witch Project',
  year: '1999',
  runtime: const Duration(minutes: 81),
  director: 'Daniel Myrick & Eduardo Sánchez',
);

final _screen = find.byType(MovieScreen);

Future<AppHarness> _openMovie(WidgetTester tester, [Movie? movie]) async {
  final shown = movie ?? _movie;
  final app = AppHarness([shown]);
  await app.pump(tester);
  await app.openMovie(tester, shown.title);
  return app;
}

void main() {
  testGolden(
    '#104 AC-24, AC-5, E-10, #422 AC-35: idle with spoiler-free off: summary, '
    'Watch, hint and an open list of collapsed tiles',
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
    '#104 AC-25: idle, with the first tile expanded',
    goldenFile: 'goldens/movie_screen_tile_expanded.png',
    subject: _screen,
    pumpState: (tester) async {
      await _openMovie(tester);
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
    '#307 AC-7: a movie with no scares shows the no-scares card under its '
    'details',
    goldenFile: 'goldens/movie_screen_no_scares.png',
    subject: _screen,
    pumpState: (tester) => _openMovie(tester, _noScares),
  );

  testGolden(
    '#307 AC-8: a movie with no scares at 2x text',
    goldenFile: 'goldens/movie_screen_no_scares_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openMovie(tester, _noScares);
    },
  );
}
