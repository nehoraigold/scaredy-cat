import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';
import 'package:scaredy_cat/domain/movies/sort_filter_choice.dart';

/// The sort and decade the viewer chose for the Movies list, kept while the
/// app runs. A choice that isn't on offer right now stays here, so it applies
/// again once it's back: show `MovieResults.applied`, never this.
class MovieSortFilter extends ChangeNotifier {
  SortFilterChoice _choice = SortFilterChoice.none;

  SortFilterChoice get choice => _choice;

  void chooseSort(MovieSort sort) =>
      _apply(SortFilterChoice(sort: sort, decade: _choice.decade));

  /// Null is any time.
  void chooseDecade(Decade? decade) =>
      _apply(SortFilterChoice(sort: _choice.sort, decade: decade));

  void reset() => _apply(SortFilterChoice.none);

  void _apply(SortFilterChoice choice) {
    if (choice == _choice) return;
    _choice = choice;
    notifyListeners();
  }
}
