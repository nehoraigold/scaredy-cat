import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/glass/glass_surface.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_progress_ring.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/sample_movies.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/now_playing_bar_harness.dart';
import 'now_playing_harness.dart';

final _toggle = find.byType(NowPlayingToggle);

Future<void> _tapToggle(WidgetTester tester) async {
  await tester.tap(_toggle);
  await tester.pumpAndSettle();
}

double _ringProgress(WidgetTester tester) => tester
    .widget<NowPlayingProgressRing>(find.byType(NowPlayingProgressRing))
    .progress;

void main() {
  testWidgets('AC-3: tapping the ring pauses in place, with no route', (
    tester,
  ) async {
    await playThenLeave(tester);

    await _tapToggle(tester);

    expect(playbackOf(tester).status, PlaybackStatus.paused);
    expect(toggleGlyph(AppGlyph.play), findsOneWidget);
    expect(find.byType(MovieScreen), findsNothing);
  });

  testWidgets('AC-4: tapping it again resumes in place, with no route', (
    tester,
  ) async {
    await playThenLeave(tester);
    await _tapToggle(tester);

    await _tapToggle(tester);

    expect(playbackOf(tester).status, PlaybackStatus.playing);
    expect(toggleGlyph(AppGlyph.pause), findsOneWidget);
    expect(find.byType(MovieScreen), findsNothing);
  });

  testWidgets('AC-5: the title, the value and the far end open the timer', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    final points = <Offset Function()>[
      () => tester.getCenter(
        find.descendant(
          of: nowPlayingBar,
          matching: find.text(nowPlayingMovie.title),
        ),
      ),
      () => tester.getCenter(find.text('02:05')),
      () =>
          tester
              .getRect(
                find.descendant(
                  of: nowPlayingBar,
                  matching: find.byType(GlassSurface),
                ),
              )
              .centerRight -
          const Offset(8, 0),
    ];

    for (final point in points) {
      await tester.tapAt(point());
      await tester.pumpAndSettle();
      expect(find.byType(MovieScreen), findsOneWidget);
      expect(playbackOf(tester).isPlaying, isTrue);
      await app.systemBack(tester);
    }
  });

  testWidgets('AC-8: the ring keeps moving and toggling keeps its place', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    final before = _ringProgress(tester);

    app.clock.tickAt(seconds(500));
    await tester.pump();
    final after = _ringProgress(tester);
    expect(after, greaterThan(before));
    expect(toggleGlyph(AppGlyph.pause), findsOneWidget);

    await _tapToggle(tester);
    expect(_ringProgress(tester), after);
  });

  testWidgets('E-1: a finished bar has no toggle, and its ring opens the '
      'finished timer', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await playThenLeave(tester);
    app.clock.tickAt(seconds(5000));
    await tester.pumpAndSettle();

    expect(toggleGlyph(AppGlyph.play), findsNothing);
    expect(toggleGlyph(AppGlyph.pause), findsNothing);
    expect(find.bySemanticsLabel(NowPlayingToggle.resumeLabel), findsNothing);
    expect(tester.getSize(_toggle), const Size.square(48));

    await _tapToggle(tester);
    expect(find.text(MovieTimerLayout.backToMoviesLabel), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('E-3: five quick taps toggle five times and end paused', (
    tester,
  ) async {
    await playThenLeave(tester);

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(_toggle);
    }
    await tester.pumpAndSettle();

    expect(playbackOf(tester).status, PlaybackStatus.paused);
    expect(toggleGlyph(AppGlyph.play), findsOneWidget);
  });

  testWidgets('E-6: the toggle confirms no tap and vibrates nothing', (
    tester,
  ) async {
    final app = await playThenLeave(tester);

    await _tapToggle(tester);
    await _tapToggle(tester);

    expect(app.tapFeedback.tapCount, 0);
    expect(app.hapticDevice.vibrations, 0);
  });

  testWidgets('E-9: no movie playing shows no bar and no toggle', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(nowPlayingBar, findsNothing);
    expect(_toggle, findsNothing);
  });
}
