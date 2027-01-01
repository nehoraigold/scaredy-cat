import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/glass/glass_fade.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/sample_movies.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../large_text_phone.dart';
import '../pump_each_frame.dart';
import '../screens/movies_screen_harness.dart';
import '../watch_movie.dart';
import 'now_playing_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'search_motion_harness.dart';
import 'tab_slide_harness.dart';

final _listStates = <String, AppHarness Function()>{
  'loading': () => AppHarness.reading(
    FakeMovieReader.returning(SampleMovies.two)..held = Completer<void>(),
  ),
  'failed': () =>
      AppHarness.reading(FakeMovieReader.failing(const MovieNetworkFailure())),
  'empty': () => AppHarness(const []),
  'showing no match': () => AppHarness(SampleMovies.two),
};

final _playbackStates = <String, void Function(WidgetTester, AppHarness)>{
  'playing': (_, _) {},
  'paused exactly at a scare': (tester, app) {
    app.clock.tickAt(seconds(130));
    playbackOf(tester).pause();
  },
  'finished': (_, app) => app.clock.tickAt(seconds(5000)),
};

/// What the now-playing bar says, apart from where it is.
(String, Object, double) _shown(WidgetTester tester) {
  final bar = tester.widget<NowPlayingBar>(nowPlayingBar);
  return (bar.title, bar.phase, bar.progress);
}

void main() {
  testWidgets('#546 E-5: at 2x text on a 320 dp phone with a long query, every '
      'frame fits and keeps its height', (tester) async {
    useLargeTextOnPhone(tester, surface: const Size(320, 640));
    await playThenLeave(tester);
    void expectFits() {
      expect(tester.takeException(), isNull);
      for (final part in [tabBar, searchField, searchButton]) {
        if (part.evaluate().isEmpty) continue;
        expect(tester.getSize(part).height, AppSizes.dock);
      }
    }

    await tester.tap(searchButton);
    await pumpEachFrame(tester, expectFits);
    await tester.enterText(movieSearchInput, 'a very long title ' * 5);
    await tester.pump();
    expectFits();
    await tester.tap(searchButton);
    await pumpEachFrame(tester, expectFits);
  });

  _listStates.forEach((name, createApp) {
    testWidgets('#546 E-6: with the list $name, search opens, turns around and '
        'closes', (tester) async {
      await createApp().pump(tester);

      await tapSearchButton(tester);
      tester.testTextInput.enterText('zzz');
      await tester.pump(ms(50));
      await tapSearchButton(tester);
      await tester.pump(ms(50));
      await tapSearchButton(tester);
      tester.testTextInput.enterText('zzz');
      await tester.pump(AppMotion.move);
      expect(searchProgress(tester), atPosition(1));
      await tapSearchButton(tester);
      await tester.pump(AppMotion.move);

      expect(tester.takeException(), isNull);
      expect(searchProgress(tester), atPosition(0));
      expect(searchField, findsNothing);
      await AppHarness(const []).unmount(tester);
    });
  });

  _playbackStates.forEach((name, reachState) {
    testWidgets('#546 E-7: $name, the now-playing bar comes back as it was, '
        'with no entrance of its own', (tester) async {
      usePhone(tester);
      final app = await playThenLeave(tester);
      reachState(tester, app);
      await tester.pumpAndSettle();
      final closed = barLook(tester);
      final shown = _shown(tester);
      final elapsed = playbackOf(tester).elapsed;
      final check = barHoldsTogether(tester, closed);

      await openSearch(tester);
      await tapSearchButton(tester);
      await expectSearchMoves(tester, from: 1, to: 0, check: check);
      expect(barLook(tester), closed);

      await tapSearchButton(tester);
      await tester.pump(ms(50));
      final turn = searchProgress(tester);
      await tapSearchButton(tester);
      await expectSearchMoves(tester, from: turn, to: 0, check: check);
      expect(barLook(tester), closed);

      expect(_shown(tester), shown);
      expect(playbackOf(tester).elapsed, elapsed);
    });
  });

  testWidgets('#546 E-7: a playing timer counts on through search', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    await tapSearchButton(tester);
    await tester.pump(ms(50));

    app.clock.tickAt(seconds(20));
    await tester.pump();
    expect(playbackOf(tester).elapsed, seconds(20));
    await tapSearchButton(tester);
    await tester.pumpAndSettle();

    expect(playbackOf(tester).isPlaying, isTrue);
    expect(find.text('01:50'), findsOneWidget);
  });

  testWidgets('#546 E-8: after a movie started from a result, closing search '
      'fades its bar in at rest', (tester) async {
    usePhone(tester);
    final app = AppHarness([nowPlayingMovie, otherMovie]);
    await app.pump(tester);
    await searchMovies(tester, nowPlayingMovie.title);
    await app.openMovie(tester, nowPlayingMovie.title);
    await watchMovie(tester);
    await app.systemBack(tester);
    expect(searchOf(tester).isOpen, isTrue);
    expect(nowPlayingBar, findsNothing);
    final button = tester.getRect(searchButton);

    await tapSearchButton(tester);
    final bar = tester.getRect(nowPlayingBar);
    var opacity = 0.0;
    await expectSearchMoves(
      tester,
      from: 1,
      to: 0,
      check: () {
        expect(tester.getRect(nowPlayingBar), bar);
        expect(tester.getRect(searchButton), button);
        final now = GlassFade.of(tester.element(nowPlayingBar));
        expect(now, greaterThanOrEqualTo(opacity));
        opacity = now;
      },
    );
    expect(opacity, 1);
  });

  testWidgets('#546 E-10: a movie opened mid-opening leaves search open, with '
      'its query, to come back to', (tester) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    await tapSearchButton(tester);
    tester.testTextInput.enterText('haunt');
    await tester.pump(ms(50));

    await tester.tap(movieCardFor(SampleMovies.haunting.title));
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsOneWidget);
    await app.systemBack(tester);

    expect(searchOf(tester).isOpen, isTrue);
    expect(searchProgress(tester), 1);
    expect(tabBar, findsNothing);
    expect(searchFieldText(tester), 'haunt');
  });
}
