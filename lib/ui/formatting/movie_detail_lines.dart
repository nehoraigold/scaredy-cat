import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/formatting/describe_duration.dart';
import 'package:scaredy_cat/ui/formatting/detail_separator.dart';
import 'package:scaredy_cat/ui/formatting/format_runtime.dart';
import 'package:scaredy_cat/ui/formatting/movie_detail_line.dart';

/// Builds the detail lines shown under a movie's title: year and runtime,
/// then the director. A missing detail is left out, and so is an empty line.
abstract final class MovieDetailLines {
  static const directedByPrefix = 'Directed by ';

  static List<MovieDetailLine> of(Movie movie) {
    return [
      ?_yearAndRuntime(movie.year, _wholeMinutes(movie.runtime)),
      ?_directedBy(movie.director),
    ];
  }

  static MovieDetailLine? _directedBy(String? director) {
    if (director == null) return null;
    final text = '$directedByPrefix$director';
    return MovieDetailLine(visible: text, spoken: text);
  }

  static MovieDetailLine? _yearAndRuntime(String? year, Duration? runtime) {
    if (year == null && runtime == null) return null;
    final visible = [?year, if (runtime != null) formatRuntime(runtime)];
    final spoken = [?year, if (runtime != null) describeDuration(runtime)];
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
