import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/ui/components/elapsed_line.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../timer_harness.dart';
import 'end_movie_harness.dart';

void main() {
  final dismissals = <String, Future<void> Function(WidgetTester)>{
    'Keep watching': (tester) => tester.tap(keepWatching),
    'a scrim tap': (tester) => tester.tapAt(const Offset(20, 20)),
    'a swipe down': (tester) =>
        tester.fling(endSheet, const Offset(0, 600), 2000),
    'Back': (tester) async => tester.binding.handlePopRoute(),
  };
  for (final MapEntry(key: name, value: dismiss) in dismissals.entries) {
    testWidgets('AC-6: $name returns to the timer with the menu still open', (
      tester,
    ) async {
      final app = await startWatching(tester, endMovie);
      await openEndSheet(tester);
      app.clock.tickAt(seconds(30));
      await tester.pump();

      await dismiss(tester);
      await tester.pumpAndSettle();

      expect(endSheet, findsNothing);
      expect(find.byType(MovieScreen), findsOneWidget);
      expect(isMenuOpen(tester), isTrue);
      expect(playbackOf(tester).status, PlaybackStatus.playing);
      expect(playbackOf(tester).elapsed, seconds(30));
      expect(
        tester.widget<ElapsedLine>(find.byType(ElapsedLine)).elapsed,
        seconds(30),
      );
    });
  }

  testWidgets('AC-7: confirming with the menu open ends the movie as in #191', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, seconds(30));
    await openEndSheet(tester);
    expect(isMenuOpen(tester), isTrue);

    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieScreen), findsNothing);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(selectionOf(tester).value, isNull);
    expect(playbackOf(tester).status, PlaybackStatus.notStarted);
    expect(app.clock.elapsed, Duration.zero);
    expect(nowPlayingBars, findsNothing);
  });

  testWidgets('AC-8: the movie finishing with the menu open removes it', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await openEndMenu(tester);

    await tickTo(tester, app, endRuntime);

    expect(endMenu, findsNothing);
    expect(find.text('More options'), findsNothing);
    expect(
      tester.widget<ScreenHeader>(find.byType(ScreenHeader)).trailing,
      null,
    );
    expect(backToMovies, findsOneWidget);
  });

  testWidgets('E-6: the movie finishing mid-open leaves no menu', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tester.tap(endMenu);
    await tester.pump(const Duration(milliseconds: 100));

    await tickTo(tester, app, endRuntime);

    expect(tester.takeException(), isNull);
    expect(endMenu, findsNothing);
  });
}
