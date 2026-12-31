import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';
import 'package:scaredy_cat/domain/movies/sort_filter_choice.dart';
import 'package:scaredy_cat/ui/formatting/movies/sort_filter_labels.dart';

const _the2000s = Decade.ofYear(2004);

void main() {
  test('names each sort and decade', () {
    expect(MovieSort.values.map(SortFilterLabels.sort), [
      'Default',
      'A to Z',
      'Newest first',
      'Fewest scares',
    ]);
    expect(SortFilterLabels.decade(_the2000s), '2000s');
    expect(
      SortFilterLabels.noMatchFrom(_the2000s),
      'No movie from the 2000s matches.',
    );
  });

  test('the summary has only the chosen parts, the decade first', () {
    const both = SortFilterChoice(sort: MovieSort.newest, decade: _the2000s);
    const onlySort = SortFilterChoice(sort: MovieSort.newest);
    const onlyDecade = SortFilterChoice(decade: _the2000s);

    expect(SortFilterLabels.visibleSummary(both), '2000s · Newest first');
    expect(SortFilterLabels.spokenSummary(both), '2000s, Newest first');
    expect(SortFilterLabels.visibleSummary(onlySort), 'Newest first');
    expect(SortFilterLabels.visibleSummary(onlyDecade), '2000s');
    expect(SortFilterLabels.visibleSummary(SortFilterChoice.none), isNull);
    expect(SortFilterLabels.spokenSummary(SortFilterChoice.none), isNull);
  });

  test('counts the movies to show', () {
    expect([0, 1, 2].map(SortFilterLabels.showMovies), [
      'Show 0 movies',
      'Show 1 movie',
      'Show 2 movies',
    ]);
  });
}
