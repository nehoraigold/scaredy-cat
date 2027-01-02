import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/animation_limit_test_binding.dart';
import '../../fakes/long_movies.dart';
import '../navigation/now_playing_harness.dart' show nowPlayingMovie;
import '../navigation/now_playing_slot_motion_harness.dart';
import '../pull_to_refresh_driver.dart';
import '../screens/dot_drag_harness.dart';
import '../screens/end_movie_harness.dart' show endMenu;
import '../screens/movie_summary_harness.dart';
import '../screens/settings_screen_harness.dart';
import '../screens/timer_ring_harness.dart';
import '../watch_movie.dart';
import 'animation_length_harness.dart';
import 'general_harness.dart' show spoilerFreeSwitch;

final _arrow = find.descendant(
  of: PullToRefreshDriver.indicator,
  matching: find.byType(RotationTransition),
);

/// The switch's thumb, the last thing drawn in its track.
final _thumb = find
    .descendant(of: spoilerFreeSwitch, matching: find.byType(Container))
    .last;

/// Taps [target] and samples [value] over [length].
Future<MotionSamples> _afterTap(
  WidgetTester tester,
  Finder target,
  Duration length,
  double Function() value,
) async {
  await tester.tap(target);
  await tester.pump();
  return sampleMotion(tester, length, value);
}

void main() {
  AnimationLimitTestBinding();

  testFullLength('#555 AC-5: a Movie page section expands and collapses at '
      'full length', (tester) async {
    final movie = describedMovie();
    final app = await pumpChoosing(tester, choice: false, movies: [movie]);
    await app.openMovie(tester, movie.title);
    double height() => tester.getSize(summaryCard).height;

    return {
      for (final move in ['expand', 'collapse'])
        move: await _afterTap(tester, summaryHeader, AppMotion.move, height),
    };
  });

  testWidgets('#555 AC-6: while refreshing, the arrow turns once per turn', (
    tester,
  ) async {
    removeAnimations(tester);
    await pumpChoosing(
      tester,
      choice: false,
      app: PullToRefreshDriver.backendApp(),
    );
    await PullToRefreshDriver.pullAndRelease(tester);
    double turns() => tester.widget<RotationTransition>(_arrow).turns.value;

    for (var quarter = 1; quarter < 4; quarter++) {
      final before = turns();
      await tester.pump(AppMotion.refreshTurn ~/ 4);
      expect((turns() - before) % 1, closeTo(0.25, 0.01));
    }
    await PullToRefreshDriver.finishRefresh(tester);
  });

  testFullLength('#555 AC-6: after a refresh the list slides back at full '
      'length', (tester) async {
    await pumpChoosing(
      tester,
      choice: false,
      app: PullToRefreshDriver.backendApp(),
    );
    await PullToRefreshDriver.pullAndRelease(tester);

    await tester.pump(AppMotion.refreshTurn);
    await tester.pump();
    return {
      'slide back': await sampleMotion(
        tester,
        AppMotion.move,
        () => PullToRefreshDriver.holdExtent(tester),
      ),
    };
  });

  testFullLength('#555 AC-7: the timer menu and the held dot animate at full '
      'length', (tester) async {
    final app = await pumpChoosing(tester, choice: false, movies: [longMovie]);
    await app.openMovie(tester, longMovie.title);
    await watchMovie(tester);
    app.clock.tickAt(minutes(25));
    await tester.pumpAndSettle();
    double menuWidth() => tester.getSize(endMenu).width;

    final open = await _afterTap(tester, endMenu, AppMotion.move, menuWidth);
    final close = await _afterTap(
      tester,
      find.byType(TimerRing),
      AppMotion.move,
      menuWidth,
    );
    final finger = await DotFinger.press(tester);
    await tester.pump(AppMotion.dotHold);
    await tester.pump();
    final halo = await sampleMotion(
      tester,
      AppMotion.quick,
      () => ringPainter(tester).haloOpacity,
    );
    await finger.cancel();
    return {'open': open, 'close': close, 'halo': halo};
  });

  testFullLength('#555 AC-8: a Settings switch slides at full length', (
    tester,
  ) async {
    await pumpChoosing(tester, choice: false);
    await tapBarTab(tester, 'Settings');
    await openArea(tester, GeneralArea.title);

    return {
      'thumb': await _afterTap(
        tester,
        find.text(SpoilerFreeRow.title),
        AppMotion.quick,
        () => tester.getTopLeft(_thumb).dx,
      ),
    };
  });

  testFullLength('#555 AC-8: the now-playing bar fades in and its slot grows '
      'at full length', (tester) async {
    await pumpChoosing(tester, choice: false, movies: [nowPlayingMovie]);

    await startSession(tester);
    final opacity = <double?>[];
    final height = await sampleMotion(tester, AppMotion.fade, () {
      opacity.add(barOpacity(tester));
      return slotHeight(tester);
    });
    return {'opacity': opacity, 'height': height};
  });
}
