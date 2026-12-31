import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../screens/bottom_fade_harness.dart';
import '../screens/compact_timer_harness.dart';
import '../screens/dot_drag_harness.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/timer_fade_harness.dart';
import '../timer_harness.dart';
import 'golden_scare_description.dart';

const _longTitle = 'The Texas Chainsaw Massacre: The Beginning';

/// How far a swipe goes: more than there ever is to scroll.
const _swipe = Offset(0, 300);

void _expectLastLineShows(WidgetTester tester) {
  expect(dialFade, findsNothing);
  expect(
    lastDescriptionLine(tester).bottom,
    lessThanOrEqualTo(tester.getRect(dialArea).bottom),
  );
}

// Lives here for this folder's real fonts: the placeholder test font is far
// wider, so it wraps the descriptions more.
void main() {
  for (final width in [360.0, 320.0]) {
    for (final title in [compactTitle, _longTitle]) {
      testWidgets('#476 AC-1: at 1.3x and $width wide, "$title" shows the '
          'whole description, unscrolled', (tester) async {
        await showCompactTimer(
          tester,
          width: width,
          textScale: 1.3,
          movie: longestDescribed(title: title),
        );

        expectDialFits(tester);
        expect(find.text(longestBundledDescription), findsOneWidget);
      });
    }

    testWidgets('#476 AC-2: at 2x and $width wide, the first line shows clear '
        'of the fade, unscrolled', (tester) async {
      await showCompactTimer(tester, width: width, textScale: 2);

      expect(topBlockPosition(tester).pixels, 0);
      expectDescriptionShows(tester, textScale: 2);
    });

    testWidgets('#476: at 2x and $width wide, under a title of short words, '
        'the whole first line shows, fading', (tester) async {
      await showCompactTimer(
        tester,
        width: width,
        textScale: 2,
        movie: longestDescribed(title: 'Jaws'),
      );

      expectDialFades(tester);
      final line = firstDescriptionLine(tester);
      expect(line.bottom, lessThan(tester.getRect(dialArea).bottom));
      expect(line.top, lessThan(fadeRectIn(tester, dialArea).top));
    });

    testWidgets('#476 AC-3: at 2x and $width wide, a swipe from the '
        'description reaches its last line, and one back returns', (
      tester,
    ) async {
      // The dot is at the bottom of the ring, right above the description.
      final app = await showCompactTimer(
        tester,
        width: width,
        textScale: 2,
        movie: movieOfScares([
          (120, longestBundledDescription, JumpScareType.major),
        ], title: compactTitle),
        second: 90,
      );
      final header = tester.getRect(find.byType(ScreenHeader));
      final controls = tester.getRect(bottomBlock);
      void expectOnlyScrolled() {
        expectNotHeld(tester);
        expect(app.clock.elapsed, seconds(90));
        expect(find.text('Elapsed 0:01:30'), findsOneWidget);
        expect(tester.getRect(find.byType(ScreenHeader)), header);
        expect(tester.getRect(bottomBlock), controls);
      }

      await tester.dragFrom(firstDescriptionLine(tester).center, -_swipe);
      await tester.pumpAndSettle();
      _expectLastLineShows(tester);
      expectOnlyScrolled();

      await tester.dragFrom(firstDescriptionLine(tester).center, _swipe);
      await tester.pumpAndSettle();
      expectDescriptionShows(tester, textScale: 2);
      expectOnlyScrolled();
    });
  }

  for (final textScale in [1.3, 2.0]) {
    testWidgets('#476 AC-4: at ${textScale}x the description shows while '
        'paused and on "Jump scare now"', (tester) async {
      final app = await showCompactTimer(tester, textScale: textScale);

      await tapPlaybackControl(tester);
      expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
      expectDescriptionShows(tester, textScale: textScale);

      await tapPlaybackControl(tester);
      await tickToSecond(tester, app, 25);
      expect(find.text(PlaybackPhaseLabel.imminent), findsOneWidget);
      expectDescriptionShows(tester, textScale: textScale);
    });

    testWidgets('#476 AC-4: at ${textScale}x under Major only the description '
        'of the next major scare shows', (tester) async {
      await showCompactTimer(
        tester,
        textScale: textScale,
        majorOnly: true,
        movie: movieOfScares([
          (20, doorSlams, JumpScareType.minor),
          (30, longestBundledDescription, JumpScareType.major),
        ], title: compactTitle),
      );

      expect(find.text(longestBundledDescription), findsOneWidget);
      expectDescriptionShows(tester, textScale: textScale);
    });

    testWidgets('#476 AC-4: at ${textScale}x the description of a scare of '
        'unknown type shows', (tester) async {
      await showCompactTimer(
        tester,
        textScale: textScale,
        movie: movieOfScares([
          (30, longestBundledDescription, JumpScareType.unknown),
        ], title: compactTitle),
      );

      expectDescriptionShows(tester, textScale: textScale);
    });
  }

  testWidgets('#476 AC-18: at 3x the description can be scrolled to its end, '
      'with no layout errors', (tester) async {
    await showCompactTimer(tester, textScale: 3);

    for (final width in [360.0, 320.0]) {
      await showOn(tester, Size(width, 640), textScale: 3);
      expectDialFades(tester);

      await scrollDial(tester, toEnd: true);
      _expectLastLineShows(tester);
      expect(tester.takeException(), isNull);
      await scrollDial(tester, toEnd: false);
    }
  });
}
