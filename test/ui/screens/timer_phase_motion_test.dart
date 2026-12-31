import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/scare_at.dart';
import '../find_glyph.dart';
import '../navigation/screen_slide_harness.dart';
import 'timer_phase_motion_harness.dart';

final _backToMovies = find.text(MovieTimerLayout.backToMoviesLabel);

/// Expects [leaving] and [entering] both shown mid-fade, the one falling and
/// the other rising.
void _expectCrossFading(
  WidgetTester tester, {
  required Finder leaving,
  required Finder entering,
}) {
  expect(leaving, findsOneWidget);
  expect(entering, findsOneWidget);
  expect(isStrictlyBetween(fadeOpacity(tester, leaving), 0, 1), isTrue);
  expect(isStrictlyBetween(fadeOpacity(tester, entering), 0, 1), isTrue);
}

void main() {
  testWidgets('AC-18: pause and resume cross-fade the label over fade', (
    tester,
  ) async {
    await startTimer(tester);

    await tapToMidFade(tester, pauseControl, halfFade);
    _expectCrossFading(tester, leaving: nextLabel, entering: pausedLabel);
    await tester.pumpAndSettle();
    expect(nextLabel, findsNothing);
    expect(pausedLabel, findsOneWidget);

    await tapToMidFade(tester, playControl, halfFade);
    _expectCrossFading(tester, leaving: pausedLabel, entering: nextLabel);
    await tester.pumpAndSettle();
    expect(pausedLabel, findsNothing);
  });

  testWidgets('AC-18, AC-20: finishing cross-fades the label and the bottom '
      'block', (tester) async {
    final app = await startTimer(tester);

    app.clock.tickAt(seconds(200));
    await tester.pump();
    await tester.pump(halfFade);
    _expectCrossFading(tester, leaving: nextLabel, entering: finishedLabel);
    final controls = find.byType(MovieTimerControls);
    _expectCrossFading(tester, leaving: controls, entering: _backToMovies);

    await tester.pumpAndSettle();
    expect(controls, findsNothing);
    expect(nextLabel, findsNothing);
  });

  testWidgets('AC-19: the glyph cross-fades while the tooltip, which screen '
      'readers announce, switches at once', (tester) async {
    await startTimer(tester);

    await tester.tap(pauseControl);
    await tester.pump();
    expect(playControl, findsOneWidget);
    expect(pauseControl, findsNothing);

    await tester.pump(halfFade);
    _expectCrossFading(
      tester,
      leaving: findGlyph(AppGlyph.pause),
      entering: findGlyph(AppGlyph.play),
    );
    await tester.pumpAndSettle();
    expect(findGlyph(AppGlyph.pause), findsNothing);
  });

  testWidgets('AC-21: counting to "Jump scare now" is a cut', (tester) async {
    final app = await startTimer(tester);

    app.clock.tickAt(seconds(51));
    await tester.pump();

    expect(imminentLabel, findsOneWidget);
    expect(nextLabel, findsNothing);
  });

  testWidgets('AC-23: rapid toggling ends on the last state with one label', (
    tester,
  ) async {
    final app = await startTimer(tester);
    for (final control in [pauseControl, playControl, pauseControl]) {
      await tester.tap(control);
      await tester.pump(AppMotion.fade ~/ 3);
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(app.clock.isRunning, isFalse);
    expect(pausedLabel, findsOneWidget);
    expect(nextLabel, findsNothing);
    expect(findGlyph(AppGlyph.play), findsOneWidget);
  });

  for (final scare in [60, 120]) {
    testWidgets('AC-24: pausing exactly at the scare at ${scare}s leaves the '
        'label and glyph matching the clock', (tester) async {
      final app = await startTimer(tester);
      app.clock.tickAt(seconds(scare));
      await tester.pumpAndSettle();

      await tester.tap(pauseControl);
      await tester.pumpAndSettle();

      expect(app.clock.isRunning, isFalse);
      expect(pausedLabel, findsOneWidget);
      expect(findGlyph(AppGlyph.play), findsOneWidget);
      expect(findGlyph(AppGlyph.pause), findsNothing);
    });
  }
}
