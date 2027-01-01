import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/step_option_marker.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../app_harness.dart';
import '../pressed_fill_probe.dart';
import 'step_picker_harness.dart';
import 'step_picker_slide_harness.dart';

/// Opens the picker of [arrow], lifts the finger, and counts haptics from then
/// on.
Future<void> openPicker(
  WidgetTester tester,
  AppHarness app,
  Finder arrow,
) async {
  await holdArrow(tester, arrow);
  expectOpenOver(tester, arrow);
  app.tapFeedback.reset();
}

/// Puts a new finger down on the open picker's option for [seconds], settles
/// and keeps it there.
Future<TestGesture> pressOption(WidgetTester tester, int seconds) async {
  final finger = await tester.press(stepOption(seconds));
  await tester.pumpAndSettle();
  return finger;
}

/// [expectMarked], and only that option is filled and ringed.
void expectMarkedLook(WidgetTester tester, int? seconds) {
  expectMarked(tester, seconds);
  for (final step in stepsInOrder) {
    final isMarked = step == seconds;
    expect(
      paintedFillColor(tester, pressedFillIn(stepOption(step))).a,
      closeTo(isMarked ? AppSurfaceColors.rowPressed.a : 0, 1e-6),
      reason: 'fill of $step',
    );
    expect(
      _ringColor(tester, step).a,
      closeTo(isMarked ? 1 : 0, 1e-6),
      reason: 'ring of $step',
    );
  }
}

Color _ringColor(WidgetTester tester, int seconds) {
  final marker = find.descendant(
    of: stepOption(seconds),
    matching: find.byType(StepOptionMarker),
  );
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: marker, matching: find.byType(DecoratedBox)).first,
  );
  return ((box.decoration as BoxDecoration).border! as Border).top.color;
}
