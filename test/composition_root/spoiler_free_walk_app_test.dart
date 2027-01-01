import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../fakes/long_movies.dart';
import '../fakes/movie_payloads.dart';
import '../ui/screens/dot_drag_harness.dart' hide textsIn;
import '../ui/screens/movie_page_harness.dart';
import '../ui/screens/movie_timer_harness.dart' show useSurface;
import '../ui/screens/movies_list_spoiler_harness.dart';
import '../ui/screens/next_scare_harness.dart';
import '../ui/screens/ring_marks_harness.dart';
import '../ui/screens/timer_ring_harness.dart';
import '../ui/watch_movie.dart';
import 'startup_harness.dart';

const _haunting = 'The Haunting';

/// Everything about The Haunting's scares that only Spoiler-free off shows,
/// and its level and types, which not every screen may show.
final _scareDetails = RegExp(
  r'First|Second|0:10:00|1:05:30|\d+ jump scare|Minor|Major|Tame',
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void _expectMoviesShowLevels(WidgetTester tester) {
  expect(movieRowTexts(tester), [
    [_haunting, '1999 · Tame'],
    ['Quiet Film', '2001 · No jump scares'],
  ]);
  expectNoScareCount();
}

/// Checks the page as it opens, then opens its list and one description.
Future<void> _expectMoviePageHides(WidgetTester tester) async {
  expectSpoilerFreeLook();
  expect(textsIn(tester, find.byType(ScareListCard)), [ScareListCard.heading]);
  expectNoScareCount();

  await _tap(tester, listHeader);
  expect(rowTexts(tester), [
    ['Minor'],
    ['Major'],
  ]);

  await _tap(tester, find.text('Minor'));
  expect(find.text('First'), findsOneWidget);
  expect(find.text('Second'), findsNothing);
}

void _expectTimerHides(
  WidgetTester tester, {
  required String countdown,
  required JumpScareType type,
  required String value,
}) {
  expect(find.text(countdown), findsOneWidget);
  expectDetails(tester, icon: type, description: null);
  expectRing(tester, marks: const [], value: value);
}

/// Drags the dot from 0:09:00 over the first scare to 0:18:00.
Future<void> _dragOverFirstScare(WidgetTester tester) async {
  final finger = await DotFinger.hold(tester);
  expectHeld(tester, ['Elapsed', '0:09:00']);
  expectNoDetails(tester);

  await finger.turn(0.1);
  expectHeld(tester, ['Elapsed', '0:18:00']);
  expectNoDetails(tester);
  expectNothingAhead(tester);

  await finger.release();
}

void main() {
  testWidgets('#523 AC-7: on a fresh install, every screen shows only what '
      'Spoiler-free shows', (tester) async {
    useSurface(tester, mockupSize, textScale: 1);
    final app = StartupHarness(bundledMovies: MoviePayloads.twoMovies);
    await app.start(tester);
    _expectMoviesShowLevels(tester);

    await _tap(tester, find.text(_haunting));
    await _expectMoviePageHides(tester);

    await openReadyScreen(tester);
    expect(
      textsIn(tester, find.byType(ReadyScreen)),
      everyElement(isNot(contains(_scareDetails))),
    );

    await _tap(tester, find.text(ReadyScreen.startLabel));
    app.clock.tickAt(minutes(9));
    await tester.pumpAndSettle();
    _expectTimerHides(
      tester,
      countdown: '01:00',
      type: JumpScareType.minor,
      value: '10%',
    );

    await _dragOverFirstScare(tester);
    _expectTimerHides(
      tester,
      countdown: '47:30',
      type: JumpScareType.major,
      value: '20%',
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      textsIn(tester, find.byType(NowPlayingBar)),
      unorderedEquals([PlaybackPhaseLabel.next, _haunting, '47:30']),
    );
    expect(
      tester.getSemantics(find.byType(NowPlayingBar)).label,
      isNot(contains(_scareDetails)),
    );
  });
}
