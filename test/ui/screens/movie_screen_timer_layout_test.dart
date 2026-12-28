import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../large_text_phone.dart';
import 'movie_timer_harness.dart';

final _movie = movieWithScaresAt('The Haunting of Hill House', [
  const Duration(hours: 1, minutes: 30),
]);

const _countdown = '1:29:18';

final _pause = find.byTooltip(PlaybackControl.pauseLabel);

Future<void> _playAt42Seconds(WidgetTester tester) =>
    startTimer(tester, _movie, elapsed: seconds(42));

/// The control can be reached: scrolled into view and hit-testable.
Future<void> _expectControlReachable(WidgetTester tester) async {
  await tester.ensureVisible(_pause);
  await tester.pumpAndSettle();
  await tester.tap(_pause);
  await tester.pump();
  expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
}

/// The countdown is drawn smaller than its natural size.
void _expectCountdownScaledDown(WidgetTester tester) {
  final text = find.text(_countdown);
  final drawn = tester.getRect(text).width;
  final natural = tester.renderObject<RenderBox>(text).size.width;
  expect(drawn, lessThan(natural));
}

void _expectUnscrolledWithControlOnScreen(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  expectNothingScrolls(tester);
  expect(find.byType(PlaybackControl), findsOneWidget);
  expectFullyOnScreen(tester, find.byType(PlaybackControl));
}

void main() {
  testWidgets('#105 AC-5: at 200% text the countdown scales down', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);

    await _playAt42Seconds(tester);

    expect(tester.takeException(), isNull);
    _expectCountdownScaledDown(tester);
    await _expectControlReachable(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('#105 AC-5: at 200 px wide the timer fits', (tester) async {
    useSurface(tester, const Size(200, 640), textScale: 1);

    await _playAt42Seconds(tester);

    expect(tester.takeException(), isNull);
    _expectCountdownScaledDown(tester);
    await _expectControlReachable(tester);
  });

  testWidgets(
    'AC-1: at 2x text, playing, the control is on screen unscrolled',
    (tester) async {
      useSurface(tester, phone);

      await _playAt42Seconds(tester);

      _expectUnscrolledWithControlOnScreen(tester);
      expect(_pause, findsOneWidget);
    },
  );

  testWidgets('AC-2: at 2x text, paused, the control is on screen', (
    tester,
  ) async {
    useSurface(tester, phone);
    await _playAt42Seconds(tester);

    await tester.tap(_pause);
    await tester.pumpAndSettle();

    _expectUnscrolledWithControlOnScreen(tester);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
  });

  testWidgets('AC-5, #202 AC-24, AC-27: at 2x text on 360×640 the header, '
      'ring and h:mm:ss readout fit unscrolled, inside the readout box', (
    tester,
  ) async {
    useSurface(tester, phone);

    await _playAt42Seconds(tester);

    expectNothingScrolls(tester);
    expectFullyOnScreen(tester, find.text(_movie.title));
    expectFullyOnScreen(tester, find.byType(TimerRing));
    final readout = tester.getRect(find.byType(ScareCountdownHero));
    for (final text in [
      find.text(PlaybackPhaseLabel.next),
      find.text(_countdown),
      find.text('Elapsed 0:00:42'),
    ]) {
      final rect = tester.getRect(text);
      expect(readout.intersect(rect), rect, reason: '$text');
    }
    expectFullyOnScreen(tester, bottomBlock);
  });

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('AC-8: at ${scale}x text the control is on screen', (
      tester,
    ) async {
      useSurface(tester, phone, textScale: scale);

      await _playAt42Seconds(tester);

      _expectUnscrolledWithControlOnScreen(tester);
    });
  }
}
