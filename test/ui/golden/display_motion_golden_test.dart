import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';

import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../screens/settings_screen_harness.dart';
import '../settings/display_motion_harness.dart';
import '../settings/keep_screen_on_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};

void _useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// A movie plays, then Display & Motion opens over the now-playing bar.
Future<void> _openWhilePlaying(WidgetTester tester) async {
  final app = AppHarness([nowPlayingMovie])..settingsMenu = shippedMenu;
  await app.pump(tester);
  await app.openMovie(tester, nowPlayingMovie.title);
  await watchMovie(tester);
  app.clock.tickAt(const Duration(seconds: 5));
  await tester.pump();
  await app.systemBack(tester);
  await tapBarTab(tester, SettingsScreen.heading);
  await openArea(tester, DisplayMotionArea.title);
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    for (final (name, stored) in [
      ('auto', null),
      ('on', true),
      ('off', false),
    ]) {
      testGolden(
        'AC-11: Display & Motion with Reduce motion $name at text scale '
        '$scaleName',
        goldenFile: 'goldens/display_motion_${name}_$scaleName.png',
        pumpState: (tester) async {
          _useTextScale(tester, scale);
          await pumpDisplayMotion(tester, stored: stored);
        },
      );
    }

    for (final (name, stored) in [('off', false), ('on', true)]) {
      testGolden(
        '#225 AC-14: the Settings menu with Reduce motion $name at text '
        'scale $scaleName',
        goldenFile: 'goldens/display_motion_menu_${name}_$scaleName.png',
        subject: find.byType(SettingsScreen),
        pumpState: (tester) async {
          _useTextScale(tester, scale);
          await pumpShippedSettings(tester, stored: stored);
        },
      );
    }

    testGolden(
      '#225 AC-14: Display & Motion above the now-playing bar at text scale '
      '$scaleName',
      goldenFile: 'goldens/display_motion_now_playing_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await _openWhilePlaying(tester);
      },
    );

    testGolden(
      '#250 E-11: Display & Motion with Keep screen on at text scale '
      '$scaleName',
      goldenFile: 'goldens/display_motion_keep_screen_on_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpDisplayMotion(tester);
        await tapKeepScreenOn(tester);
      },
    );

    testGolden(
      'AC-11: Display & Motion with the save error card at text scale '
      '$scaleName',
      goldenFile: 'goldens/display_motion_save_error_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        final app = await pumpDisplayMotion(tester);
        app.preferenceStore.failWrites = true;
        await chooseReduceMotion(tester, onOption);
      },
    );
  }
}
