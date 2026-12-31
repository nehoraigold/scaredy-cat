import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/movie_payloads.dart';
import '../../fakes/scare_at.dart';
import '../large_text_phone.dart';
import '../timer_harness.dart';

final _runtime = seconds(180);
final _movie = movieWithScaresAt('A Long Title For A Scary Movie', [
  seconds(60),
], runtime: _runtime);

void main() {
  testWidgets('AC-8: every state of the timer has a label', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await startWatching(tester, _movie);
    expect(
      tester.getSemantics(find.byTooltip(PlaybackControl.pauseLabel)).tooltip,
      PlaybackControl.pauseLabel,
    );

    await tapPlaybackControl(tester);
    expect(find.bySemanticsLabel(PlaybackPhaseLabel.paused), findsOneWidget);

    await tapPlaybackControl(tester);
    await tickTo(tester, app, _runtime);
    expect(
      tester.getSemantics(find.bySemanticsLabel(PlaybackPhaseLabel.finished)),
      isSemantics(isLiveRegion: true),
    );
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(MovieTimerLayout.backToMoviesLabel),
      ),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('AC-30: paused and finished fit a phone at 2x text', (
    tester,
  ) async {
    final app = await startWatching(tester, _movie);
    await tapPlaybackControl(tester);

    useLargeTextOnPhone(tester);
    await tester.pumpAndSettle();
    expect(find.text('Paused'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // At 2x text the control can sit below the fold, out of a tap's reach.
    tester.widget<PlaybackControl>(find.byType(PlaybackControl)).onPressed!();
    await tickTo(tester, app, _runtime);
    expect(tester.takeException(), isNull);
    expect(find.text(MovieTimerLayout.backToMoviesLabel), findsOneWidget);
  });

  testWidgets('AC-26: a payload with no runtime plays and never finishes', (
    tester,
  ) async {
    final decoded = MovieApiV1.decode(
      MoviePayloads.encodeMovies([
        {
          'title': 'From The Backend',
          'jumpScares': [
            {'time': '0:00:05'},
          ],
        },
      ]),
    ).single;
    final app = await startWatching(tester, decoded);

    await tickTo(tester, app, const Duration(seconds: 5));
    await tickTo(tester, app, const Duration(hours: 10));

    expect(app.alert.warned, hasLength(1));
    expect(find.byType(PlaybackControl), findsOneWidget);
    expect(find.text(MovieTimerLayout.backToMoviesLabel), findsNothing);
  });
}
