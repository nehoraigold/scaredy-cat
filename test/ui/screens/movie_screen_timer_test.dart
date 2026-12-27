import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/components/playback_progress.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_scare_list.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

const _next = 'NEXT WARNING IN';
const _noMore = 'NO MORE WARNINGS';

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

  testWidgets('AC-4: a movie with no scares says no more warnings', (
    tester,
  ) async {
    await _watch(tester, movieWithScaresAt('Quiet Film', const []));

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
    expect(screenBottom - controlRect.bottom, AppSpacing.screenEdge);
    expect(
      controlRect.top,
      greaterThan(tester.getRect(find.byType(PlaybackProgress)).bottom),
    );

    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();
    expect(app.clock.isRunning, isFalse);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    await tester.tap(find.byTooltip(PlaybackControl.playLabel));
    await tester.pump();
    expect(app.clock.isRunning, isTrue);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
  });

  testWidgets('AC-25: the scare list is hidden while the timer runs', (
    tester,
  ) async {
    await _watch(tester);

    expect(find.byType(ScareCountdownHero), findsOneWidget);
    expect(find.byType(JumpScareTile), findsNothing);
    expect(find.text(MovieScareList.heading), findsNothing);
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
