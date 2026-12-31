import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../screens/movie_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/timer_fade_harness.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';

/// Plays a movie on 360×640 with both system bars to [second]; its major
/// scare at 1:05 has the longest bundled description.
Future<void> _playTo(
  WidgetTester tester,
  int second, {
  String title = 'The Haunting',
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
  fakeSystemBars(tester);
  useSurface(tester, phone, textScale: textScale);
  await tester.pumpAndSettle();
}

/// The small-phone states of #460. On the mockups' phone the type and the
/// description are in `movie_screen_playing.png`.
void main() {
  for (final (state, second, title, spoilerFree, textScale) in [
    (
      'long_title: a title over 1 line and the longest description fit',
      23,
      'The Texas Chainsaw Massacre',
      false,
      1.0,
    ),
    ('imminent_major: "Jump scare now"', 58, 'The Haunting', false, 1.0),
    ('spoiler_free: only the type shows', 23, 'The Haunting', true, 1.0),
    ('2x_text: the fade shows there is more', 23, 'The Haunting', false, 2.0),
  ]) {
    testGolden(
      '#460 AC-29: $state',
      goldenFile: 'goldens/short_timer_${state.split(':').first}.png',
      subject: find.byType(MovieScreen),
      pumpState: (tester) => _playTo(
        tester,
        second,
        title: title,
        spoilerFree: spoilerFree,
        textScale: textScale,
      ),
    );
  }

  testGolden(
    '#460 AC-30: at 1.3x the description starts below the edge, under the '
    'fade',
    goldenFile: 'goldens/short_timer_1_3x_text.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playTo(tester, 23, textScale: 1.3),
  );
}
