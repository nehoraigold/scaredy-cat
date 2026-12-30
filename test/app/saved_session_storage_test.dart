import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/scare_at.dart';
import '../ui/screens/end_movie_harness.dart';
import 'saved_session_app.dart';

/// Lets every held call finish, and the calls that were waiting behind them.
Future<void> _releaseAll(WidgetTester tester, SavedSessionApp app) async {
  while (app.store.hasHeldCalls) {
    app.store.releaseNewest();
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('AC-22: quick pauses and resumes end with the last state saved', (
    tester,
  ) async {
    final app = await SavedSessionApp.watching(tester);
    app.store.holdsCalls = true;

    for (var tap = 1; tap <= 6; tap++) {
      await app.playTo(tester, app.harness.clock.elapsed + seconds(1));
      await app.tapPlayPause(tester);
    }
    await _releaseAll(tester, app);

    final saved = await app.saved();
    expect(saved?.isPlaying, app.harness.clock.isRunning);
    expect(saved?.position, app.harness.clock.elapsed);
  });

  testWidgets('AC-22: Start then End movie ends with nothing saved', (
    tester,
  ) async {
    final app = SavedSessionApp();
    app.store.holdsCalls = true;
    await app.watch(tester, sessionMovie);

    await openEndSheet(tester);
    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();
    await _releaseAll(tester, app);

    expect(await app.saved(), isNull);
  });

  testWidgets('AC-23: failed saves are silent, and the next change is saved', (
    tester,
  ) async {
    final app = SavedSessionApp();
    app.store.failWrites = true;
    await app.watch(tester, sessionMovie);
    await app.playTo(tester, seconds(60));
    await app.tapPlayPause(tester);
    await app.tapPlayPause(tester);
    await app.playTo(tester, seconds(117));

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsNothing);
    expect(app.harness.alert.warned, [sessionMovie.jumpScares.first]);
    expect(await app.saved(), isNull);

    app.store.failWrites = false;
    await app.tapPlayPause(tester);

    final saved = await app.saved();
    expect(saved?.isPlaying, isFalse);
    expect(saved?.position, seconds(117));
  });
}
