import 'dart:convert';

import 'package:scaredy_cat/data/movies/clock_time.dart';
import 'package:scaredy_cat/data/movies/content_label_json_decoder.dart';
import 'package:scaredy_cat/data/movies/json_field.dart';
import 'package:scaredy_cat/data/movies/jump_scare_json_decoder.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

abstract final class MovieJsonDecoder {
  /// The top-level key that holds the films. The list sits under a key so
  /// other top-level fields can be added later without breaking the app.
  static const listKey = 'movies';

  /// Throws only [FormatException], so callers can map every decoding
  /// problem to a single failure.
  static List<Movie> decodeList(String body) => switch (jsonDecode(body)) {
    {listKey: final List<Object?> items} => items.map(_decodeMovie).toList(),
    _ => throw const FormatException(
      'The movie data must be an object with a "movies" array',
    ),
  };

  static Movie _decodeMovie(Object? json) => switch (json) {
    final Map<String, Object?> fields && {'title': final String title} => Movie(
      id: _decodeId(fields['id']),
      title: title,
      director: JsonField.optionalText(fields, 'director'),
      year: JsonField.optionalText(fields, 'year'),
      jumpScares: _decodeJumpScares(fields['jumpScares']),
      runtime: _decodeRuntime(JsonField.optionalString(fields, 'runtime')),
      contentLabels: ContentLabelJsonDecoder.decode(fields['contentLabels']),
      genres: JsonField.textList(fields, 'genres'),
      certification: JsonField.optionalText(fields, 'certification'),
      cut: JsonField.optionalText(fields, 'cut'),
      description: JsonField.optionalText(fields, 'description'),
    ),
    _ => throw const FormatException(
      'A movie must be an object with a string "title"',
    ),
  };

  static String _decodeId(Object? json) => switch (json) {
    final String id when id.isNotEmpty => id,
    _ => throw const FormatException(
      'A movie must have a non-empty string "id"',
    ),
  };

  static Duration? _decodeRuntime(String? text) {
    if (text == null) return null;
    final runtime = ClockTime.parse(text);
    if (runtime == Duration.zero) {
      throw FormatException('"runtime" must be after 0:00:00', text);
    }
    return runtime;
  }

  static List<JumpScare> _decodeJumpScares(Object? json) => switch (json) {
    null => const [],
    final List<Object?> items => List.unmodifiable(
      items.map(JumpScareJsonDecoder.decode),
    ),
    _ => throw const FormatException('"jumpScares" must be a JSON array'),
  };
}
