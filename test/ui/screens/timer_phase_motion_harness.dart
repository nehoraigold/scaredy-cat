import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final timerMovie = movieWithScaresAt('Two Scares', [
  seconds(60),
  seconds(120),
], runtime: seconds(200));

final nextLabel = find.text(PlaybackPhaseLabel.next);
final pausedLabel = find.text(PlaybackPhaseLabel.paused);
final finishedLabel = find.text(PlaybackPhaseLabel.finished);
final imminentLabel = find.text(PlaybackPhaseLabel.imminent);
final pauseControl = find.byTooltip(PlaybackControl.pauseLabel);
final playControl = find.byTooltip(PlaybackControl.playLabel);

/// Opens [timerMovie] and starts its timer, settled.
Future<AppHarness> startTimer(WidgetTester tester) async {
  final app = AppHarness([timerMovie]);
  await app.pump(tester);
  await app.openMovie(tester, timerMovie.title);
  await watchMovie(tester);
  return app;
}

/// The opacity of the nearest fade around [target].
double fadeOpacity(WidgetTester tester, Finder target) => tester
    .widget<Opacity>(
      find.ancestor(of: target, matching: find.byType(Opacity)).first,
    )
    .opacity;

/// Taps [target] and pumps to the middle of the fade it starts.
Future<void> tapToMidFade(
  WidgetTester tester,
  Finder target,
  Duration halfFade,
) async {
  await tester.tap(target);
  await tester.pump();
  await tester.pump(halfFade);
}
