import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_color_scheme.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../settings/display_motion_harness.dart';
import 'sort_filter_harness.dart';

const _plain = AppSurfaceColors.secondaryFill;
final _selected = AppColorScheme.dark.primary;

/// The fill drawn now behind the pill labeled [label].
Color _fillOf(WidgetTester tester, String label) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(of: pillFor(label), matching: find.byType(DecoratedBox))
        .first,
  );
  return (box.decoration as BoxDecoration).color!;
}

/// Opens the sheet, taps a pill and closes the sheet, each in one frame.
Future<void> _expectEverythingCuts(WidgetTester tester) async {
  await tester.tap(sortFilterButton);
  await tester.pump();
  final top = tester.getTopLeft(sortFilterSheet).dy;
  expect(tester.hasRunningAnimations, isFalse);

  await tester.tap(pillFor('2010s'));
  await tester.pump();
  expect(_fillOf(tester, '2010s'), _selected);
  expect(_fillOf(tester, 'Any time'), _plain);
  expect(tester.getTopLeft(sortFilterSheet).dy, top);

  await tester.tap(showMoviesButton);
  await tester.pump();
  expect(sortFilterSheet, findsNothing);
}

void main() {
  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#364 AC-56: with $name the sheet and the pills change at '
        'once', (tester) async {
      useReduceMotionSetting(tester, setting);
      await pumpSortFilterApp(tester);

      await _expectEverythingCuts(tester);
    });
  }

  testWidgets("#364 AC-56: with the app's own Reduce motion on, the sheet and "
      'the pills change at once', (tester) async {
    await pumpSortFilterApp(tester);
    await preferenceOf(tester).choose(value: true);
    await tester.pump();

    await _expectEverythingCuts(tester);
  });

  testWidgets('#364 AC-56: otherwise the fill fades over quick', (
    tester,
  ) async {
    await pumpSortFilterApp(tester);
    await openSortFilter(tester);

    await tester.tap(pillFor('2010s'));
    await tester.pump();
    expect(_fillOf(tester, '2010s'), _plain);

    await tester.pump(AppMotion.quick ~/ 2);
    expect(_fillOf(tester, '2010s'), isNot(anyOf(_plain, _selected)));

    await tester.pump(AppMotion.quick ~/ 2);
    expect(_fillOf(tester, '2010s'), _selected);
    await tester.pumpAndSettle();
  });
}
