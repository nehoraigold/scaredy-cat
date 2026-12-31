import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector_option.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../press_look_probe.dart';
import '../pressed_fill_probe.dart';
import '../screens/warning_test_harness.dart';
import 'display_motion_harness.dart';

/// Holds [row] and checks that it shows the pressed fill, then returns the
/// press, still down.
Future<TestGesture> _expectFillsWhileHeld(
  WidgetTester tester,
  Finder row,
) async {
  final atRest = await paintedPixels(tester, row);

  final press = await holdAt(tester, tester.getCenter(row));

  final fill = pressedFillIn(row);
  expect(paintedFillColor(tester, fill), AppSurfaceColors.rowPressed);
  expect(await looksLike(tester, row, atRest), isFalse);
  return press;
}

void main() {
  testWidgets('#470 AC-8: Test background warning shows the pressed fill while '
      'held, and its release opens the test once', (tester) async {
    final app = await pumpWarningsFor(tester);

    final press = await _expectFillsWhileHeld(tester, testRow);
    expect(testScreen, findsNothing);
    await release(tester, press);

    expect(testScreen, findsOneWidget);
    await app.systemBack(tester);
    expect(testScreen, findsNothing);
  });

  for (final title in [GeneralArea.title, 'About']) {
    testWidgets('#470 AC-9: the $title row of the Settings menu shows the '
        'pressed fill while held', (tester) async {
      await pumpShippedSettings(tester);

      final row = find.widgetWithText(SettingsAreaRow, title);
      await release(tester, await _expectFillsWhileHeld(tester, row));
    });
  }

  testWidgets('#470 AC-9: a selector option shows the pressed fill while '
      'held', (tester) async {
    await pumpDisplayMotion(tester);

    final option = find.ancestor(
      of: reduceMotionOption(offOption),
      matching: find.byType(ChoiceSelectorOption),
    );
    await release(tester, await _expectFillsWhileHeld(tester, option));
  });
}
