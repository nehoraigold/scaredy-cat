import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../app_harness.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/timer_fade_harness.dart';
import 'golden_scare_description.dart';

const _oneLineTitle = 'The Haunting';
const _twoLineTitle = 'The Texas Chainsaw Massacre';

/// Plays a movie titled [title] on 360×640 to 10 s, 20 s before a scare
/// with [description].
Future<AppHarness> _play(
  WidgetTester tester, {
  required String title,
  required bool bars,
  String description = longestBundledDescription,
  bool spoilerFree = false,
  double textScale = 1,
}) async {
  final app = await startTimerAt(
    tester,
    10,
    movie: movieOfScares([
      (30, description, JumpScareType.major),
    ], title: title),
    spoilerFree: spoilerFree,
  );
  if (bars) fakeSystemBars(tester);
  useSurface(tester, phone, textScale: textScale);
  await tester.pumpAndSettle();
  return app;
}

/// Everything fits, and the longest description shows to its last word.
void _expectDescriptionInFull(WidgetTester tester) {
  expectDialFits(tester);
  expect(find.text(longestBundledDescription), findsOneWidget);
}

// Lives here for this folder's real fonts: the placeholder test font is far
// wider, so it wraps the descriptions and the buttons' labels more.
void main() {
  for (final bars in [false, true]) {
    for (final title in [_oneLineTitle, _twoLineTitle]) {
      testWidgets('#460 AC-1: "$title" with ${bars ? 'both' : 'no'} bars '
          'shows the longest description in full, unscrolled', (tester) async {
        await _play(tester, title: title, bars: bars);

        _expectDescriptionInFull(tester);
      });
    }
  }

  testWidgets('#460 AC-2: paused and on "Jump scare now" the longest '
      'description still shows in full', (tester) async {
    final app = await _play(tester, title: _twoLineTitle, bars: true);

    await tester.tap(find.byType(PlaybackControl));
    await tester.pumpAndSettle();
    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    _expectDescriptionInFull(tester);

    await tester.tap(find.byType(PlaybackControl));
    await tickToSecond(tester, app, 25);
    expect(find.text(PlaybackPhaseLabel.imminent), findsOneWidget);
    _expectDescriptionInFull(tester);
  });

  for (final (reason, description, spoilerFree) in [
    ('spoiler-free on', longestBundledDescription, true),
    ('a blank description', ' ', false),
  ]) {
    testWidgets('#460 AC-6: at 2x with both bars and $reason, empty space '
        'neither scrolls nor dims the ring', (tester) async {
      await _play(
        tester,
        title: _oneLineTitle,
        bars: true,
        description: description,
        spoilerFree: spoilerFree,
        textScale: 2,
      );

      expectDialFits(tester);
    });
  }

  for (final (title, bars, side) in [
    (_oneLineTitle, false, 320),
    (_oneLineTitle, true, 320),
    (_twoLineTitle, false, 320),
    (_twoLineTitle, true, 306),
  ]) {
    testWidgets('#460 AC-12: "$title" with ${bars ? 'both' : 'no'} bars has a '
        'ring $side wide, as large as fits', (tester) async {
      await _play(tester, title: title, bars: bars);

      final ring = tester.getRect(find.byType(TimerRing));
      expect(ring.width, closeTo(side, 1));
      expect(ring.height, ring.width);
      expect(
        ring.top - tester.getRect(dialArea).top,
        greaterThanOrEqualTo(AppSpacing.md),
      );
    });
  }
}
