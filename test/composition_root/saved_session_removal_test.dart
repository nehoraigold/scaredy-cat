import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../fakes/scare_at.dart';
import '../ui/screens/end_movie_harness.dart';
import '../ui/watch_movie.dart';
import 'saved_session_app.dart';

const _runtime = Duration(minutes: 10);

Future<void> _confirmEndMovie(WidgetTester tester) async {
  await openEndSheet(tester);
  await tester.tap(confirmEnd);
  await tester.pumpAndSettle();
}

void main() {
  for (final isPaused in [false, true]) {
    testWidgets('AC-12: End movie removes it (paused: $isPaused)', (
      tester,
    ) async {
      final app = await SavedSessionApp.watching(tester);
      await app.playTo(tester, seconds(60));
      if (isPaused) await app.tapPlayPause(tester);
      expect(await app.saved(), isNotNull);

      await _confirmEndMovie(tester);

      expect(await app.saved(), isNull);
    });
  }

  testWidgets('AC-13: a tick that finishes the movie removes it', (
    tester,
  ) async {
    final app = await SavedSessionApp.watching(tester);

    await app.playTo(tester, _runtime);
    expect(await app.saved(), isNull);

    app.harness.autoEndTimer.fire();
    await tester.pumpAndSettle();
    expect(await app.saved(), isNull);
  });

  testWidgets('AC-13: a move onto the end removes it', (tester) async {
    final app = await SavedSessionApp.watching(tester);
    await app.playTo(tester, seconds(597));

    await app.adjust(tester, 5);
    expect(await app.saved(), isNull);

    app.harness.autoEndTimer.fire();
    await tester.pumpAndSettle();
    expect(await app.saved(), isNull);
  });

  // A movie with no runtime never finishes on its own (#106).
  testWidgets('AC-14: a movie with no runtime stays saved past its last scare, '
      'until End movie', (tester) async {
    final app = await SavedSessionApp.watching(
      tester,
      movie: movieWithScaresAt('No Runtime', [firstScare]),
    );
    await app.playTo(tester, firstScare);
    await app.playTo(tester, firstScare + seconds(30));
    expect((await app.saved())?.isPlaying, isTrue);

    await _confirmEndMovie(tester);

    expect(await app.saved(), isNull);
  });

  testWidgets('AC-15: switching movies removes the old session, cancelling '
      'keeps it', (tester) async {
    final other = movieWithScaresAt('Movie B', [seconds(90)]);
    final app = await SavedSessionApp.watching(tester, others: [other]);
    await app.playTo(tester, seconds(60));
    app.store.calls.clear();
    await app.harness.systemBack(tester);
    await app.harness.openMovie(tester, other.title);

    await openSwitchSheet(tester);
    await chooseOnSwitchSheet(tester, label: SwitchMovieSheet.keepLabel);
    expect(app.store.calls, isEmpty);
    expect((await app.saved())?.movieId, sessionMovie.id);

    await openSwitchSheet(tester);
    await chooseOnSwitchSheet(tester);
    expect(await app.saved(), isNull);

    await tester.tap(find.text(ReadyScreen.startLabel));
    await tester.pumpAndSettle();
    expect((await app.saved())?.movieId, other.id);
  });

  testWidgets('AC-16: Ready is never saved', (tester) async {
    final app = SavedSessionApp();
    await app.harness.pump(tester);
    await app.harness.openMovie(tester, sessionMovie.title);
    await openReadyScreen(tester);

    unawaited(
      tester
          .element(find.byType(MaterialApp))
          .read<WarningLeadTimePreference>()
          .chooseLeadTime(WarningLeadTime.tenSeconds),
    );
    await tester.pumpAndSettle();
    await app.harness.reopenAfter(tester, const Duration(minutes: 5));
    await tester.pumpAndSettle();

    expect(await app.saved(), isNull);
    expect(app.store.calls.nonNulls, isEmpty);
  });
}
