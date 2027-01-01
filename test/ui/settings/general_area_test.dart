import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/build_info/build_mode.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_section_view.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/platform_call_recorder.dart';
import '../../fakes/settings_platforms.dart';
import '../screens/movie_page_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'general_harness.dart';
import 'keep_screen_on_harness.dart';

const _platforms = {
  'iOS': SettingsPlatforms.iOS,
  'Android': SettingsPlatforms.android,
  'web': SettingsPlatforms.web,
  'macOS': SettingsPlatforms.macOS,
};

SettingsMenu _shipped(SettingsPlatform on, BuildMode buildMode) =>
    SettingsMenu.of(
      settingsAreaBuilders,
      SettingsPlatform(
        platform: on.platform,
        isWeb: on.isWeb,
        warningDestination: on.warningDestination,
        buildMode: buildMode,
      ),
    );

void main() {
  for (final MapEntry(key: name, value: platform) in _platforms.entries) {
    for (final mode in BuildMode.values) {
      testWidgets('#422 AC-8: on $name in a ${mode.name} build, General is '
          'first with one Spoiler-free switch, on until chosen', (
        tester,
      ) async {
        await pumpSettings(
          tester,
          _shipped(platform, mode),
          preferenceStore: InMemoryPreferenceStore(),
        );

        final rows = tester
            .widgetList<SettingsAreaRow>(find.byType(SettingsAreaRow))
            .toList();
        expect(rows.first.title, 'General');
        expect(rows.first.glyph, AppGlyph.gear);
        expect(rows[1].title, 'Warnings');

        await openArea(tester, 'General');
        expect(find.byType(SettingsSectionView), findsOneWidget);
        expect(find.byType(SectionHeading), findsNothing);
        expect(find.byType(SettingsSwitch), findsOneWidget);
        expect(find.text('Spoiler-free'), findsOneWidget);
        expect(
          find.text('Show only what you need to brace for the next scare'),
          findsOneWidget,
        );
        expect(spoilerFreeValue(tester), isTrue);
      });
    }
  }

  testWidgets('#422 AC-9: the menu row says Spoiler-free only while it is '
      'on', (tester) async {
    final app = await pumpGeneralMenu(tester, stored: false);
    expect(generalSummary(tester), isNull);

    for (final expected in ['Spoiler-free', null]) {
      await openArea(tester, 'General');
      await tapSpoilerFree(tester);
      await app.systemBack(tester);

      expect(generalSummary(tester), expected);
      expect(
        find.text('Spoiler-free'),
        expected == null ? findsNothing : findsOneWidget,
      );
    }
  });

  for (final turnedOn in [true, false]) {
    testWidgets('#422 AC-10: turning it ${turnedOn ? 'on' : 'off'} survives '
        'a restart', (tester) async {
      final app = await pumpGeneral(
        tester,
        stored: !turnedOn,
        movies: [mixedMovie],
      );
      await tapSpoilerFree(tester);

      await app.remount(tester);
      await app.openMovie(tester, mixedMovie.title);
      turnedOn ? expectSpoilerFreeLook() : expectFullLook();

      await app.systemBack(tester);
      await tapBarTab(tester, SettingsScreen.heading);
      expect(generalSummary(tester), turnedOn ? 'Spoiler-free' : null);
      await openArea(tester, 'General');
      expect(spoilerFreeValue(tester), turnedOn);
    });
  }

  for (final (name, target) in [
    ('row', find.text('Spoiler-free')),
    ('switch', spoilerFreeSwitch),
  ]) {
    testWidgets('#422 AC-11: each tap on the $name flips it once with one '
        'confirmed tap and no sound', (tester) async {
      final calls = PlatformCallRecorder.start(tester);
      final app = await pumpGeneral(tester, stored: false);

      for (final (index, expected) in [true, false].indexed) {
        await tester.tap(target);
        await tester.pumpAndSettle();

        expect(spoilerFreeValue(tester), expected);
        expect(app.tapFeedback.tapCount, index + 1);
      }
      expect(app.hapticDevice.vibrations, 0);
      expect(calls.sounds, 0);
      expect(calls.haptics, isEmpty);
    });
  }

  testWidgets('#422 AC-11: two quick taps confirm twice and store off', (
    tester,
  ) async {
    final app = await pumpGeneral(tester, stored: false);

    // A frame apart, before the switch has finished moving.
    await tester.tap(find.text('Spoiler-free'));
    await tester.pump();
    await tester.tap(find.text('Spoiler-free'));
    await tester.pumpAndSettle();

    expect(app.tapFeedback.tapCount, 2);
    expect(spoilerFreeValue(tester), isFalse);
    expect(
      await app.preferenceStore.readBool(SpoilerFreePreference.key),
      isFalse,
    );
  });

  testWidgets('#422 AC-11: Keep screen on still confirms no tap', (
    tester,
  ) async {
    final app = await openDisplayMotionWhilePlaying(tester);
    app.tapFeedback.reset();

    await tapKeepScreenOn(tester);

    expect(keepScreenOnValue(tester), isTrue);
    expect(app.tapFeedback.tapCount, 0);
  });
}
