import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../navigation/switch_movie_harness.dart';
import '../record_platform_messages.dart';
import '../watch_movie.dart';
import 'movie_warning_cards_harness.dart' show openWarnedMovie, warnedMovie;

final _start = find.text('Elapsed 0:00:00');
final _timer = find.byType(MovieTimerLayout);

/// Opens the first movie of a new install that never asked for warnings.
Future<AppHarness> _openOnNewInstall(WidgetTester tester) => openWarnedMovie(
  tester,
  app: AppHarness([warnedMovie], preferenceStore: InMemoryPreferenceStore()),
  backgroundAccess: BackgroundWarningAccess.notRequested,
);

void main() {
  testWidgets('#524 AC-1: on a new install one tap on Watch Movie runs the '
      'timer from 0:00, with nothing in between', (tester) async {
    final app = await _openOnNewInstall(tester);

    await tester.tap(watchButton);
    await tester.pumpAndSettle();

    expect(_timer, findsOneWidget);
    expect(_start, findsOneWidget);
    expect(playbackOf(tester).status, PlaybackStatus.playing);
    expect(find.byType(SheetShell), findsNothing);
    expect(app.backgroundWarningPermission.requests, 0);
  });

  testWidgets('#524 AC-2: the count began at the tap', (tester) async {
    final app = await _openOnNewInstall(tester);
    await watchMovie(tester);

    app.clock.tickAt(seconds(5));
    await tester.pump();

    expect(find.text('Elapsed 0:00:05'), findsOneWidget);
  });

  testWidgets('#524 AC-3: the page says when to tap Watch Movie, under it', (
    tester,
  ) async {
    await _openOnNewInstall(tester);
    final hint = find.text(
      'Tap when the movie itself begins, after trailers and ads.',
    );

    expect(hint, findsOneWidget);
    expect(
      tester.getTopLeft(hint).dy,
      greaterThan(tester.getBottomLeft(watchButton).dy),
    );
  });

  testWidgets('#524 AC-4: one Back from a timer that just started shows '
      'Movies with the movie in the bar', (tester) async {
    final app = await _openOnNewInstall(tester);
    await watchMovie(tester);

    await app.systemBack(tester);

    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.byType(MovieScreen, skipOffstage: false), findsNothing);
    expect(
      find.descendant(of: nowPlayingBar, matching: find.text('The Haunting')),
      findsOneWidget,
    );
  });

  for (final paused in [false, true]) {
    testWidgets('#524 AC-6: switching from a ${paused ? 'paused' : 'playing'} '
        'movie runs the new timer from 0:00, with nothing after the sheet', (
      tester,
    ) async {
      await openSheetOverOther(tester, paused: paused);

      await chooseOnSwitchSheet(tester);

      expectOtherPlaying(tester);
      expect(_start, findsOneWidget);
      expect(find.byType(SheetShell), findsNothing);
    });
  }

  final closings = <String, Future<void> Function(WidgetTester)>{
    SwitchMovieSheet.keepLabel: (tester) =>
        tester.tap(find.text(SwitchMovieSheet.keepLabel)),
    'the barrier': (tester) => tester.tapAt(const Offset(180, 20)),
    'system Back': (tester) => tester.binding.handlePopRoute(),
  };
  for (final paused in [false, true]) {
    for (final MapEntry(key: name, value: close) in closings.entries) {
      testWidgets('#524 AC-7: closing the sheet with $name leaves the '
          '${paused ? 'paused' : 'playing'} movie as it was', (tester) async {
        final announced = recordAnnouncements(tester);
        await browseOtherWhilePlaying(tester, paused: paused);
        announced.clear();
        await openSwitchSheet(tester);

        await close(tester);
        await tester.pumpAndSettle();

        expect(switchSheet, findsNothing);
        expect(find.byType(MovieIdleLayout), findsOneWidget);
        expect(selectionOf(tester).value, same(nowPlayingMovie));
        expect(playbackOf(tester).elapsed, seconds(5));
        expect(
          playbackOf(tester).status,
          paused ? PlaybackStatus.paused : PlaybackStatus.playing,
        );
        expect(announced, isEmpty);
      });
    }
  }

  testWidgets('#524 AC-8: after another movie has finished, Watch Movie '
      'starts with no sheet', (tester) async {
    final app = await browseOtherWhilePlaying(tester);
    app.clock.tickAt(seconds(5000));
    await tester.pumpAndSettle();

    await tester.tap(watchButton);
    await tester.pumpAndSettle();

    expect(switchSheet, findsNothing);
    expectOtherPlaying(tester);
  });
}
