import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'component_harness.dart';

const _title = 'Dim the screen';
const _thumbOff = 3.0;
const _thumbOn = 21.0;

final _track = find.descendant(
  of: find.byType(SettingsSwitch),
  matching: find.byType(AnimatedContainer),
);
final _thumb = find
    .descendant(of: _track, matching: find.byType(Container))
    .last;

/// A switch row that flips its own value, recording each value it reports.
Future<List<bool>> _pumpRow(WidgetTester tester) async {
  final reported = <bool>[];
  var value = false;
  await pumpComponent(
    tester,
    StatefulBuilder(
      builder: (context, setState) => SettingsSwitchRow(
        title: _title,
        value: value,
        onChanged: (next) {
          reported.add(next);
          setState(() => value = next);
        },
      ),
    ),
  );
  return reported;
}

double _thumbOffset(WidgetTester tester) =>
    tester.getTopLeft(_thumb).dx - tester.getTopLeft(_track).dx;

Color _trackFill(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.descendant(of: _track, matching: find.byType(Container)).first,
  );
  return (container.decoration! as BoxDecoration).color!;
}

ColorScheme _colors(WidgetTester tester) =>
    appTheme(tester, find.byType(SettingsSwitch)).colorScheme;

Future<void> _toggle(WidgetTester tester) async {
  await tester.tap(find.text(_title));
  await tester.pump();
}

void main() {
  testWidgets('AC-3a: the thumb slides and the track color fades over '
      'quick', (tester) async {
    await _pumpRow(tester);
    final colors = _colors(tester);

    await _toggle(tester);
    await tester.pump(AppMotion.quick ~/ 2);
    expect(_thumbOffset(tester), inExclusiveRange(_thumbOff, _thumbOn));
    final fill = _trackFill(tester);
    expect(fill, isNot(colors.outline));
    expect(fill, isNot(colors.primary));

    await tester.pump(AppMotion.quick ~/ 2);
    expect(_thumbOffset(tester), _thumbOn);
    expect(_trackFill(tester), colors.primary);
  });

  testWidgets('AC-3b: the value is reported on the tap frame and a tap '
      'mid-slide toggles back', (tester) async {
    final reported = await _pumpRow(tester);

    await _toggle(tester);
    expect(reported, [true]);
    await tester.pump(AppMotion.quick ~/ 2);

    await _toggle(tester);
    expect(reported, [true, false]);
    await tester.pumpAndSettle();
    expect(_thumbOffset(tester), _thumbOff);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-5c: with $name the thumb and track are final in one '
        'frame', (tester) async {
      useReduceMotionSetting(tester, setting);
      await _pumpRow(tester);

      await _toggle(tester);

      expect(_thumbOffset(tester), _thumbOn);
      expect(_trackFill(tester), _colors(tester).primary);
    });
  }
}
