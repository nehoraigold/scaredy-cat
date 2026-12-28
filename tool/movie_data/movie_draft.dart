import 'dart:convert';

import 'package:scaredy_cat/data/movie_json_decoder.dart';
import 'package:scaredy_cat/ui/formatting/format_duration.dart';

import 'movie_listing.dart';
import 'movie_page.dart';
import 'page_jump_scare.dart';
import 'title_text.dart';

/// A movie in the app's JSON shape, plus the site's text for reference while
/// someone writes the app's own descriptions.
class MovieDraft {
  const MovieDraft(this.json);

  factory MovieDraft.of(MovieListing listing, MoviePage page) => MovieDraft({
    'id': '',
    'title': listing.title,
    'director': listing.director,
    'year': listing.year,
    if (page.runtime case final runtime?) 'runtime': formatDuration(runtime),
    'jumpScares': page.jumpScares.map(_scareDraft).toList(),
  });

  final Map<String, Object?> json;

  static const _sourceKey = 'sourceDescription';

  /// Why this draft can't be added yet, or an empty list when it's finished.
  List<String> get problems => [
    for (final scare in _scares) ?_descriptionProblem(scare),
    ..._formatProblems,
  ];

  /// The movie without the site's text, ready for the app.
  Map<String, Object?> toMovie() => {
    ...json,
    'jumpScares': [
      for (final scare in _scares) {...scare}..remove(_sourceKey),
    ],
  };

  List<Map<String, Object?>> get _scares =>
      (json['jumpScares']! as List<Object?>).cast<Map<String, Object?>>();

  static Map<String, Object?> _scareDraft(PageJumpScare scare) => {
    'time': scare.time,
    'description': '',
    'type': scare.isMajor ? 'major' : 'minor',
    _sourceKey: scare.sourceDescription,
  };

  static String? _descriptionProblem(Map<String, Object?> scare) {
    final description = _words(scare['description']);
    if (description.isEmpty) return '${scare['time']}: write a description';
    if (description == _words(scare[_sourceKey])) {
      return "${scare['time']}: the description copies the site's text";
    }
    return null;
  }

  static String _words(Object? text) => TitleText.words('${text ?? ''}');

  // Checked with the app's own decoder, so both always accept the same data.
  List<String> get _formatProblems {
    try {
      final movie = MovieJsonDecoder.decodeList(
        jsonEncode({
          MovieJsonDecoder.listKey: [json],
        }),
      ).single;
      final times = [for (final scare in movie.jumpScares) scare.time];
      return [
        for (var i = 1; i < times.length; i++)
          if (times[i] < times[i - 1])
            '${formatDuration(times[i])}: earlier than the scare before it',
      ];
    } on FormatException catch (error) {
      return [error.message];
    }
  }
}
