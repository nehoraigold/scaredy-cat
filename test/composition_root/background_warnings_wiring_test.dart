import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';

import '../fakes/scare_at.dart';
import '../ui/app_harness.dart';
import '../ui/watch_movie.dart';

final _movie = movieWithScaresAt('The Haunting', [seconds(30), seconds(90)]);

void main() {
  testWidgets('the app clears leftovers at launch, before any movie', (
    tester,
  ) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);

    expect(app.backgroundWarningScheduler.calls, [null]);
  });

  testWidgets('AC-6: a playing movie is scheduled when the app hides', (
    tester,
  ) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);
    await watchMovie(tester);

    app.appUse.leave();
    expect(app.backgroundWarningScheduler.pending, hasLength(2));

    app.appUse.comeBack();
    expect(app.backgroundWarningScheduler.pending, isEmpty);
  });

  testWidgets('AC-5: background warnings follow the PlaybackController', (
    tester,
  ) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);
    await watchMovie(tester);
    app.appUse.leave();
    final playback = tester
        .element(find.byType(MaterialApp))
        .read<PlaybackController>();

    playback.pause();
    expect(app.backgroundWarningScheduler.pending, isEmpty);

    playback.start();
    expect(app.backgroundWarningScheduler.pending, hasLength(2));
  });

  testWidgets('unmounting cancels and disposes; a remount starts fresh', (
    tester,
  ) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);
    await watchMovie(tester);
    app.appUse.leave();

    final visibilities = app.createdVisibilities.toList();

    await app.remount(tester);

    expect(visibilities.every((visibility) => visibility.isDisposed), isTrue);
    expect(app.createdVisibilities, hasLength(visibilities.length * 2));
    expect(app.visibility.isDisposed, isFalse);
    expect(app.createdAppUses.map((use) => use.isDisposed), [
      ...[true, true, true],
      ...[false, false, false],
    ]);
    expect(app.backgroundWarningScheduler.pending, isEmpty);
  });
}
