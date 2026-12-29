import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builder.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../screens/settings_screen_harness.dart';

const _ios = SettingsPlatform(platform: TargetPlatform.iOS, isWeb: false);

SettingsAreaBuilder _fixed(String title) =>
    (_) => sampleArea(title);

List<String> _titles(SettingsMenu menu) => [
  for (final area in menu.areas) area.title,
];

/// A Warnings area whose vibration row exists only on phones, and whose
/// "All platforms" row exists everywhere.
SettingsArea _warnings(SettingsPlatform platform) {
  final isPhone =
      !platform.isWeb &&
      (platform.platform == TargetPlatform.iOS ||
          platform.platform == TargetPlatform.android);
  return sampleArea(
    'Warnings',
    sections: [
      sampleSection('Vibration', rowCount: isPhone ? 1 : 0),
      sampleSection('All platforms'),
    ],
  );
}

/// An area that exists only on iOS.
SettingsArea _iosOnly(SettingsPlatform platform) => sampleArea(
  'iOS only',
  sections: [
    sampleSection(
      'iOS',
      rowCount: platform.platform == TargetPlatform.iOS && !platform.isWeb
          ? 1
          : 0,
    ),
  ],
);

void main() {
  test('AC-8: one more builder gives one more area, keeping the order', () {
    final before = SettingsMenu.of([_fixed('A'), _fixed('B')], _ios);
    final after = SettingsMenu.of([
      _fixed('A'),
      _fixed('B'),
      _fixed('C'),
    ], _ios);

    expect(_titles(before), ['A', 'B']);
    expect(_titles(after), ['A', 'B', 'C']);
  });

  test('AC-8: an area keeps its title, glyph, summary and sections', () {
    final area = sampleArea('A', summary: 'On');
    final menu = SettingsMenu.of([(_) => area], _ios);

    final kept = menu.areas.single;
    expect(kept.title, area.title);
    expect(kept.glyph, area.glyph);
    expect(kept.summary, same(area.summary));
    expect(kept.sections, area.sections);
  });

  final platforms = {
    'iOS': (_ios, ['Warnings', 'iOS only'], 2),
    'Android': (
      const SettingsPlatform(platform: TargetPlatform.android, isWeb: false),
      ['Warnings'],
      2,
    ),
    'web': (
      const SettingsPlatform(platform: TargetPlatform.android, isWeb: true),
      ['Warnings'],
      1,
    ),
    'macOS': (
      const SettingsPlatform(platform: TargetPlatform.macOS, isWeb: false),
      ['Warnings'],
      1,
    ),
  };
  for (final MapEntry(key: name, value: (platform, titles, sections))
      in platforms.entries) {
    test('AC-9: on $name, empty sections drop, then empty areas hide', () {
      final menu = SettingsMenu.of([_warnings, _iosOnly], platform);

      expect(_titles(menu), titles);
      expect(menu.areas.first.sections, hasLength(sections));
      for (final area in menu.areas) {
        for (final SettingsSection section in area.sections) {
          expect(section.rows, isNotEmpty);
        }
      }
    });
  }

  test('AC-10, E-9: no builders gives no areas, and doesn\'t throw', () {
    expect(SettingsMenu.of(const [], _ios).areas, isEmpty);
    expect(SettingsMenu.empty.areas, isEmpty);
  });

  test('#225 E-9, #72 AC-35: the app ships Warnings, then Display & '
      'Motion', () {
    expect(settingsAreaBuilders, [WarningsArea.build, DisplayMotionArea.build]);
  });

  test('E-9: building the menu leaves the builders list unchanged', () {
    final builders = List<SettingsAreaBuilder>.unmodifiable([
      _fixed('A'),
      _iosOnly,
    ]);

    final menu = SettingsMenu.of(
      builders,
      const SettingsPlatform(platform: TargetPlatform.android, isWeb: false),
    );

    expect(_titles(menu), ['A']);
    expect(builders, hasLength(2));
  });
}
