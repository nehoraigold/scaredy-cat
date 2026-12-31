import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final _movie = movieWithScaresAt('Movie A', [seconds(5), seconds(9)]);

PlaybackController _playback(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

// These cases are about warnings at the scare itself, so the lead is zero.
Future<AppHarness> _open(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.preferenceStore.writeInt(WarningLeadTimePreference.key, value: 0);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  return app;
}

Future<void> _watchUntil(
  WidgetTester tester,
  AppHarness app,
  Duration time,
) async {
  await watchMovie(tester);
  app.clock.tickAt(time);
  await tester.pump();
}

void main() {
  testWidgets('E-8: Back before starting leaves playback at 0:00', (
    tester,
  ) async {
    final app = await _open(tester);

    await app.systemBack(tester);

    expect(_playback(tester).isPlaying, isFalse);
    expect(_playback(tester).elapsed, Duration.zero);
  });

  testWidgets('E-8: paused exactly at a scare, it fires once in total', (
    tester,
  ) async {
    final app = await _open(tester);
    await _watchUntil(tester, app, seconds(5));
    _playback(tester).pause();

    await app.systemBack(tester);
    await app.openMovie(tester, _movie.title);
    _playback(tester).start();
    app.clock.tickAt(seconds(6));
    await tester.pump();

    expect(app.alert.warned, [_movie.jumpScares.first]);
  });

  testWidgets('E-8: after the last scare, Back keeps running, no repeat', (
    tester,
  ) async {
    final app = await _open(tester);
    await _watchUntil(tester, app, seconds(10));
    final warnedBeforeBack = List.of(app.alert.warned);

    await app.systemBack(tester);
    app.clock.tickAt(seconds(12));
    await tester.pump();

    expect(_playback(tester).isPlaying, isTrue);
    expect(app.alert.warned, warnedBeforeBack);
  });
}
