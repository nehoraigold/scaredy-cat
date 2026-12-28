import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movies_matching_title.dart';

import '../fakes/sample_movies.dart';

const _alien = Movie(id: 'test-alien', title: 'Alien', jumpScares: []);
const _aliens = Movie(id: 'test-aliens', title: 'Aliens', jumpScares: []);
const _carrie = Movie(id: 'test-carrie', title: 'Carrie', jumpScares: []);
const _rec = Movie(id: 'test-rec', title: '[REC]', jumpScares: []);
const _evilDead = Movie(
  id: 'test-evil-dead',
  title: 'Evil Dead',
  jumpScares: [],
);
const _ame = Movie(id: 'test-ame', title: 'Âme', jumpScares: []);

List<String> _titles(List<Movie> movies) => [for (final m in movies) m.title];

void main() {
  test('AC-15: an empty query returns every movie in input order', () {
    expect(moviesMatchingTitle(SampleMovies.two, ''), SampleMovies.two);
  });

  test('AC-16: matching ignores case', () {
    expect(_titles(moviesMatchingTitle([_alien, _carrie], 'ALIEN')), ['Alien']);
  });

  test('AC-17: a substring in the middle of the title matches', () {
    expect(_titles(moviesMatchingTitle(SampleMovies.two, 'unt')), [
      'The Haunting',
    ]);
  });

  test('AC-18: no match returns an empty list', () {
    expect(moviesMatchingTitle(SampleMovies.two, 'zzz'), isEmpty);
  });

  test('AC-19: multiple matches keep input order', () {
    final movies = [_aliens, _carrie, _alien];

    expect(_titles(moviesMatchingTitle(movies, 'alien')), ['Aliens', 'Alien']);
  });

  test('AC-20: the result is unmodifiable', () {
    final result = moviesMatchingTitle(SampleMovies.two, '');

    expect(() => result.add(SampleMovies.haunting), throwsUnsupportedError);
  });

  test('AC-21: an empty movie list returns empty for any query', () {
    expect(moviesMatchingTitle(const [], 'alien'), isEmpty);
    expect(moviesMatchingTitle(const [], ''), isEmpty);
  });

  test('AC-22: whitespace is not trimmed and accents are not folded', () {
    expect(_titles(moviesMatchingTitle([_rec, _evilDead, _alien], ' ')), [
      'Evil Dead',
    ]);
    expect(moviesMatchingTitle([_ame], 'ame'), isEmpty);
  });
}
