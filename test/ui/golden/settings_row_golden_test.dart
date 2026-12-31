import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(360, 160);

// Tall enough for the long title at 2x, which wraps to several lines.
const _tallSurfaceSize = Size(360, 400);
const _switchSurfaceSize = Size(120, 72);
const _title = 'Example setting';
const _help = 'One line of muted help text';

/// A switch row in a one-row card, as a section draws it.
Widget _row({
  required bool value,
  String title = _title,
  String? helpText = _help,
}) => DividedCard(
  children: [
    SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: value,
      onChanged: (_) {},
    ),
  ],
);

final _cases = <String, (Widget, double, Size)>{
  'settings_row_on': (_row(value: true), 1.0, _surfaceSize),
  'settings_row_off': (_row(value: false), 1.0, _surfaceSize),
  'settings_row_no_help_on': (
    _row(value: true, helpText: null),
    1.0,
    _surfaceSize,
  ),
  'settings_row_no_help_off': (
    _row(value: false, helpText: null),
    1.0,
    _surfaceSize,
  ),
  'settings_row_long_title_2x': (
    _row(
      value: true,
      title: 'A long setting title that wraps onto a second line',
    ),
    2.0,
    _tallSurfaceSize,
  ),
  'settings_switch_on': (
    const SettingsSwitch(value: true),
    1.0,
    _switchSurfaceSize,
  ),
  'settings_switch_off': (
    const SettingsSwitch(value: false),
    1.0,
    _switchSurfaceSize,
  ),
};

Widget _padded(Widget component) => Padding(
  padding: const EdgeInsets.all(AppSpacing.screenEdge),
  child: Center(child: component),
);

void main() {
  for (final MapEntry(key: name, value: (component, scale, surface))
      in _cases.entries) {
    testGolden(
      '${name.startsWith('settings_switch') ? 'AC-6' : 'AC-1'}: $name',
      goldenFile: 'goldens/components/$name.png',
      surface: surface,
      pumpState: (tester) =>
          tester.pumpWidget(GoldenFrame(_padded(component), textScale: scale)),
    );
  }
}
