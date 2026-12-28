import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/scare_at.dart';
import '../navigation/now_playing_slot_motion_harness.dart';
import 'movie_fade_harness.dart';

const _phone = Size(360, 640);
const _frames = 6;

/// Pumps the whole bar animation frame by frame, checking each frame that
/// the fade is exactly the bar area, and returns the heights seen.
Future<List<double>> _followFade(WidgetTester tester) async {
  final heights = <double>[];
  for (var frame = 0; frame <= _frames; frame++) {
    expect(
      fadeRect(tester).height,
      moreOrLessEquals(bodyBottomPadding(tester)),
    );
    heights.add(fadeRect(tester).height);
    await tester.pump(AppMotion.fade ~/ _frames);
  }
  await tester.pumpAndSettle();
  return heights;
}

/// True when the heights move one way only, with no step back.
bool _isMonotonic(List<double> heights) {
  final rising = [...heights]..sort();
  return _sameAs(heights, rising) || _sameAs(heights, rising.reversed);
}

bool _sameAs(List<double> a, Iterable<double> b) =>
    a.indexed.every((entry) => entry.$2 == b.elementAt(entry.$1));

void main() {
  testWidgets('#294 AC-13: the fade follows the bar out and back in, '
      'frame by frame', (tester) async {
    usePhone(tester, _phone);
    // The short list keeps the fade at the bar area, so only the bar moves it.
    final movie = movieWithScaresAt('Short Film', [seconds(60)]);
    final app = await openLongMovie(tester, barShowing: true, movie: movie);
    final withBar = fadeRect(tester).height;

    await endSession(tester, app);
    final leaving = await _followFade(tester);
    expect(_isMonotonic(leaving), isTrue, reason: '$leaving');
    expect(leaving.last, lessThan(withBar));

    await startSession(tester);
    final entering = await _followFade(tester);
    expect(_isMonotonic(entering), isTrue, reason: '$entering');
    expect(fadeRect(tester).height, withBar);
  });
}
