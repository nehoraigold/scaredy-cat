import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';

final _movie = movieWithScaresAt('The Haunting', [
  seconds(5),
  seconds(65),
], description: goldenScareDescription);

final _screen = find.byType(MovieScreen);

Future<void> _playTo(WidgetTester tester, Duration elapsed) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await watchMovie(tester);
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#109 AC-13: at 0:00 the minus buttons are disabled',
    goldenFile: 'goldens/movie_screen_adjust_at_start.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, Duration.zero),
  );

  testGolden(
    '#109 AC-13: at the end the plus buttons are disabled',
    goldenFile: 'goldens/movie_screen_adjust_at_end.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(65)),
  );

  testGolden(
    '#109 AC-13: 320 wide, the labels are not clipped',
    goldenFile: 'goldens/movie_screen_adjust_narrow.png',
    subject: _screen,
    surface: const Size(320, 640),
    pumpState: (tester) => _playTo(tester, seconds(23)),
  );
}
