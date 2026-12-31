import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_line.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(360, 240);
const _white = Color(0xFFFFFFFF);

Widget _row(String text) => SizedBox(
  height: 70,
  child: Padding(
    padding: const EdgeInsetsDirectional.only(start: 18),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(text),
    ),
  ),
);

final _cases = <String, Widget>{
  'app_card': const AppCard(child: SizedBox(height: 120)),
  'divided_card_vertical': DividedCard(
    dividerIndent: 18,
    children: [_row('Hereditary'), _row('The Conjuring')],
  ),
  'divided_card_horizontal': DividedCard(
    axis: Axis.horizontal,
    children: [
      for (final label in ['Total', 'Major', 'Minor'])
        SizedBox(height: 80, child: Center(child: Text(label))),
    ],
  ),
  'screen_header': const ScreenHeader(
    title: 'Hereditary',
    details: [
      MovieDetailLine(visible: '2018 · 2 h 7 min', spoken: ''),
      MovieDetailLine(visible: 'Directed by Ari Aster', spoken: ''),
    ],
  ),
  'primary_action_button_play': PrimaryActionButton(
    label: 'Watch Movie',
    glyph: AppGlyph.play,
    onPressed: () {},
  ),
  'secondary_action_button_plain': SecondaryActionButton(
    label: 'Stop and watch this one',
    onPressed: () {},
  ),
  'glyphs_back_play': const Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 24,
    children: [
      GlyphIcon(AppGlyph.back, color: _white, size: Size.square(96)),
      GlyphIcon(AppGlyph.play, color: _white, size: Size.square(80)),
      GlyphIcon(
        AppGlyph.play,
        color: _white,
        size: Size.square(AppSizes.buttonIcon),
      ),
    ],
  ),
};

Widget _padded(Widget component) => ScreenBackground(
  child: Padding(
    padding: const EdgeInsets.all(AppSpacing.screenEdge),
    child: Align(alignment: Alignment.topCenter, child: component),
  ),
);

void main() {
  for (final MapEntry(key: name, value: component) in _cases.entries) {
    testGolden(
      '#217 AC-4, AC-7, AC-8: $name',
      goldenFile: 'goldens/components/$name.png',
      surface: _surfaceSize,
      pumpState: (tester) => tester.pumpWidget(GoldenFrame(_padded(component))),
    );
  }
}
