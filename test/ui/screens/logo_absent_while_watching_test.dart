import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';

final _runtime = seconds(180);
final _movie = movieWithScaresAt('Two Scares', [
  seconds(60),
  seconds(120),
], runtime: _runtime);

/// Only the visible route counts: the Movies tab, with its header cat, stays
/// mounted but offstage under a pushed route.
final _visibleLogo = find.byType(ScaredyCatLogo);

void main() {
  group('#159 AC-7: no cat while choosing or watching a movie', () {
    testWidgets('on the Movie screen before watching', (tester) async {
      final app = AppHarness([_movie]);
      await app.pump(tester);
      await app.openMovie(tester, _movie.title);

      expect(find.byType(MovieScreen), findsOneWidget);
      expect(_visibleLogo, findsNothing);
    });

    testWidgets('on the Ready screen', (tester) async {
      final app = AppHarness([_movie]);
      await app.pump(tester);
      await app.openMovie(tester, _movie.title);
      await openReadyScreen(tester);

      expect(find.byType(ReadyScreen), findsOneWidget);
      expect(_visibleLogo, findsNothing);
    });

    testWidgets('while the timer runs, is paused and is finished', (
      tester,
    ) async {
      final app = await startWatching(tester, _movie);
      expect(_visibleLogo, findsNothing);

      await tickTo(tester, app, seconds(30));
      await tapPlaybackControl(tester);
      expect(_visibleLogo, findsNothing);

      await tapPlaybackControl(tester);
      await tickTo(tester, app, _runtime);
      expect(find.text('The movie is over'), findsOneWidget);
      expect(_visibleLogo, findsNothing);
    });
  });
}
