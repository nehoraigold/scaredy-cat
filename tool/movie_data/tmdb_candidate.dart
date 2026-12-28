/// One TMDB search result.
class TmdbCandidate {
  const TmdbCandidate({
    required this.id,
    required this.title,
    required this.year,
  });

  /// Reads the shape [toJson] writes.
  factory TmdbCandidate.fromJson(Object? json) => switch (json) {
    {
      'id': final int id,
      'title': final String title,
      'year': final String? year,
    } =>
      TmdbCandidate(id: id, title: title, year: year),
    _ => throw FormatException('Not a TMDB candidate', '$json'),
  };

  final int id;
  final String title;

  /// Null when TMDB gives no release date.
  final String? year;

  Map<String, Object?> toJson() => {'id': id, 'title': title, 'year': year};
}
