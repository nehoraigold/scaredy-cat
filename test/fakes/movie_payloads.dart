import 'dart:convert';

import 'package:scaredy_cat/data/movies/movie_json_decoder.dart';

/// Raw `/movies` payloads shared by every reader and decoder test.
abstract final class MoviePayloads {
  static const twoMoviesJson = [
    {
      'id': 'tmdb-1',
      'title': 'The Haunting',
      'director': 'Jane Doe',
      'year': '1999',
      'runtime': '1:30:00',
      'jumpScares': [
        {'time': '0:10:00', 'description': 'First', 'type': 'minor'},
        {'time': '1:05:30', 'description': 'Second', 'type': 'major'},
      ],
    },
    {
      'id': 'tmdb-2',
      'title': 'Quiet Film',
      'director': 'John Roe',
      'year': '2001',
    },
  ];

  static List<int> get twoMovies => encode(wrap(twoMoviesJson));

  static List<int> get emptyList => encode(wrap(const []));

  static List<int> encode(Object? json) => utf8.encode(jsonEncode(json));

  /// [films] in the `{ "movies": [...] }` shape, unchanged.
  static Map<String, Object?> wrap(List<Object?> films) => {
    MovieJsonDecoder.listKey: films,
  };

  /// [films] in the `{ "movies": [...] }` shape, each given an id unless it
  /// has one, so tests only spell out the fields they're about.
  static Map<String, Object?> withIds(List<Map<String, Object?>> films) => wrap(
    [
      for (final (index, film) in films.indexed) {'id': 'test-$index', ...film},
    ],
  );

  /// [withIds], encoded as UTF-8 JSON bytes.
  static List<int> encodeMovies(List<Map<String, Object?>> films) =>
      encode(withIds(films));

  static List<int> _scareWithTime(String time) => encodeMovies([
    {
      'title': 'Bad time',
      'jumpScares': [
        {'time': time},
      ],
    },
  ]);

  static List<int> _movieWithRuntime(Object runtime) => encodeMovies([
    {'title': 'Bad runtime', 'runtime': runtime},
  ]);

  static List<int> _movieWithField(String key, Object value) => encodeMovies([
    {'title': 'Bad $key', key: value},
  ]);

  static List<int> _movieWithId(Object? id) => encode(
    wrap([
      {'id': id, 'title': 'Bad id'},
    ]),
  );

  /// Each value must decode to a data failure.
  static final malformed = <String, List<int>>{
    'not JSON': utf8.encode('{oops'),
    'empty file': const [],
    'invalid UTF-8': const [0xFF, 0xFE],
    'top-level array': encode(twoMoviesJson),
    'missing "movies" key': encode({'title': 'Not a list'}),
    '"movies" is null': encode({MovieJsonDecoder.listKey: null}),
    '"movies" is an object': encode({
      MovieJsonDecoder.listKey: <String, Object?>{},
    }),
    '"movies" is a string': encode({MovieJsonDecoder.listKey: 'x'}),
    '"movies" is a number': encode({MovieJsonDecoder.listKey: 5}),
    'movie without id': encode(
      wrap([
        {'title': 'No id'},
      ]),
    ),
    'empty id': _movieWithId(''),
    'null id': _movieWithId(null),
    'numeric id': _movieWithId(348),
    'list id': _movieWithId(['tmdb-348']),
    'movie without title': encodeMovies([
      {'director': 'Nobody'},
    ]),
    'jumpScares not an array': encodeMovies([
      {'title': 'Odd', 'jumpScares': 'soon'},
    ]),
    'contentLabels not an array': encodeMovies([
      {'title': 'Odd', 'contentLabels': 'gore'},
    ]),
    'genres is a string': _movieWithField('genres', 'horror'),
    'genres is an object': _movieWithField('genres', {'horror': true}),
    'numeric genre': _movieWithField('genres', ['horror', 27]),
    'object genre': _movieWithField('genres', [
      {'id': 27, 'name': 'horror'},
    ]),
    'numeric certification': _movieWithField('certification', 13),
    'list certification': _movieWithField('certification', ['R']),
    'numeric cut': _movieWithField('cut', 1),
    'object cut': _movieWithField('cut', {'name': 'Theatrical'}),
    'numeric description': _movieWithField('description', 7),
    'boolean description': _movieWithField('description', true),
    'list description': _movieWithField('description', ['A premise.']),
    'object description': _movieWithField('description', {'en': 'A premise.'}),
    'time "1:2"': _scareWithTime('1:2'),
    'time "abc"': _scareWithTime('abc'),
    'negative time': _scareWithTime('-0:01:00'),
    'runtime "1:35"': _movieWithRuntime('1:35'),
    'runtime 95': _movieWithRuntime(95),
    'runtime "0:00:00"': _movieWithRuntime('0:00:00'),
  };
}
