import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/movie_builder.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(360, 240);

final _alien = buildMovie(title: 'Alien', year: '1979');
final _jaws = buildMovie(title: 'Jaws', year: '1975');

/// Its title wraps at 1x and at 2x.
final _longTitle = buildMovie(
  title: 'The Texas Chain Saw Massacre: The Beginning',
  year: '2006',
);

/// The text scale and the surface height that shows both card edges at it.
const _wrappedCases = <String, ({double textScale, double height})>{
  '1x': (textScale: 1, height: 240),
  '2x': (textScale: 2, height: 440),
};

DividedCard _card(List<Movie> movies) => DividedCard(
  dividerIndent: AppSpacing.rowStart,
  children: [
    for (final movie in movies)
      MovieRow(movie: movie, showsScareCount: true, onTap: () {}),
  ],
);

final _cases = <String, Widget>{
  'movie_rows': _card([_alien, _jaws]),
  'glyph_row_chevron': Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 24,
    children: [
      GlyphIcon(
        AppGlyph.rowChevron,
        color: AppLook.standard.surface.chevron,
        size: const Size(54, 90),
      ),
      GlyphIcon(
        AppGlyph.rowChevron,
        color: AppLook.standard.surface.chevron,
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

  for (final MapEntry(key: scaleName, value: (:textScale, :height))
      in _wrappedCases.entries) {
    testGolden(
      '#467 AC-13: a wrapped first title at text scale $scaleName',
      goldenFile: 'goldens/components/movie_rows_wrapped_$scaleName.png',
      surface: Size(_surfaceSize.width, height),
      pumpState: (tester) => tester.pumpWidget(
        GoldenFrame(_padded(_card([_longTitle, _jaws])), textScale: textScale),
      ),
    );
  }
}
