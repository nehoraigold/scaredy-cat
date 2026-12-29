import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback_controller.dart';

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

    app.visibility.hide();
    expect(app.backgroundWarningScheduler.pending, hasLength(2));

    app.visibility.show();
    expect(app.backgroundWarningScheduler.pending, isEmpty);
  });

  testWidgets('AC-5: background warnings follow the PlaybackController', (
    tester,
  ) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);
    await watchMovie(tester);
    app.visibility.hide();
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
    app.visibility.hide();

    final firstMount = app.createdVisibilities.toList();

    await app.remount(tester);

    final secondMount = app.createdVisibilities.skip(firstMount.length);
    expect(firstMount.every((visibility) => visibility.isDisposed), isTrue);
    expect(secondMount, hasLength(firstMount.length));
    expect(secondMount.any((visibility) => visibility.isDisposed), isFalse);
    expect(app.backgroundWarningScheduler.pending, isEmpty);
  });
}
