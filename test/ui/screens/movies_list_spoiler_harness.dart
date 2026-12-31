import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/saved_movie_list_reader.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../settings/general_harness.dart';
import 'movie_page_harness.dart' show textsIn;

/// A movie for each way a row can read. No title or year reads like a count.
final alien = _movie('Alien', year: '1979', scares: 7);
final oneShot = _movie('One Shot', year: '2001', scares: 1);
final untitledTape = _movie('Untitled Tape', scares: 12);
final quietFilm = _movie('Quiet Film', year: '2018', scares: 0);
final silentReel = _movie('Silent Reel', scares: 0);

final List<Movie> spoilerMovies = [
  alien,
  oneShot,
  untitledTape,
  quietFilm,
  silentReel,
];

/// The texts of [spoilerMovies]' rows, with and without their counts.
const rowsWithCounts = [
  ['Alien', '1979 · 7 jump scares'],
  ['One Shot', '2001 · 1 jump scare'],
  ['Untitled Tape', '12 jump scares'],
  ['Quiet Film', '2018 · No jump scares'],
  ['Silent Reel', 'No jump scares'],
];
const rowsWithoutCounts = [
  ['Alien', '1979'],
  ['One Shot', '2001'],
  ['Untitled Tape'],
  ['Quiet Film', '2018 · No jump scares'],
  ['Silent Reel', 'No jump scares'],
];

/// A number of scares, unlike "No jump scares".
final scareCount = RegExp(r'\d+ jump scare');

Movie _movie(String title, {required int scares, String? year}) => buildMovie(
  title: title,
  year: year,
  jumpScares: [for (var i = 1; i <= scares; i++) scareAt(seconds(i))],
);

/// Pumps the app over [movies], or [spoilerMovies], with Spoiler-free saved
/// as [stored] unless it's null, and settles. With [saved] it's a backend
/// build.
Future<AppHarness> pumpSpoilerMovies(
  WidgetTester tester, {
  required bool? stored,
  List<Movie>? movies,
  SavedMovieListReader? saved,
}) async {
  final app = AppHarness(movies ?? spoilerMovies)..saved = saved;
  if (stored != null) await storeSpoilerFree(app, value: stored);
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

/// The texts of each Movies row on screen, top to bottom.
List<List<String?>> movieRowTexts(WidgetTester tester) => [
  for (final row in tester.widgetList(find.byType(MovieRow)).toList())
    textsIn(tester, find.byWidget(row)),
];

/// Checks that no text says a number of scares, offstage ones included.
void expectNoScareCount() =>
    expect(find.textContaining(scareCount, skipOffstage: false), findsNothing);
