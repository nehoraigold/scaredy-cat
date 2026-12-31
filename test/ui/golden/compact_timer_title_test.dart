import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../drawn_text.dart';
import '../navigation/shared_header_harness.dart' show headerTitle;
import '../screens/compact_timer_harness.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/timer_fade_harness.dart';

/// Wider than the header at its normal size.
const _longWord = 'Supercalifragilisticexpialidocious';

/// The title is on one line, with nothing cut off or broken.
void _expectTitleWhole() {
  expect(lineCount(drawnTitle()), 1);
  expect(drawnTitle().didExceedMaxLines, isFalse);
}

// Lives here for this folder's real fonts, which decide what fits.
void main() {
  for (final width in [360.0, 320.0]) {
    for (final title in shortTitles) {
      testWidgets('#492 AC-1: at 2x and $width wide, under "$title", the '
          'first line shows clear of the fade, unscrolled', (tester) async {
        final app = await showCompactTimer(
          tester,
          width: width,
          textScale: 2,
          movie: longestDescribed(title: title),
          second: 0,
        );

        for (final second in [0, 10]) {
          await tickToSecond(tester, app, second);
          expect(topBlockPosition(tester).pixels, 0);
          expectDescriptionShows(tester, textScale: 2);
        }
      });

      testWidgets('#492 AC-3: at 2x and $width wide, under "$title", a '
          'one-word description shows in full with no fade', (tester) async {
        await showCompactTimer(
          tester,
          width: width,
          textScale: 2,
          movie: movieOfScares([
            (30, 'Boo', JumpScareType.major),
          ], title: title),
        );

        expect(find.text('Boo'), findsOneWidget);
        expectDialFits(tester);
      });

      testWidgets('#492 AC-4: at 2x and $width wide, "$title" shows whole on '
          'one line', (tester) async {
        await showCompactTimer(
          tester,
          width: width,
          textScale: 2,
          movie: longestDescribed(title: title),
        );

        _expectTitleWhole();
      });
    }
  }

  testWidgets('#492 AC-10: at 2x a long title takes one line and ends in an '
      'ellipsis, and screen readers get all of it as a header', (tester) async {
    final semantics = tester.ensureSemantics();
    await showCompactTimer(
      tester,
      textScale: 2,
      movie: longestDescribed(title: longTitle),
    );

    expect(lineCount(drawnTitle()), 1);
    expect(drawnTitle().didExceedMaxLines, isTrue);
    expect(
      tester.getSemantics(headerTitle),
      isSemantics(label: longTitle, isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('#492 AC-10: at 2x a word too wide for the header shrinks to '
      'fit', (tester) async {
    await showCompactTimer(
      tester,
      textScale: 2,
      movie: longestDescribed(title: _longWord),
    );

    _expectTitleWhole();
    expect(drawnScale(drawnTitle()), lessThan(1));
  });

  testWidgets('#492 AC-12: quick taps across a scare move nothing, and the '
      'first line is clear again before it', (tester) async {
    final app = await showCompactTimer(
      tester,
      textScale: 2,
      movie: longestDescribed(title: 'Jaws'),
      second: 20,
    );
    final ring = ringRect(tester);
    Future<void> forward() => skipBy(tester, 15);
    Future<void> back() => skipBy(tester, -15);
    Future<void> playPause() async {
      await tester.tap(find.byType(PlaybackControl));
      await tester.pump();
    }

    for (final (act, elapsed) in [
      (forward, 35),
      (playPause, 35),
      (back, 20),
      (forward, 35),
      (playPause, 35),
      (back, 20),
    ]) {
      await act();
      expect(app.clock.elapsed, seconds(elapsed));
      expect(ringRect(tester), ring);
      expect(tester.takeException(), isNull);
    }

    await tester.pumpAndSettle();
    expectDescriptionShows(tester, textScale: 2);
  });
}
