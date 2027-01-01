import 'package:flutter_test/flutter_test.dart';

import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../navigation/search_motion_harness.dart';
import '../navigation/tab_slide_harness.dart';
import '../navigation/tab_state_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';

/// Opens search and stops about halfway.
Future<void> _openHalfway(WidgetTester tester) async {
  await tapSearchButton(tester);
  await tester.pump(ms(50));
}

void main() {
  testGolden(
    '#546 G-1: search halfway open over the list',
    goldenFile: 'goldens/search_opening_mid.png',
    pumpState: (tester) async {
      await AppHarness(scrollableMovies).pump(tester);
      await tester.pumpAndSettle();
      await _openHalfway(tester);
    },
  );

  testGolden(
    '#546 G-2: search halfway open with a movie playing',
    goldenFile: 'goldens/search_opening_mid_playing.png',
    pumpState: (tester) async {
      final app = AppHarness([nowPlayingMovie, ...scrollableMovies]);
      await app.pump(tester);
      await app.openMovie(tester, nowPlayingMovie.title);
      await watchMovie(tester);
      app.clock.tickAt(const Duration(seconds: 5));
      await tester.pump();
      await app.systemBack(tester);
      await _openHalfway(tester);
    },
  );
}
