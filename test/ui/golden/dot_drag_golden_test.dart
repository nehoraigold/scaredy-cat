import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/movie_builder.dart';
import '../screens/dot_drag_harness.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/ring_steps_harness.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';

Movie _movie({Duration? runtime}) => buildMovie(
  title: 'The Haunting',
  runtime: runtime,
  jumpScares: [
    for (final (minute, type) in [
      (12, JumpScareType.minor),
      (43, JumpScareType.major),
      (70, JumpScareType.minor),
    ])
      JumpScare(
        time: minutes(minute),
        description: goldenScareDescription,
        type: type,
      ),
  ],
);

final _withRuntime = _movie(runtime: minutes(100));
final _noRuntime = _movie();

/// Holds the dot at 25:00 and drags it to [position].
Future<void> _holdAt(
  WidgetTester tester,
  Duration position, {
  bool spoilerFree = false,
  double textScale = 1,
}) async {
  await startAt(
    tester,
    minutes(25),
    movie: _withRuntime,
    spoilerFree: spoilerFree,
  );
  useSurface(tester, phone, textScale: textScale);
  await tester.pumpAndSettle();
  final finger = await DotFinger.hold(tester);
  await finger.turn((position - minutes(25)).inSeconds / 6000);
  expect(isHeld(tester), isTrue);
}

void _heldGolden(
  String state, {
  required String file,
  required Duration position,
  bool spoilerFree = false,
  double textScale = 1,
}) => testGolden(
  '#404 AC-33: held, $state',
  goldenFile: 'goldens/dot_drag_$file.png',
  subject: find.byType(MovieScreen),
  pumpState: (tester) =>
      _holdAt(tester, position, spoilerFree: spoilerFree, textScale: textScale),
);

void main() {
  _heldGolden(
    'the time and the next scare follow the dot',
    file: 'held',
    position: minutes(40, 12),
  );

  _heldGolden(
    'an imminent scare is red with a lilac dot',
    file: 'held_imminent',
    position: minutes(42, 53),
  );

  _heldGolden(
    'at 2x text the lines scale down in the ring',
    file: 'held_2x',
    position: minutes(40, 12),
    textScale: 2,
  );

  _heldGolden(
    'spoiler-free on shows only the time',
    file: 'held_spoiler_free',
    position: minutes(42, 53),
    spoilerFree: true,
  );

  _heldGolden(
    'at the end it offers to finish, with the halo whole at 12 o\'clock',
    file: 'held_end',
    position: minutes(100),
  );

  _heldGolden(
    'the halo is whole at 3 o\'clock',
    file: 'held_right',
    position: minutes(25),
  );

  _heldGolden(
    'the halo is whole at 9 o\'clock',
    file: 'held_left',
    position: minutes(75),
  );

  testGolden(
    '#404 AC-33: with no runtime and spoiler-free on the dot is plain',
    goldenFile: 'goldens/dot_drag_not_draggable.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) =>
        startAt(tester, minutes(25), movie: _noRuntime, spoilerFree: true),
  );
}
