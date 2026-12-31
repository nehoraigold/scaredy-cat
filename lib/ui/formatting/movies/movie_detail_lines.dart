import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/formatting/durations/describe_duration.dart';
import 'package:scaredy_cat/ui/formatting/movies/format_runtime.dart';
import 'package:scaredy_cat/ui/formatting/movies/genre_names.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_line.dart';
import 'package:scaredy_cat/ui/formatting/movies/rating_label.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';

/// Builds the detail lines shown under a movie's title: year, runtime and
/// age rating, then the director, then the genres. A missing detail is left
/// out, and so is an empty line.
abstract final class MovieDetailLines {
  static const directedByPrefix = 'Directed by ';

  static List<MovieDetailLine> of(Movie movie) {
    final genres = GenreNames.of(movie.genres);
    return [
      ?_yearRuntimeAndRating(movie),
      ?_directedBy(movie.director),
      ?_joined(visible: genres, spoken: genres),
    ];
  }

  static MovieDetailLine? _directedBy(String? director) {
    if (director == null) return null;
    final text = '$directedByPrefix$director';
    return MovieDetailLine(visible: text, spoken: text);
  }

  static MovieDetailLine? _yearRuntimeAndRating(Movie movie) {
    final Movie(:year, :certification) = movie;
    final runtime = _wholeMinutes(movie.runtime);
    final rating = certification == null ? null : RatingLabel.of(certification);
    return _joined(
      visible: [?year, if (runtime != null) formatRuntime(runtime), ?rating],
      spoken: [?year, if (runtime != null) describeDuration(runtime), ?rating],
    );
  }

  /// One line from its parts, or null when there are none.
  static MovieDetailLine? _joined({
    required List<String> visible,
    required List<String> spoken,
  }) {
    if (visible.isEmpty) return null;
    return MovieDetailLine(
      visible: visible.join(DetailSeparator.visible),
      spoken: spoken.join(DetailSeparator.spoken),
    );
  }

  /// Null when [runtime] is missing or under 1 minute.
  static Duration? _wholeMinutes(Duration? runtime) {
    final minutes = runtime?.inMinutes ?? 0;
    return minutes < 1 ? null : Duration(minutes: minutes);
  }
}
