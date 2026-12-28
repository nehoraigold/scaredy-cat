import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';
import 'package:scaredy_cat/ui/components/screen_background.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(360, 240);

const _alien = Movie(
  id: 'test-alien',
  title: 'Alien',
  year: '1979',
  jumpScares: [],
);
const _jaws = Movie(
  id: 'test-jaws',
  title: 'Jaws',
  year: '1975',
  jumpScares: [],
);

final _cases = <String, Widget>{
  'movie_rows': DividedCard(
    dividerIndent: AppSpacing.rowStart,
    children: [
      for (final movie in [_alien, _jaws]) MovieRow(movie: movie, onTap: () {}),
    ],
  ),
  'glyph_row_chevron': const Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 24,
    children: [
      GlyphIcon(
        AppGlyph.rowChevron,
        color: AppSurfaceColors.chevron,
        size: Size(54, 90),
      ),
      GlyphIcon(
        AppGlyph.rowChevron,
        color: AppSurfaceColors.chevron,
        size: AppSizes.rowChevron,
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
      '#218 AC-2, AC-7: $name',
      goldenFile: 'goldens/components/$name.png',
      surface: _surfaceSize,
      pumpState: (tester) => tester.pumpWidget(GoldenFrame(_padded(component))),
    );
  }
}
