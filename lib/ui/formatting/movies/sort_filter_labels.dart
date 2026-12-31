import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';
import 'package:scaredy_cat/domain/movies/sort_filter_choice.dart';
import 'package:scaredy_cat/ui/formatting/text/detail_separator.dart';

/// The words for sorting and filtering the Movies list.
abstract final class SortFilterLabels {
  static const anyTime = 'Any time';

  static String sort(MovieSort sort) => switch (sort) {
    MovieSort.listOrder => 'Default',
    MovieSort.title => 'A to Z',
    MovieSort.newest => 'Newest first',
    MovieSort.fewestScares => 'Fewest scares',
  };

  /// Such as "2010s".
  static String decade(Decade decade) => '${decade.firstYear}s';

  /// The parts of [choice] that aren't the default, or null when all are.
  static String? visibleSummary(SortFilterChoice choice) =>
      _summary(choice, DetailSeparator.visible);

  /// [visibleSummary] as screen readers hear it.
  static String? spokenSummary(SortFilterChoice choice) =>
      _summary(choice, DetailSeparator.spoken);

  static String showMovies(int count) =>
      count == 1 ? 'Show 1 movie' : 'Show $count movies';

  static String noMatchFrom(Decade decade) =>
      'No movie from the ${SortFilterLabels.decade(decade)} matches.';

  static String? _summary(SortFilterChoice choice, String separator) {
    if (choice.isNone) return null;
    return [
      if (choice.decade case final chosen?) decade(chosen),
      if (choice.sort != MovieSort.listOrder) sort(choice.sort),
    ].join(separator);
  }
}
