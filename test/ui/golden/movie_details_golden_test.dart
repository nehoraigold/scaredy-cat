import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_lines.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/movie_builder.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

/// Tall enough for the long director name to wrap to 3 lines at 2x text.
const _surfaceSize = Size(360, 240);
const _runtime = Duration(hours: 1, minutes: 52);

final _cases = <String, (Movie, double)>{
  'all': (
    buildMovie(year: '1963', runtime: _runtime, director: 'Robert Wise'),
    1.0,
  ),
  'year_only': (buildMovie(year: '1963'), 1.0),
  'runtime_only': (buildMovie(runtime: _runtime), 1.0),
  'director_only': (buildMovie(director: 'Robert Wise'), 1.0),
  'long_director_2x': (
    buildMovie(director: 'Apichatpong Weerasethakul and Guillermo del Toro'),
    2.0,
  ),
};

Widget _padded(Movie movie) => Padding(
  padding: const EdgeInsets.all(AppSpacing.screenEdge),
  child: MovieDetails(MovieDetailLines.of(movie)),
);

void main() {
  for (final MapEntry(key: name, value: (movie, scale)) in _cases.entries) {
    testGolden(
      'AC-18: movie details, $name',
      goldenFile: 'goldens/components/movie_details_$name.png',
      surface: _surfaceSize,
      pumpState: (tester) =>
          tester.pumpWidget(GoldenFrame(_padded(movie), textScale: scale)),
    );
  }
}
