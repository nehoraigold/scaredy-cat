import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../../fakes/scare_at.dart';
import '../watch_movie.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

/// The Conjuring as the timer mockups draw it: 1:52 long, with a
/// scare at 0:37:06, so 0:36:24 reads 00:42 at 32.5% and 0:36:59 reads 00:07
/// at 33%.
final _conjuring = movieWithScaresAt(
  'The Conjuring',
  [const Duration(minutes: 37, seconds: 6)],
  runtime: const Duration(hours: 1, minutes: 52),
  description: goldenScareDescription,
);

Future<void> _playTo(WidgetTester tester, Movie movie, Duration at) async {
  final app = await pumpMockupPhone(tester, movies: [movie]);
  await app.openMovie(tester, movie.title);
  await watchMovie(tester);
  app.clock.tickAt(at);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#202 AC-14, AC-51: Timer at start, beside the timer_start mockup '
    '(deleted in #204)',
    goldenFile: 'goldens/mockup/timer_start.png',
    surface: mockupPhone,
    pumpState: (tester) => _playTo(tester, mockupHereditary, Duration.zero),
  );

  testGolden(
    '#202 AC-15, AC-51: Timer playing, beside the timer_playing mockup '
    '(deleted in #204)',
    goldenFile: 'goldens/mockup/timer_playing.png',
    surface: mockupPhone,
    pumpState: (tester) =>
        _playTo(tester, _conjuring, const Duration(minutes: 36, seconds: 24)),
  );

  testGolden(
    '#202 AC-16, AC-51: Timer imminent, beside the timer_imminent mockup '
    '(deleted in #204)',
    goldenFile: 'goldens/mockup/timer_imminent.png',
    surface: mockupPhone,
    pumpState: (tester) =>
        _playTo(tester, _conjuring, const Duration(minutes: 36, seconds: 59)),
  );
}
