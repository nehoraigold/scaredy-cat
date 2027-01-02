import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/animation_limit_test_binding.dart';
import '../app_harness.dart';
import '../find_back_button.dart';
import '../navigation/now_playing_harness.dart';
import '../navigation/switch_movie_harness.dart';
import '../navigation/tab_edge_pull_harness.dart';
import '../navigation/tab_motion_harness.dart';
import '../navigation/tab_slide_harness.dart';
import '../navigation/tab_swipe_harness.dart';
import '../screens/about_screen_harness.dart';
import '../screens/settings_screen_harness.dart';
import '../watch_movie.dart';
import 'animation_length_harness.dart';

final _about = find.byType(AboutScreen);

double? _sheetTop(WidgetTester tester) =>
    switchSheet.evaluate().isEmpty ? null : tester.getTopLeft(switchSheet).dy;

/// Plays one movie, opens another's screen and returns the harness.
Future<AppHarness> _browseOther(WidgetTester tester) async {
  final app = await pumpChoosing(
    tester,
    choice: false,
    movies: [nowPlayingMovie, otherMovie],
  );
  await app.openMovie(tester, nowPlayingMovie.title);
  await watchMovie(tester);
  await app.systemBack(tester);
  await app.openMovie(tester, otherMovie.title);
  return app;
}

/// Taps [target] and samples the sheet over its designed time.
Future<MotionSamples> _sheetAfterTap(
  WidgetTester tester,
  Finder target,
) async {
  await tester.tap(target);
  await tester.pump();
  return sampleMotion(tester, AppMotion.sheet, () => _sheetTop(tester));
}

/// Drags the sheet down by half its height, fast enough to dismiss it.
Future<MotionSamples> _sheetAfterDrag(WidgetTester tester) async {
  await tester.fling(
    find.text(SwitchMovieSheet.heading),
    Offset(0, tester.getSize(switchSheet).height / 2),
    1000,
  );
  await tester.pump();
  return sampleMotion(tester, AppMotion.sheet, () => _sheetTop(tester));
}

void main() {
  AnimationLimitTestBinding();

  testFullLength('#555 AC-1: a tapped tab slides at full length', (
    tester,
  ) async {
    await pumpChoosing(tester, choice: false);

    await startSwitchTo(tester, 'Settings');
    return {
      'tap': await sampleMotion(
        tester,
        AppMotion.move,
        () => pagePosition(tester),
      ),
    };
  });

  testFullLength('#555 AC-1: a swipe let go mid-way settles at full length', (
    tester,
  ) async {
    await pumpChoosing(tester, choice: false);

    await (await holdSwipe(tester, -0.5)).up();
    await tester.pump();
    return {
      'settle': await sampleMotion(
        tester,
        AppMotion.move,
        () => pagePosition(tester),
      ),
    };
  });

  for (final end in TabEnd.values) {
    testFullLength('#555 AC-2: a pull past ${end.tab} returns at full '
        'length', (tester) async {
      await pumpChoosing(tester, choice: false);
      if (end == TabEnd.settings) await tapBarTab(tester, end.tab);

      await (await holdPull(tester, end)).up();
      await tester.pump();
      return {
        'return': await sampleMotion(
          tester,
          AppMotion.move,
          () => pullAt(tester, end),
        ),
      };
    });
  }

  testFullLength('#555 AC-3: About opens and closes at full length', (
    tester,
  ) async {
    await pumpChoosing(tester, choice: false);
    await tapBarTab(tester, 'Settings');
    double left() => tester.getTopLeft(_about).dx;

    await tester.tap(aboutMenuRow);
    await tester.pump();
    // The first frame of a push is offstage.
    await tester.pump();
    final push = await sampleMotion(tester, AppMotion.screenEnter, left);
    await tester.tap(screenBackButton);
    await tester.pump();
    return {
      'push': push,
      'pop': await sampleMotion(
        tester,
        AppMotion.screenExit,
        () => _about.evaluate().isEmpty ? null : left(),
      ),
    };
  });

  testFullLength('#555 AC-4: the Switch movie sheet opens and closes at full '
      'length', (tester) async {
    await _browseOther(tester);

    return {
      'entry': await _sheetAfterTap(tester, watchButton),
      'exit': await _sheetAfterTap(tester, find.text(SwitchMovieSheet.keepLabel)),
    };
  });

  testFullLength(
    '#555 AC-4: a sheet dragged down leaves as with the phone setting off',
    (tester) async {
      await _browseOther(tester);
      await openSwitchSheet(tester);

      return {'drag': await _sheetAfterDrag(tester)};
    },
    checked: (samples, {reason}) {
      final [start!, quarter!, ..., end] = samples;
      expect(quarter, greaterThan(start), reason: reason);
      expect(end, isNull, reason: 'dismissed');
    },
  );
}
