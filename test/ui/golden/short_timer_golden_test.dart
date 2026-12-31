import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../screens/movie_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/timer_fade_harness.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';

/// Plays a movie on 360×640 to [second]; its major scare at 1:05 has the
/// longest bundled description.
Future<void> _playTo(
  WidgetTester tester,
  int second, {
  String title = 'The Haunting',
  bool bars = false,
  bool spoilerFree = false,
  double textScale = 1,
}) async {
  await startTimerAt(
    tester,
    second,
    movie: movieOfScares([
      (65, longestBundledDescription, JumpScareType.major),
    ], title: title),
    spoilerFree: spoilerFree,
  );
  if (bars) fakeSystemBars(tester);
  useSurface(tester, phone, textScale: textScale);
  await tester.pumpAndSettle();
}

/// The small-phone states of #460. On the mockups' phone the type and the
/// description are in `movie_screen_playing.png`.
void main() {
  testGolden(
    '#460 AC-29: with both bars, a title over 1 line and the longest '
    'description fit',
    goldenFile: 'goldens/short_timer_long_title.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) =>
        _playTo(tester, 23, title: 'The Texas Chainsaw Massacre', bars: true),
  );

  testGolden(
    '#460 AC-29: "Jump scare now", major',
    goldenFile: 'goldens/short_timer_imminent_major.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playTo(tester, 58),
  );

  testGolden(
    '#460 AC-29: with spoiler-free on only the type shows',
    goldenFile: 'goldens/short_timer_spoiler_free.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playTo(tester, 23, spoilerFree: true),
  );

  testGolden(
    '#460 AC-29: at 2x text a description too long to fit fades',
    goldenFile: 'goldens/short_timer_2x_text.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playTo(tester, 23, textScale: 2),
  );

  testGolden(
    '#460 AC-30: with both bars at 1.3x the description starts below the '
    'edge, under the fade',
    goldenFile: 'goldens/short_timer_1_3x_text.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playTo(tester, 23, bars: true, textScale: 1.3),
  );
}
