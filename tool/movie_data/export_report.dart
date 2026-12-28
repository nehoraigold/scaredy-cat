import 'dart:collection';
import 'dart:convert';

import 'exported_film.dart';
import 'unclear_match.dart';
import 'unreadable_page.dart';

/// What an export run found, filled in film by film.
class ExportReport {
  final _exported = <ExportedFilm>[];
  final _unclearMatches = <UnclearMatch>[];
  final _unreadablePages = <UnreadablePage>[];
  final _unusedChoices = <String>[];
  int _skipped = 0;

  static const _encoder = JsonEncoder.withIndent('  ');

  List<ExportedFilm> get exported => UnmodifiableListView(_exported);
  List<UnclearMatch> get unclearMatches =>
      UnmodifiableListView(_unclearMatches);
  List<UnreadablePage> get unreadablePages =>
      UnmodifiableListView(_unreadablePages);
  List<String> get unusedChoices => UnmodifiableListView(_unusedChoices);
  int get skipped => _skipped;

  List<Map<String, Object?>> get movies => [
    for (final film in _exported) film.movie,
  ];

  void addExported(ExportedFilm film) => _exported.add(film);
  void addUnclear(UnclearMatch match) => _unclearMatches.add(match);
  void addUnreadable(UnreadablePage page) => _unreadablePages.add(page);
  void addUnusedChoices(Iterable<String> pages) => _unusedChoices.addAll(pages);
  void skip() => _skipped++;

  // The backend keys films by TMDB id, so two films that share one are both
  // held back for the owner instead of one silently replacing the other.
  void holdBackSharedIds() {
    final counts = <int, int>{};
    for (final film in _exported) {
      counts.update(film.tmdbId, (count) => count + 1, ifAbsent: () => 1);
    }
    bool isShared(ExportedFilm film) => counts[film.tmdbId]! > 1;
    _unclearMatches.addAll([
      for (final film in _exported.where(isShared))
        UnclearMatch(
          film.listing,
          const [],
          'TMDB id ${film.tmdbId} matched by several films',
        ),
    ]);
    _exported.removeWhere(isShared);
  }

  /// The owner's review file: everything that wasn't exported, and why.
  String renderReview() {
    final review = {
      'unclearMatches': [for (final match in _unclearMatches) match.toJson()],
      'unreadablePages': [for (final page in _unreadablePages) page.toJson()],
      'unusedChoices': _unusedChoices,
    };
    return '${_encoder.convert(review)}\n';
  }

  String get summary =>
      'Exported ${_exported.length}, unclear ${_unclearMatches.length}, '
      'unreadable ${_unreadablePages.length}, skipped $_skipped';
}
