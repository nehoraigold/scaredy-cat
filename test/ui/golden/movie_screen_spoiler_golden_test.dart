import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../expand_scare_list.dart';
import '../spoiler_free_harness.dart';
import 'golden_test_case.dart';

const _longDescription =
    'The lights flicker out one by one down the hallway, and when they come '
    'back a pale figure stands right behind her in the mirror';

final _movie = Movie(
  title: 'The Haunting',
  runtime: seconds(90),
  jumpScares: const [
    JumpScare(
      time: Duration(seconds: 30),
      description: 'A door slams behind her',
      type: JumpScareType.minor,
    ),
    JumpScare(
      time: Duration(seconds: 60),
      description: _longDescription,
      type: JumpScareType.major,
    ),
  ],
);

final _screen = find.byType(MovieScreen);

Future<void> _playTo(
  WidgetTester tester,
  Duration elapsed, {
  required bool isSpoilerFree,
}) async {
  final app = await watchWithSpoilerFree(
    tester,
    _movie,
    isSpoilerFree: isSpoilerFree,
  );
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#108 AC-46: prep expanded with zero scares',
    goldenFile: 'goldens/movie_screen_no_scares_expanded.png',
    subject: _screen,
    pumpState: (tester) async {
      await openWithSpoilerFree(
        tester,
        movieWithScaresAt('Quiet Film', const []),
        isSpoilerFree: true,
      );
      await expandScareList(tester);
    },
  );

  testGolden(
    '#108 AC-46: playing with spoiler-free off shows the next description',
    goldenFile: 'goldens/movie_screen_playing_spoilers_shown.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(8), isSpoilerFree: false),
  );

  testGolden(
    '#108 AC-46: imminent with spoiler-free off, long description, 2x text',
    goldenFile: 'goldens/movie_screen_imminent_spoilers_shown_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _playTo(tester, seconds(55), isSpoilerFree: false);
      // At 2x the card is the one part of the timer below the fold.
      await tester.ensureVisible(find.text(_longDescription));
      await tester.pumpAndSettle();
    },
  );
}
