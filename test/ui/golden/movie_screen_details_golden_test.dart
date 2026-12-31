import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/movie_builder.dart';
import '../app_harness.dart';
import 'golden_test_case.dart';

const _jumpScares = [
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
];

const _title = 'The Haunting';

final _all = buildMovie(
  title: _title,
  jumpScares: _jumpScares,
  year: '1963',
  runtime: const Duration(hours: 1, minutes: 52),
  director: 'Robert Wise',
);

final _screen = find.byType(MovieScreen);

Future<void> _openMovie(WidgetTester tester, Movie movie) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
}

void main() {
  testGolden(
    'AC-24: idle with year, runtime and director',
    goldenFile: 'goldens/movie_screen_details_all.png',
    subject: _screen,
    pumpState: (tester) => _openMovie(tester, _all),
  );

  testGolden(
    'AC-24: idle with year and director only',
    goldenFile: 'goldens/movie_screen_details_some.png',
    subject: _screen,
    pumpState: (tester) => _openMovie(
      tester,
      buildMovie(
        title: _title,
        jumpScares: _jumpScares,
        year: '1963',
        director: 'Robert Wise',
      ),
    ),
  );

  testGolden(
    'AC-24: idle with all three details at 2x text',
    goldenFile: 'goldens/movie_screen_details_all_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openMovie(tester, _all);
    },
  );

  testGolden(
    'AC-20: idle with no details matches the existing idle image',
    goldenFile: 'goldens/movie_screen_idle.png',
    subject: _screen,
    pumpState: (tester) =>
        _openMovie(tester, buildMovie(title: _title, jumpScares: _jumpScares)),
  );
}
