import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/ui/formatting/movies/genre_names.dart';

import '../../fakes/movie_payloads.dart';

void main() {
  for (final (genre, name) in [
    ('science fiction', 'Science Fiction'),
    ('sci-fi', 'Sci-fi'),
    ('TV movie', 'TV Movie'),
    ('3d horror', '3d Horror'),
  ]) {
    test('#407 AC-8: "$genre" reads "$name"', () {
      expect(GenreNames.of([genre]), [name]);
    });
  }

  test('#407 AC-8: a doubled space does not throw', () {
    expect(GenreNames.of(['science  fiction']), ['Science  Fiction']);
  });

  test('#407 AC-9: up to 3 genres are kept, in the order sent', () {
    const genres = ['thriller', 'horror', 'drama', 'mystery', 'action'];

    expect(GenreNames.of(const []), isEmpty);
    expect(GenreNames.of(genres.sublist(0, 1)), ['Thriller']);
    expect(GenreNames.of(genres.sublist(0, 3)), [
      'Thriller',
      'Horror',
      'Drama',
    ]);
    expect(GenreNames.of(genres), ['Thriller', 'Horror', 'Drama']);
  });

  test('#407 AC-9: blank genres in the data do not count toward the 3', () {
    final movie = MovieApiV1.decode(
      MoviePayloads.encodeMovies([
        {
          'title': 'Alien',
          'genres': ['', 'horror', ' ', 'drama', 'thriller', 'mystery'],
        },
      ]),
    ).single;

    expect(GenreNames.of(movie.genres), ['Horror', 'Drama', 'Thriller']);
  });
}
