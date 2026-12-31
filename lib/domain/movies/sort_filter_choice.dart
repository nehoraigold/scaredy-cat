import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';

/// How the Movies list is sorted, and the release decade it's limited to.
final class SortFilterChoice {
  const SortFilterChoice({this.sort = MovieSort.listOrder, this.decade});

  static const none = SortFilterChoice();

  final MovieSort sort;

  /// Null is any time.
  final Decade? decade;

  bool get isNone => this == none;

  @override
  bool operator ==(Object other) =>
      other is SortFilterChoice && other.sort == sort && other.decade == decade;

  @override
  int get hashCode => Object.hash(sort, decade);
}
