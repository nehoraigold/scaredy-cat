import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/components/skip_button.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import 'movie_timer_harness.dart';

/// The movie "ends" at its last scare, 2:00.
final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

final _arrows = find.byType(SkipButton);
final _control = find.byType(PlaybackControl);

void _expectControlsOnScreen(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  expect(_arrows, findsNWidgets(2));
  expectFullyOnScreen(tester, _arrows);
  expectFullyOnScreen(tester, _control);
}

void main() {
  testWidgets('AC-3: at 2x text the arrows are beside the control, 48 dp+', (
    tester,
  ) async {
    useSurface(tester, phone);
    await startTimer(tester, _movie, elapsed: seconds(30));

    _expectControlsOnScreen(tester);
    final control = tester.getRect(_control);
    for (final arrow in [skipBack, skipForward]) {
      final rect = tester.getRect(arrow);
      expect(rect.center.dy, control.center.dy);
      expect(rect.shortestSide, greaterThanOrEqualTo(48));
    }
    expect(control.shortestSide, greaterThanOrEqualTo(48));
  });

  testWidgets('AC-4: at 2x text both controls work without scrolling', (
    tester,
  ) async {
    useSurface(tester, phone);
    final app = await startTimer(tester, _movie, elapsed: seconds(42));

    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();
    expect(app.clock.isRunning, isFalse);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);

    await skipBy(tester, 5);
    expect(find.text('Elapsed 0:00:47'), findsOneWidget);
    expectRingAndControlsShow(tester);
  });

  testWidgets('AC-6: on a short screen only the top block scrolls', (
    tester,
  ) async {
    await startTimerThenResize(
      tester,
      _movie,
      shortPhone,
      elapsed: seconds(30),
    );
    final before = tester.getRect(bottomBlock);

    await tester.drag(topBlock, const Offset(0, -1000));
    await tester.pumpAndSettle();

    final position = topBlockPosition(tester);
    expect(position.maxScrollExtent, greaterThan(0));
    expect(position.pixels, position.maxScrollExtent);
    expect(tester.getRect(bottomBlock), before);
    expectFullyOnScreen(tester, bottomBlock);
  });

  testWidgets('AC-7: at 2x text in landscape, no layout exception', (
    tester,
  ) async {
    await startTimerThenResize(
      tester,
      _movie,
      landscapePhone,
      elapsed: seconds(30),
    );

    _expectControlsOnScreen(tester);
  });

  testWidgets('AC-9: at 0:00 and at the end, the right arrow is disabled', (
    tester,
  ) async {
    useSurface(tester, phone);
    final app = await startTimer(tester, _movie, elapsed: Duration.zero);
    expect(skipStates(tester), [false, true]);
    _expectControlsOnScreen(tester);

    app.clock.tickAt(seconds(120));
    await tester.pumpAndSettle();

    expect(skipStates(tester), [true, false]);
    _expectControlsOnScreen(tester);
  });

  testWidgets('AC-10: imminent at 2x text, the controls stay on screen', (
    tester,
  ) async {
    useSurface(tester, phone);
    await startTimer(tester, _movie, elapsed: seconds(55));

    expect(find.text(PlaybackPhaseLabel.imminent), findsOneWidget);
    _expectControlsOnScreen(tester);
  });
}
