import 'package:scaredy_cat/domain/movies/title_text.dart';

import 'movie_check.dart';
import 'movie_facts.dart';
import 'movie_listing.dart';
import 'movie_page.dart';
import 'page_jump_scare.dart';

/// A movie in the app's JSON shape, plus the site's text for reference while
/// someone writes the app's own descriptions.
class MovieDraft {
  const MovieDraft(this.json);

  factory MovieDraft.of(MovieListing listing, MoviePage page) => MovieDraft({
    'id': '',
    ...MovieFacts.of(listing, page),
    'jumpScares': page.jumpScares.map(_scareDraft).toList(),
  });

  final Map<String, Object?> json;

  static const _sourceKey = 'sourceDescription';

  /// Why this draft can't be added yet, or an empty list when it's finished.
  List<String> get problems => [
    for (final scare in _scares) ?_descriptionProblem(scare),
    ...MovieCheck.problems(json),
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

  // The description sits right after the time, as in the app's data.
  static Map<String, Object?> _scareDraft(PageJumpScare scare) {
    final facts = MovieFacts.scare(scare);
    return {
      'time': facts['time'],
      'description': '',
      ...facts,
      _sourceKey: scare.sourceDescription,
    };
  }

  static String? _descriptionProblem(Map<String, Object?> scare) {
    final description = _words(scare['description']);
    if (description.isEmpty) return '${scare['time']}: write a description';
    if (description == _words(scare[_sourceKey])) {
      return "${scare['time']}: the description copies the site's text";
    }
    return null;
  }

  static String _words(Object? text) => TitleText.words('${text ?? ''}');
}
