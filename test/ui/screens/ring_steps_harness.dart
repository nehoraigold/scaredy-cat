import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';

import '../../fakes/long_movies.dart';
import '../app_harness.dart';
import '../timer_harness.dart';
import 'next_scare_harness.dart';

final _ring = find.semantics.byLabel(TimerRing.semanticsLabel);

/// Starts [movie]'s timer, `longMovie` by default, moves it to [position] and
/// forgets the taps so far.
Future<AppHarness> startAt(
  WidgetTester tester,
  Duration position, {
  Movie? movie,
  bool isPaused = false,
  bool spoilerFree = false,
  bool majorOnly = false,
}) async {
  final app = await startTimerAt(
    tester,
    position.inSeconds,
    movie: movie ?? longMovie,
    spoilerFree: spoilerFree,
    majorOnly: majorOnly,
  );
  if (isPaused) await tapPlaybackControl(tester);
  app.tapFeedback.reset();
  return app;
}

/// What a screen reader's swipe up does, before the next frame.
void swipeUp(WidgetTester tester) => tester.semantics.increase(_ring);

/// What a screen reader's swipe down does, before the next frame.
void swipeDown(WidgetTester tester) => tester.semantics.decrease(_ring);

Future<void> increase(WidgetTester tester) async {
  swipeUp(tester);
  await tester.pumpAndSettle();
}

Future<void> decrease(WidgetTester tester) async {
  swipeDown(tester);
  await tester.pumpAndSettle();
}

/// Checks what screen readers hear on the ring, and what each step would read.
/// Null means that step isn't offered.
void expectSteps(
  WidgetTester tester, {
  required String value,
  required String? increased,
  required String? decreased,
}) => expect(
  _ring.evaluate().single,
  isSemantics(
    label: TimerRing.semanticsLabel,
    value: value,
    hasIncreaseAction: increased != null,
    increasedValue: increased ?? '',
    hasDecreaseAction: decreased != null,
    decreasedValue: decreased ?? '',
  ),
);
