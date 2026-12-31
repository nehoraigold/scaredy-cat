import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/playback/skip_button.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../find_glyph.dart';
import '../timer_harness.dart';

final _runtime = seconds(180);
final _movie = movieWithScaresAt('Two Scares', [
  seconds(60),
  seconds(120),
], runtime: _runtime);

const _over = PlaybackPhaseLabel.finished;
const _noMore = PlaybackPhaseLabel.noMore;
final _backToMovies = find.widgetWithText(
  PrimaryActionButton,
  MovieTimerLayout.backToMoviesLabel,
);

void main() {
  testWidgets('AC-5: at the runtime the movie is over', (tester) async {
    final app = await startWatching(tester, _movie);

    await tickTo(tester, app, _runtime);

    expect(find.text(_over), findsOneWidget);
    expect(findGlyph(AppGlyph.checkCircle), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d\d:\d\d$')), findsNothing);
    expect(find.byType(PlaybackControl), findsNothing);
    expect(find.byType(SkipButton), findsNothing);
    expect(_backToMovies, findsOneWidget);
  });

  testWidgets('AC-6: Back to movies returns to the Movies screen', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, _runtime);

    await tester.tap(_backToMovies);
    await tester.pumpAndSettle();

    expect(find.byType(MovieScreen), findsNothing);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });

  testWidgets('AC-7: a double tap pops only the Movie route', (tester) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, _runtime);

    await tester.tap(_backToMovies);
    await tester.tap(_backToMovies, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });

  testWidgets('AC-19: reopening a finished movie shows Watch again', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, _runtime);
    await tester.tap(_backToMovies);
    await tester.pumpAndSettle();

    await app.openMovie(tester, _movie.title);

    expect(find.text(MovieScreen.watchLabel), findsOneWidget);
    expect(find.text(_over), findsNothing);
  });

  testWidgets('AC-20: with no runtime it never says the movie is over', (
    tester,
  ) async {
    final noRuntime = movieWithScaresAt('No Runtime', [seconds(60)]);
    final app = await startWatching(tester, noRuntime);

    await tickTo(tester, app, const Duration(hours: 10));

    expect(find.text(_noMore), findsOneWidget);
    expect(find.text(_over), findsNothing);
    expect(find.byType(PlaybackControl), findsOneWidget);
  });

  testWidgets('AC-21: no more warnings, then over at the runtime', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);

    await tickTo(tester, app, seconds(150));
    expect(find.text(_noMore), findsOneWidget);

    await tickTo(tester, app, _runtime);
    expect(find.text(_over), findsOneWidget);
  });

  testWidgets('AC-29: a tap in the frame the movie ends does nothing', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tickTo(tester, app, seconds(179));

    app.clock.tickAt(_runtime);
    await tester.tap(find.byType(PlaybackControl));
    await tester.pumpAndSettle();

    expect(app.clock.isRunning, isFalse);
    expect(find.text(_over), findsOneWidget);
    expect(_backToMovies, findsOneWidget);
  });
}
