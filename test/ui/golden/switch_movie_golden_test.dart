import 'package:flutter_test/flutter_test.dart';

import '../../fakes/scare_at.dart';
import '../navigation/now_playing_harness.dart';
import '../navigation/switch_movie_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testGolden(
    '#164: the switch sheet over the dimmed Movie screen',
    goldenFile: 'goldens/movie_screen_switch_sheet.png',
    pumpState: (tester) async {
      await openSheetOverOther(tester);
    },
  );

  testGolden(
    '#164: the switch sheet at 2x text',
    goldenFile: 'goldens/movie_screen_switch_sheet_2x.png',
    pumpState: (tester) async {
      await browseOtherWhilePlaying(tester);
      _useTextScale(tester, 2);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Watch Movie'), 100);
      await openSwitchSheet(tester);
    },
  );

  testGolden(
    '#164: another movie\'s screen while one plays, with the bar',
    goldenFile: 'goldens/movie_screen_other_playing.png',
    pumpState: (tester) async {
      await browseOtherWhilePlaying(tester);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#164: another movie\'s screen after one finished, with the bar',
    goldenFile: 'goldens/movie_screen_other_finished.png',
    pumpState: (tester) async {
      final app = await playThenLeave(tester);
      app.clock.tickAt(seconds(5000));
      await tester.pumpAndSettle();
      await app.openMovie(tester, otherMovie.title);
    },
  );
}
