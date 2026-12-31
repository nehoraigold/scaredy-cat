import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';
import '../watch_movie.dart';
import 'tab_motion_harness.dart';
import 'tab_state_harness.dart';

/// Leaves Movies for Settings, comes back before the pill arrives, then makes
/// a full round trip through Settings.
Future<void> _switchAwayAndBack(WidgetTester tester) async {
  await startSwitchTo(tester, 'Settings');
  await tester.pump(halfMove);
  await startSwitchTo(tester, 'Movies');
  await tester.pumpAndSettle();
  await roundTripThroughSettings(tester);
}

void main() {
  testWidgets('AC-7: the Movies scroll offset survives switches, even one '
      'cut short', (tester) async {
    await AppHarness(scrollableMovies).pump(tester);
    await scrollMovies(tester, 300);
    final offset = moviesScrollOffset(tester);
    final list = tester.state(moviesScrollable);

    await _switchAwayAndBack(tester);

    expect(moviesScrollOffset(tester), offset);
    expect(tester.state(moviesScrollable), same(list));
  });

  testWidgets('E-8: the Movies error state survives a switch away and back', (
    tester,
  ) async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());
    await AppHarness.reading(reader).pump(tester);
    expect(find.byType(MovieLoadErrorView), findsOneWidget);

    await _switchAwayAndBack(tester);

    expect(find.byType(MovieLoadErrorView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('E-8: the empty Movies state survives a switch away and back', (
    tester,
  ) async {
    await AppHarness(const []).pump(tester);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);

    await _switchAwayAndBack(tester);

    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });

  testWidgets('E-9: a running timer neither pauses nor restarts on a tab '
      'switch', (tester) async {
    final movie = movieWithScaresAt('Movie A', [seconds(600)]);
    final app = AppHarness([movie]);
    await app.pump(tester);
    await app.openMovie(tester, movie.title);
    await watchMovie(tester);
    app.clock.tickAt(seconds(30));
    await app.systemBack(tester);
    final playback = tester
        .element(find.byType(MaterialApp))
        .read<PlaybackController>();

    await startSwitchTo(tester, 'Settings');
    app.clock.tickAt(seconds(31));
    await tester.pump(halfMove);
    await tester.pumpAndSettle();

    expect(playback.isPlaying, isTrue);
    expect(playback.elapsed, seconds(31));
    expect(app.createdClocks, hasLength(1));
  });
}
