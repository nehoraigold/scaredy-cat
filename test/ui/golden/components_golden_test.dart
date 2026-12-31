import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(360, 160);

final _cases = <String, (Widget, double)>{
  'primary_action_button': (
    PrimaryActionButton(label: 'Start movie', onPressed: () {}),
    1.0,
  ),
  'primary_action_button_disabled': (
    const PrimaryActionButton(label: 'Start movie', onPressed: null),
    1.0,
  ),
  'primary_action_button_2x': (
    PrimaryActionButton(label: 'Start movie', onPressed: () {}),
    2.0,
  ),
  'secondary_action_button': (
    SecondaryActionButton(
      label: 'Test warnings',
      glyph: AppGlyph.vibrate,
      onPressed: () {},
    ),
    1.0,
  ),
  'secondary_action_button_disabled': (
    const SecondaryActionButton(
      label: 'Test warnings',
      glyph: AppGlyph.vibrate,
      onPressed: null,
    ),
    1.0,
  ),
  'secondary_action_button_in_card': (
    SecondaryActionButton(
      label: 'I felt it',
      size: SecondaryActionSize.inCard,
      onPressed: () {},
    ),
    1.0,
  ),
  'playback_control_playing': (
    PlaybackControl(isPlaying: true, onPressed: () {}),
    1.0,
  ),
  'playback_control_paused': (
    PlaybackControl(isPlaying: false, onPressed: () {}),
    1.0,
  ),
  'app_header': (const AppHeader(), 1.0),
};

Widget _padded(Widget component) => Padding(
  padding: const EdgeInsets.all(AppSpacing.screenEdge),
  child: Center(child: component),
);

void main() {
  for (final MapEntry(key: name, value: (component, scale)) in _cases.entries) {
    testGolden(
      'AC-19 (#51): $name',
      goldenFile: 'goldens/components/$name.png',
      surface: _surfaceSize,
      pumpState: (tester) =>
          tester.pumpWidget(GoldenFrame(_padded(component), textScale: scale)),
    );
  }
}
