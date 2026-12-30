import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/adjust_time_button.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import 'movie_timer_harness.dart';

/// The movie "ends" at its last scare, 2:00.
final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

final _buttons = find.byType(AdjustTimeButton);
final _control = find.byType(PlaybackControl);

List<Rect> _buttonRects(WidgetTester tester) => [
  for (var i = 0; i < 4; i++) tester.getRect(_buttons.at(i)),
];

List<bool> _enabled(WidgetTester tester) => [
  for (final button in tester.widgetList<AdjustTimeButton>(_buttons))
    button.onPressed != null,
];

void _expectControlsOnScreen(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  expect(_buttons, findsNWidgets(4));
  expectFullyOnScreen(tester, _buttons);
  expectFullyOnScreen(tester, _control);
}

void main() {
  testWidgets('AC-3: at 2x text the row is 2x2 above the control, 48 dp+', (
    tester,
  ) async {
    useSurface(tester, phone);
    await startTimer(tester, _movie, elapsed: seconds(30));

    _expectControlsOnScreen(tester);
    final rects = _buttonRects(tester);
    expect(rects[0].top, rects[1].top);
    expect(rects[2].top, rects[3].top);
    expect(rects[2].top, greaterThan(rects[0].bottom));
    for (final rect in [...rects, tester.getRect(_control)]) {
      expect(rect.width, greaterThanOrEqualTo(48));
      expect(rect.height, greaterThanOrEqualTo(48));
    }
    expect(
      tester.getRect(_control).top,
      greaterThan(tester.getRect(find.byType(AdjustTimeRow)).bottom),
    );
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

    await tester.tap(find.text('+15 s'));
    await tester.pump();
    expect(find.text('Elapsed 0:00:57'), findsOneWidget);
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

  testWidgets('AC-9: at 0:00 and at the end, the right buttons are disabled', (
    tester,
  ) async {
    useSurface(tester, phone);
    final app = await startTimer(tester, _movie, elapsed: Duration.zero);
    expect(_enabled(tester), [false, false, true, true]);
    _expectControlsOnScreen(tester);

    app.clock.tickAt(seconds(120));
    await tester.pumpAndSettle();

    expect(_enabled(tester), [true, true, false, false]);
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
