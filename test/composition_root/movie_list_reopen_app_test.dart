import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';

import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/movie_builder.dart';
import '../fakes/scare_at.dart';
import '../ui/app_harness.dart';
import '../ui/screens/movies_screen_harness.dart';
import '../ui/watch_movie.dart';

const _title = 'Movie A';
final _original = buildMovie(
  id: 'tmdb-a',
  title: _title,
  jumpScares: [scareAt(seconds(5))],
);

/// The same film as the backend now has it: retitled, its scare moved.
final _recut = buildMovie(
  id: 'tmdb-a',
  title: 'Movie A (recut)',
  jumpScares: [scareAt(seconds(50))],
);

T _read<T>(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<T>();

/// A backend build that saved the original film, while the backend now
/// serves the recut.
Future<AppHarness> _launch(WidgetTester tester) async {
  final app = AppHarness([_recut])
    ..saved = FakeSavedMovieListReader.holding([_original]);
  await app.pump(tester);
  await tester.pump(const Duration(seconds: 1));
  return app;
}

Future<void> _expectOriginalStillWarns(
  WidgetTester tester,
  AppHarness app,
) async {
  expect(_read<MovieSelection>(tester).value, same(_original));
  expect(find.text(_title), findsWidgets);
  app.clock
    ..tickAt(seconds(4))
    ..tickAt(seconds(6));
  await tester.pump();
  expect(app.alert.warned, [_original.jumpScares.single]);
}

void main() {
  testWidgets('AC-15: a newer list on reopen never changes the playing film', (
    tester,
  ) async {
    final app = await _launch(tester);
    await app.openMovie(tester, _title);
    await watchMovie(tester);

    await app.reopenAfter(tester, const Duration(minutes: 30));

    await _expectOriginalStillWarns(tester, app);
  });

  testWidgets('AC-15: a newer list on reopen never changes the paused film', (
    tester,
  ) async {
    final app = await _launch(tester);
    await app.openMovie(tester, _title);
    await watchMovie(tester);
    _read<PlaybackController>(tester).pause();
    await tester.pump();

    await app.reopenAfter(tester, const Duration(minutes: 30));
    _read<PlaybackController>(tester).start();

    await _expectOriginalStillWarns(tester, app);
  });

  testWidgets('EC-14: search stays open on reopen and filters the new list', (
    tester,
  ) async {
    final app = await _launch(tester);
    await searchMovies(tester, 'movie');
    expect(shownTitles(tester), [_title]);

    await app.reopenAfter(tester, const Duration(minutes: 30));

    expect(searchFieldText(tester), 'movie');
    expect(shownTitles(tester), [_recut.title]);
  });
}
