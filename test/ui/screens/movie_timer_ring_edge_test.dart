import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import 'timer_ring_harness.dart';

final _movie = movieWithScaresAt(
  'Two Scares',
  [seconds(60), seconds(120)],
  runtime: seconds(1000),
  description: 'Door slams',
);

final _anyCountdown = inReadout(find.textContaining(RegExp(r'^\d+:\d\d$')));

Future<void> _tickTo(WidgetTester tester, AppHarness app, int second) async {
  app.clock.tickAt(seconds(second));
  await tester.pump();
}

void main() {
  // The countdown rule is unchanged: a scare at exactly 0:00 has already
  // fired when the timer starts, so the dot follows the next one.
  testWidgets('AC-37: a scare at 0:00 leaves an empty ring and the dot on '
      'the countdown\'s signal', (tester) async {
    await startOnMockupPhone(
      tester,
      movieWithScaresAt('Cold Open', [Duration.zero, seconds(5)]),
    );

    expect(tester.takeException(), isNull);
    expect(ringPainter(tester).progress, 0);
    final countdown = timerPlayback(tester).countdown;
    expect(ringPainter(tester).isImminent, countdown?.isImminent ?? false);
    expect(ringPainter(tester).isImminent, isTrue, reason: '5 s away');
  });

  testWidgets('AC-38: paused while imminent, the dot stays lilac, the label '
      'says Paused, and nothing vibrates while paused', (tester) async {
    final app = await startOnMockupPhone(tester, _movie, elapsed: seconds(55));
    final warned = app.alert.warned.length;

    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();
    await _tickTo(tester, app, 70);

    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expect(ringPainter(tester).isImminent, isTrue);
    expect(app.alert.warned, hasLength(warned));
  });

  testWidgets('AC-39: passing the last scare doesn\'t move the ring', (
    tester,
  ) async {
    final app = await startOnMockupPhone(tester, _movie, elapsed: seconds(119));
    final before = ringPainter(tester).progress;

    await _tickTo(tester, app, 121);

    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expect(ringPainter(tester).progress - before, closeTo(2 / 1000, 1e-9));
  });

  // A movie with no scares can't be started (#307), so this starts past the
  // only scare instead.
  testWidgets('AC-40: with every scare passed it says no more warnings, no '
      'number', (tester) async {
    await startOnMockupPhone(
      tester,
      movieWithScaresAt('Quiet', [seconds(0)]),
      elapsed: seconds(1),
    );

    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expect(_anyCountdown, findsNothing);
    expect(find.byType(TimerRing), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-43: no scare count, scare time or runtime is shown', (
    tester,
  ) async {
    await startOnMockupPhone(tester, _movie, elapsed: seconds(30));

    final texts = [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        text.data ?? text.textSpan!.toPlainText(),
    ];
    // Since #72 the countdown's label names "scare", but no count or time.
    final shown = texts.where((text) => text != PlaybackPhaseLabel.next);
    expect(shown.length, texts.length - 1);
    for (final text in shown) {
      expect(text, isNot(contains('scare')), reason: text);
      expect(text, isNot(contains('0:16:40')), reason: 'the runtime');
      expect(text, isNot(contains('0:01:00')), reason: 'a scare time');
    }
  });

  for (final reduceMotion in [false, true]) {
    testWidgets('AC-44: with reduce motion $reduceMotion the ring repaints '
        'each tick and never animates', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reduceMotion);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final app = await startOnMockupPhone(
        tester,
        _movie,
        elapsed: seconds(10),
      );

      await _tickTo(tester, app, 11);

      expect(ringPainter(tester).progress, 11 / 1000);
      expect(tester.binding.hasScheduledFrame, isFalse);
      final number = tester.widget<AnimatedDefaultTextStyle>(
        inReadout(find.byType(AnimatedDefaultTextStyle)),
      );
      expect(number.duration == Duration.zero, reduceMotion);
    });
  }
}
