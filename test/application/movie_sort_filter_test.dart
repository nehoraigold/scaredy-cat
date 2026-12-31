import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_sort_filter.dart';
import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';
import 'package:scaredy_cat/domain/movies/sort_filter_choice.dart';

const _the2010s = Decade.ofYear(2010);
const _the1970s = Decade.ofYear(1970);

void main() {
  late MovieSortFilter sortFilter;
  late int notifications;

  setUp(() {
    notifications = 0;
    sortFilter = MovieSortFilter()..addListener(() => notifications++);
  });
  tearDown(() => sortFilter.dispose());

  test('#364 AC-13: a sort and a decade are kept together, and reset clears '
      'both', () {
    expect(sortFilter.choice, SortFilterChoice.none);

    sortFilter
      ..chooseSort(MovieSort.newest)
      ..chooseDecade(_the2010s);
    expect(
      sortFilter.choice,
      const SortFilterChoice(sort: MovieSort.newest, decade: _the2010s),
    );

    sortFilter.chooseSort(MovieSort.title);
    expect(sortFilter.choice.decade, _the2010s);

    sortFilter.chooseDecade(_the1970s);
    expect(sortFilter.choice.sort, MovieSort.title);
    expect(notifications, 4);

    sortFilter.reset();
    expect(sortFilter.choice, SortFilterChoice.none);
    expect(notifications, 5);
  });

  test('#364 AC-13: choosing what is already chosen notifies nobody', () {
    sortFilter
      ..chooseSort(MovieSort.listOrder)
      ..chooseDecade(null)
      ..reset();

    expect(notifications, 0);
  });
}
