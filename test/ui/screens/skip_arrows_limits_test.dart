import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../pressed_fill_probe.dart';
import '../record_platform_messages.dart';
import 'skip_arrows_harness.dart';

/// Checks that [arrow] looks and is heard as disabled, and that a tap on it
/// does nothing.
Future<void> _expectDisabled(
  WidgetTester tester,
  AppHarness app,
  Finder arrow, {
  required String label,
}) async {
  final elapsed = app.clock.elapsed;
  final taps = app.tapFeedback.tapCount;
  final announced = recordAnnouncements(tester);

  final press = await tester.press(arrow);
  await tester.pumpAndSettle();
  expect(paintedFillColor(tester, pressedFillIn(arrow)).a, 0);
  await press.up();
  await tester.pumpAndSettle();

  expect(app.clock.elapsed, elapsed);
  expect(app.tapFeedback.tapCount, taps);
  expect(announced, isEmpty);
  T drawn<T extends Widget>() =>
      tester.widget<T>(find.descendant(of: arrow, matching: find.byType(T)));
  expect(drawn<GlyphIcon>().color, AppLook.standard.timer.skipDisabled);
  expect(drawn<Text>().style!.color, AppLook.standard.timer.skipDisabled);
  expect(
    tester.getSemantics(find.bySemanticsLabel(label)),
    isSemantics(
      label: label,
      isButton: true,
      hasEnabledState: true,
      isEnabled: false,
      hasTapAction: false,
    ),
  );
}

void main() {
  final [backLabel, forwardLabel] = skipLabels;

  testWidgets('#505 AC-5: back from 0:03 stops at 0:00:00 and turns off', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(3));
    final announced = recordAnnouncements(tester);

    await tester.tap(skipBack);
    await tester.pump();

    expect(app.clock.elapsed, Duration.zero);
    expect(elapsedLine('0:00:00'), findsOneWidget);
    expect(announced, ['Moved to 0:00:00']);
    expect(app.tapFeedback.tapCount, 1);
    expect(skipStates(tester), [false, true]);
  });

  for (final start in [Duration.zero, const Duration(milliseconds: 600)]) {
    testWidgets('#505 AC-6: at $start back is disabled, until 0:01', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await startSkippingAt(tester, start);

      await _expectDisabled(tester, app, skipBack, label: backLabel);
      expect(isSkipEnabled(tester, skipForward), isTrue);

      app.clock.tickAt(seconds(1));
      await tester.pump();
      expect(skipStates(tester), [true, true]);
      semantics.dispose();
    });
  }

  // AC-7 is in movie_screen_adjust_to_end_test.dart, and so is AC-9.

  testWidgets('#505 AC-8: with no runtime, forward stops at the last scare '
      'without warning or finishing, and back turns it on again', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final app = await startSkippingAt(tester, seconds(115), movie: noRuntime);
    final before = warnings(app);

    await tester.tap(skipForward);
    await tester.pumpAndSettle();

    expect(app.clock.elapsed, seconds(120));
    expect(warnings(app), before);
    expect(find.text(PlaybackPhaseLabel.finished), findsNothing);
    await _expectDisabled(tester, app, skipForward, label: forwardLabel);

    await tester.tap(skipBack);
    await tester.pump();
    expect(app.clock.elapsed, seconds(115));
    expect(skipStates(tester), [true, true]);
    semantics.dispose();
  });

  testWidgets('#505 AC-10: with its only scare at 0:00 and no runtime, both '
      'arrows are disabled at 0:00', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await startSkippingAt(
      tester,
      Duration.zero,
      movie: movieWithScaresAt('Opening', [Duration.zero]),
    );

    await _expectDisabled(tester, app, skipBack, label: backLabel);
    await _expectDisabled(tester, app, skipForward, label: forwardLabel);
    semantics.dispose();
  });

  testWidgets('#505 AC-11: a finger on forward when the clock finishes the '
      'movie does nothing when it lifts', (tester) async {
    final app = await startSkippingAt(tester, seconds(177));
    final announced = recordAnnouncements(tester);
    final finger = await tester.press(skipForward);
    await tester.pump();

    app.clock.tickAt(seconds(180));
    await tester.pump();
    await finger.up();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(app.clock.elapsed, seconds(180));
    expect(elapsedLine('0:03:00'), findsOneWidget);
    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    expect(announced, isEmpty);
  });
}
