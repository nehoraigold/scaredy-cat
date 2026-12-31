import 'package:flutter_test/flutter_test.dart';

import '../../composition_root/restoring_app.dart';
import '../../fakes/scare_at.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';

final _movie = movieWithScaresAt(
  'The Haunting',
  [seconds(90), seconds(150)],
  runtime: seconds(240),
  description: goldenScareDescription,
);

/// Launches the app 20 s after [_movie] was saved at 0:28.
Future<void> _launch(WidgetTester tester, {required bool isPlaying}) async {
  final app = RestoringApp(movies: [_movie]);
  await app.save(
    movieId: _movie.id,
    position: seconds(28),
    isPlaying: isPlaying,
  );
  await app.launch(tester, away: seconds(20));
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#402 AC-37: a restored playing movie opens on its timer, with Back',
    goldenFile: 'goldens/restored_timer_playing_1x.png',
    pumpState: (tester) => _launch(tester, isPlaying: true),
  );

  testGolden(
    '#402 AC-38: a restored paused movie opens on its timer, with Back',
    goldenFile: 'goldens/restored_timer_paused_1x.png',
    pumpState: (tester) => _launch(tester, isPlaying: false),
  );
}
