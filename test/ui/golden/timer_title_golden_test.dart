import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../screens/compact_timer_harness.dart';
import '../screens/end_movie_harness.dart';
import '../screens/timer_title_harness.dart';
import 'golden_surface.dart';
import 'golden_test_case.dart';

const _largerPhone = Size(390, 844);
const _conjuring = 'The Conjuring';

Future<void> _play(
  WidgetTester tester, {
  String title = _conjuring,
  Size size = goldenSurface,
  double textScale = 1,
}) => showCompactTimer(
  tester,
  width: size.width,
  height: size.height,
  textScale: textScale,
  movie: longestDescribed(title: title),
);

void main() {
  testGolden(
    '#510 G-1: a 2-line title on a small phone',
    goldenFile: 'goldens/timer_title_2_lines.png',
    subject: find.byType(MovieScreen),
    pumpState: _play,
  );

  testGolden(
    '#510 G-2: a 2-line title on a small phone at 2x',
    goldenFile: 'goldens/timer_title_2_lines_2x.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _play(tester, textScale: 2),
  );

  testGolden(
    '#510 G-3: on a larger phone at 2x the title keeps its normal size',
    goldenFile: 'goldens/timer_title_larger_phone_2x.png',
    surface: _largerPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _play(tester, size: _largerPhone, textScale: 2),
  );

  testGolden(
    '#510 G-4: a title longer than 2 lines ends in an ellipsis',
    goldenFile: 'goldens/timer_title_cut_off.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _play(tester, title: veryLongTitle),
  );

  testGolden(
    '#510 G-5: the menu open over a 2-line title',
    goldenFile: 'goldens/timer_title_menu_open.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) async {
      await _play(tester);
      await openEndMenu(tester);
    },
  );

  testGolden(
    '#510 AC-4: finished at 2x under a 2-line title, the lines scale down '
    'around the check',
    goldenFile: 'goldens/timer_title_finished_2x.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => showCompactTimer(
      tester,
      textScale: 2,
      movie: longestDescribed(title: 'The Blair Witch Project'),
      second: 180,
    ),
  );
}
