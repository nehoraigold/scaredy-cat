import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_cut_note.dart';

/// The cut notes for `buildFullMovie`, with and without jump scares.
const scareTimesNote = 'Scare times match this cut: Theatrical';
const noJumpScaresNote = 'Checked for this cut: Theatrical';

final cutNote = find.byType(MovieCutNote);
final movieDetails = find.byType(MovieDetails);

/// Anything that says something about a cut, or that a detail isn't known.
final _cutMention = RegExp(r'\bcut\b|theatrical|unknown', caseSensitive: false);

/// Any of the details that only the idle Movie page may show.
final _pageOnlyDetail = RegExp(
  r'rated|horror|science|\bcut\b|theatrical',
  caseSensitive: false,
);

/// Checks that nothing seen or heard mentions a cut.
void expectNoCutMention() => _expectNothingSays(_cutMention);

/// Checks that nothing seen or heard gives a rating, genre or cut.
void expectNoPageOnlyDetail() => _expectNothingSays(_pageOnlyDetail);

void _expectNothingSays(RegExp words) {
  expect(find.textContaining(words, findRichText: true), findsNothing);
  expect(find.semantics.byLabel(words), findsNothing);
  expect(find.semantics.byValue(words), findsNothing);
}
