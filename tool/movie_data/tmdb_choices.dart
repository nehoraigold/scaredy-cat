import 'dart:convert';

/// The owner's corrections, `tool/movie_data/tmdb_choices.json`: each page
/// name maps to a TMDB id or to `"skip"`. A choice always wins over the
/// automatic match.
class TmdbChoices {
  const TmdbChoices(this._choices);

  /// Throws [FormatException] for anything but an object of positive ids and
  /// `"skip"`, so a typo fails before any download.
  factory TmdbChoices.parse(String source) => switch (jsonDecode(source)) {
    final Map<String, Object?> choices => TmdbChoices({
      for (final MapEntry(key: page, :value) in choices.entries)
        page: _choice(page, value),
    }),
    _ => throw const FormatException('The TMDB choices must be a JSON object'),
  };

  final Map<String, Object> _choices;

  static const _skip = 'skip';

  Iterable<String> get pages => _choices.keys;

  bool isSkipped(String page) => _choices[page] == _skip;

  int? idFor(String page) => switch (_choices[page]) {
    final int id => id,
    _ => null,
  };

  static Object _choice(String page, Object? value) => switch (value) {
    final int id when id > 0 => id,
    _skip => _skip,
    _ => throw FormatException(
      '"$page" must be a positive TMDB id or "$_skip"',
      '$value',
    ),
  };
}
