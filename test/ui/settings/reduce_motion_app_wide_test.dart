import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/switch_movie_harness.dart';
import '../watch_movie.dart';
import 'display_motion_harness.dart';

Duration _sheetDuration(WidgetTester tester, Finder finder) =>
    AppMotion.duration(tester.element(finder.first), AppMotion.sheet);

Future<void> _choose(WidgetTester tester, {required bool reduced}) async {
  await preferenceOf(tester).choose(value: reduced);
  await tester.pump();
}

const _platforms = {
  'iOS': SettingsPlatform(platform: TargetPlatform.iOS, isWeb: false),
  'Android': SettingsPlatform(platform: TargetPlatform.android, isWeb: false),
  'web': SettingsPlatform(platform: TargetPlatform.android, isWeb: true),
};

void main() {
  testWidgets('AC-8: a pushed screen and the Switch movie sheet change '
      'durations at once', (tester) async {
    await openSheetOverOther(tester);
    final pushed = find.byType(MovieScreen, skipOffstage: false);

    await _choose(tester, reduced: true);
    expect(_sheetDuration(tester, switchSheet), Duration.zero);
    expect(_sheetDuration(tester, pushed), Duration.zero);

    await _choose(tester, reduced: false);
    expect(_sheetDuration(tester, switchSheet), AppMotion.sheet);
    expect(_sheetDuration(tester, pushed), AppMotion.sheet);
  });

  testWidgets('AC-9: flipping the choice keeps the Navigator, a pushed route '
      'and its state', (tester) async {
    await AppHarness(const []).pump(tester);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: TextField()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'typed');
    final field = tester.state(find.byType(EditableText));

    for (final reduced in [true, false]) {
      await _choose(tester, reduced: reduced);
      expect(tester.state(find.byType(Navigator).first), same(navigator));
      expect(tester.state(find.byType(EditableText)), same(field));
      expect(find.text('typed'), findsOneWidget);
    }
  });

  for (final MapEntry(key: name, value: platform) in _platforms.entries) {
    test('AC-10, #72 AC-35: Warnings and Display & Motion are listed on '
        '$name', () {
      final menu = SettingsMenu.of(settingsAreaBuilders, platform);

      expect(menu.areas.map((area) => area.title), [
        WarningsArea.title,
        DisplayMotionArea.title,
      ]);
    });
  }

  testWidgets('AC-10: the menu summary follows the effective value after a '
      'toggle and Back', (tester) async {
    final app = await pumpShippedSettings(tester);
    expect(displayMotionSummary(tester), isNull);

    for (final (option, expected) in [
      (onOption, DisplayMotionArea.reducedSummary),
      (offOption, null),
    ]) {
      await tester.tap(find.text(DisplayMotionArea.title));
      await tester.pumpAndSettle();
      await chooseReduceMotion(tester, option);
      await app.systemBack(tester);

      expect(displayMotionSummary(tester), expected);
    }
  });

  for (final reduced in [false, true]) {
    testWidgets('AC-13: with reduce motion ${reduced ? 'on' : 'off'}, the '
        'scare still warns once and the timer runs', (tester) async {
      final movie = movieWithScaresAt('Movie A', [seconds(5)]);
      final app = AppHarness([movie]);
      await app.pump(tester);
      await _choose(tester, reduced: reduced);
      await app.openMovie(tester, movie.title);
      await watchMovie(tester);

      app.clock
        ..tickAt(seconds(4))
        ..tickAt(seconds(6));
      await tester.pump();

      expect(app.alert.warned, [movie.jumpScares.single]);
      expect(app.clock.isRunning, isTrue);
    });
  }

  testWidgets('E-9: the app provides one ReduceMotionPreference', (
    tester,
  ) async {
    await AppHarness(const []).pump(tester);
    final context = tester.element(find.byType(MaterialApp));

    expect(context.read<ReduceMotionPreference>(), isNotNull);
    expect(preferenceOf(tester), same(context.read<ReduceMotionPreference>()));
  });
}
