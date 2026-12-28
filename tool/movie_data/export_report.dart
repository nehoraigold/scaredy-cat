import 'dart:convert';

import 'exported_film.dart';
import 'unclear_match.dart';
import 'unreadable_page.dart';

/// What an export run found, filled in film by film.
class ExportReport {
  final exported = <ExportedFilm>[];
  final unclearMatches = <UnclearMatch>[];
  final unreadablePages = <UnreadablePage>[];
  final unusedChoices = <String>[];
  int skipped = 0;

  static const _encoder = JsonEncoder.withIndent('  ');

  List<Map<String, Object?>> get movies => [
    for (final film in exported) film.movie,
  ];

  /// The owner's review file: everything that wasn't exported, and why.
  String renderReview() {
    final review = {
      'unclearMatches': [for (final match in unclearMatches) match.toJson()],
      'unreadablePages': [for (final page in unreadablePages) page.toJson()],
      'unusedChoices': unusedChoices,
    };
    return '${_encoder.convert(review)}\n';
  }

  String get summary =>
      'Exported ${exported.length}, unclear ${unclearMatches.length}, '
      'unreadable ${unreadablePages.length}, skipped $skipped';
}
