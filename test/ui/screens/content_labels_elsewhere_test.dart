import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'content_labels_harness.dart';
import 'movies_screen_harness.dart';

final _anyMention = RegExp('gore|contains', caseSensitive: false);

void _expectNoLabels(String where) {
  expect(labelTags, findsNothing, reason: where);
  expect(find.textContaining(_anyMention), findsNothing, reason: where);
  expect(find.bySemanticsLabel(_anyMention), findsNothing, reason: where);
}

void main() {
  testWidgets('#394 AC-14: Ready and the timer never show or say a label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final movie = goreMovie(runtime: seconds(180));
    final app = AppHarness([movie]);
    await app.pump(tester);
    await app.openMovie(tester, movie.title);
    expect(labelTags, findsOneWidget);

    await openReadyScreen(tester);
    _expectNoLabels('Ready');

    await tester.tap(find.text(ReadyScreen.startLabel));
    await tester.pumpAndSettle();
    expect(find.byTooltip(PlaybackControl.pauseLabel), findsOneWidget);
    _expectNoLabels('playing');

    await tapPlaybackControl(tester);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
    _expectNoLabels('paused');

    await tapPlaybackControl(tester);
    await tickTo(tester, app, seconds(180));
    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    _expectNoLabels('finished');
    handle.dispose();
  });

  testWidgets('#394 AC-15: the list and search never show or say a label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await AppHarness([goreMovie(), goreMovie(title: 'Other Film')])
        .pump(tester);

    expect(find.byType(MovieRow), findsNWidgets(2));
    _expectNoLabels('the list');

    await searchMovies(tester, 'red');
    expect(find.byType(MovieRow), findsOneWidget);
    _expectNoLabels('search results');
    handle.dispose();
  });
}
