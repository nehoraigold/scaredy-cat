import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/step_picker_harness.dart';
import '../timer_harness.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

/// Like `movie_screen_playing.png`: 23 s in reads 00:42.
final _movie = movieWithScaresAt(
  'The Haunting',
  [seconds(5), seconds(65)],
  runtime: seconds(90),
  description: goldenScareDescription,
);

Future<void> _start(
  WidgetTester tester, {
  int back = 5,
  int forward = 5,
}) async {
  await startWithSteps(
    tester,
    seconds(23),
    back: back,
    forward: forward,
    movie: _movie,
  );
}

void main() {
  for (final (name, arrow) in skipArrows) {
    testGolden(
      '#403 AC-37: the $name picker is open',
      goldenFile: 'goldens/step_picker_$name.png',
      surface: mockupPhone,
      subject: find.byType(MovieScreen),
      pumpState: (tester) async {
        await _start(tester);
        await holdArrow(tester, arrow);
      },
    );
  }

  testGolden(
    '#403 AC-37: paused, with the arrows set to 15 and 30',
    goldenFile: 'goldens/movie_screen_skip_15_and_30.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) async {
      await _start(tester, back: 15, forward: 30);
      await tapPlaybackControl(tester);
    },
  );

  for (final (size, textScale, suffix) in [
    (phone, 1.0, 'small'),
    (phone, 2.0, 'small_2x_text'),
    (const Size(320, 568), 1.0, '320x568'),
  ]) {
    testGolden(
      '#403 AC-37: the back picker is open on $size at ${textScale}x',
      goldenFile: 'goldens/step_picker_$suffix.png',
      subject: find.byType(MovieScreen),
      surface: size,
      pumpState: (tester) async {
        await _start(tester);
        useSurface(tester, size, textScale: textScale);
        await tester.pumpAndSettle();
        await holdArrow(tester, skipBack);
      },
    );
  }
}
