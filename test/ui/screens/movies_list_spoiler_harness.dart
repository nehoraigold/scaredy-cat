import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/saved_movie_list_reader.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../settings/general_harness.dart';
import 'movie_page_harness.dart' show textsIn;

/// A movie for each way a row can read, covering every scare level. No title
/// or year reads like a count or a level.
final alien = movieWithScares('Alien', year: '1979', scares: 7);
final oneShot = movieWithScares('One Shot', year: '2001', scares: 1);
final untitledTape = movieWithScares('Untitled Tape', scares: 16);
final quietFilm = movieWithScares('Quiet Film', year: '2018', scares: 0);
final silentReel = movieWithScares('Silent Reel', scares: 0);

final List<Movie> spoilerMovies = [
  alien,
  oneShot,
  untitledTape,
  quietFilm,
  silentReel,
];

/// In every title of [spoilerMovies], so a search for it lists them all.
const queryMatchingAll = 'e';

/// The texts of [spoilerMovies]' rows, with their counts or their levels.
const rowsWithCounts = [
  ['Alien', '1979 · 7 jump scares'],
  ['One Shot', '2001 · 1 jump scare'],
  ['Untitled Tape', '16 jump scares'],
  ['Quiet Film', '2018 · No jump scares'],
  ['Silent Reel', 'No jump scares'],
];
const rowsWithLevels = [
  ['Alien', '1979 · Moderate'],
  ['One Shot', '2001 · Tame'],
  ['Untitled Tape', 'Relentless'],
  ['Quiet Film', '2018 · No jump scares'],
  ['Silent Reel', 'No jump scares'],
];

/// What a screen reader says for [spoilerMovies]' rows.
const labelsWithCounts = [
  'Alien, 1979, 7 jump scares',
  'One Shot, 2001, 1 jump scare',
  'Untitled Tape, 16 jump scares',
  'Quiet Film, 2018, No jump scares',
  'Silent Reel, No jump scares',
];
const labelsWithLevels = [
  'Alien, 1979, Moderate',
  'One Shot, 2001, Tame',
  'Untitled Tape, Relentless',
  'Quiet Film, 2018, No jump scares',
  'Silent Reel, No jump scares',
];

/// A number of scares, unlike "No jump scares".
final scareCount = RegExp(r'\d+ jump scare');

final scareLevelWord = RegExp('Tame|Moderate|Relentless');

/// A movie with [scares] jump scares, a second apart.
Movie movieWithScares(String title, {required int scares, String? year}) =>
    buildMovie(
      title: title,
      year: year,
      jumpScares: [for (var i = 1; i <= scares; i++) scareAt(seconds(i))],
    );

/// Pumps the app over [movies], or [spoilerMovies], with Spoiler-free saved
/// as [stored], null for never chosen, and settles. With [saved] it's a
/// backend build.
Future<AppHarness> pumpSpoilerMovies(
  WidgetTester tester, {
  required bool? stored,
  List<Movie>? movies,
  SavedMovieListReader? saved,
}) async {
  final app = AppHarness(
    movies ?? spoilerMovies,
    preferenceStore: spoilerFreeStore(stored),
  )..saved = saved;
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

/// The texts of each Movies row on screen, top to bottom.
List<List<String?>> movieRowTexts(WidgetTester tester) => [
  for (final row in tester.widgetList(find.byType(MovieRow)).toList())
    textsIn(tester, find.byWidget(row)),
];

/// The spoken label of each Movies row on screen, top to bottom.
List<String> movieRowLabels(WidgetTester tester) => [
  for (final row in tester.widgetList(find.byType(MovieRow)).toList())
    tester.getSemantics(find.byWidget(row)).label,
];

/// Checks that [spoilerMovies]' rows show and say levels, and nothing shows a
/// count.
void expectRowsWithLevels(WidgetTester tester) {
  expect(movieRowTexts(tester), rowsWithLevels);
  expect(movieRowLabels(tester), labelsWithLevels);
  expectNoScareCount();
}

/// Checks that [spoilerMovies]' rows show and say counts, and nothing shows a
/// level.
void expectRowsWithCounts(WidgetTester tester) {
  expect(movieRowTexts(tester), rowsWithCounts);
  expect(movieRowLabels(tester), labelsWithCounts);
  expectNoScareLevel();
}

/// Checks that no text says a number of scares, offstage ones included.
void expectNoScareCount() => _expectNoText(scareCount);

/// Checks that no text says a scare level, offstage ones included.
void expectNoScareLevel() => _expectNoText(scareLevelWord);

void _expectNoText(Pattern words) =>
    expect(find.textContaining(words, skipOffstage: false), findsNothing);
