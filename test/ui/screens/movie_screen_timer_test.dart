import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../find_glyph.dart';
import '../watch_movie.dart';

final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

const _next = PlaybackPhaseLabel.next;
const _noMore = PlaybackPhaseLabel.noMore;

Future<AppHarness> _watch(WidgetTester tester, [Movie? movie]) async {
  final opened = movie ?? _movie;
  final app = AppHarness([opened]);
  await app.pump(tester);
  await app.openMovie(tester, opened.title);
  await watchMovie(tester);
  return app;
}

Future<void> _tickAt(WidgetTester tester, AppHarness app, int second) async {
  app.clock.tickAt(seconds(second));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-3: counts down to the next scare, then the following one', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickAt(tester, app, 18);
    expect(find.text(_next), findsOneWidget);
    expect(find.text('00:42'), findsOneWidget);

    await _tickAt(tester, app, 61);
    expect(find.text(_next), findsOneWidget);
    expect(find.text('00:59'), findsOneWidget);
  });

  testWidgets('AC-4: past the last scare it says no more warnings', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickAt(tester, app, 121);

    expect(find.text(_noMore), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d\d:\d\d$')), findsNothing);
  });

  // A movie with no scares can't be started (#307), so the first time the
  // timer has nothing left to warn about is once its only scare has passed.
  testWidgets('AC-4: with every scare passed it says no more warnings', (
    tester,
  ) async {
    final app = await _watch(tester, movieWithScaresAt('Quick', [seconds(0)]));
    await _tickAt(tester, app, 1);

    expect(find.text(_noMore), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-24: the control sits at the bottom and toggles', (
    tester,
  ) async {
    final app = await _watch(tester);
    final control = find.byType(PlaybackControl);

    final screenBottom = tester.getBottomLeft(find.byType(MovieScreen)).dy;
    final controlRect = tester.getRect(control);
    expect(screenBottom - controlRect.bottom, AppTimerLayout.timerBottom);
    expect(
      controlRect.top,
      greaterThan(tester.getRect(find.byType(TimerRing)).bottom),
    );

    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    // #229: the glyphs cross-fade.
    await tester.pumpAndSettle();
    expect(app.clock.isRunning, isFalse);
    expect(findGlyph(AppGlyph.play), findsOneWidget);

    await tester.tap(find.byTooltip(PlaybackControl.playLabel));
    await tester.pumpAndSettle();
    expect(app.clock.isRunning, isTrue);
    expect(findGlyph(AppGlyph.pause), findsOneWidget);
  });

  testWidgets('AC-25: the scare list is hidden while the timer runs', (
    tester,
  ) async {
    await _watch(tester);

    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(find.byType(JumpScareTile), findsNothing);
    expect(find.text(MovieScreen.jumpScaresHeading), findsNothing);
  });

  testWidgets('AC-29: ticks after the screen is gone throw nothing', (
    tester,
  ) async {
    final app = await _watch(tester);

    await app.unmount(tester);
    app.clock.tickAt(seconds(60));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
