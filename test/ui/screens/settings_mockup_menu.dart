import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

import 'settings_screen_harness.dart';

const mockupReduceMotionTitle = 'Reduce motion';
const mockupDisplayTitle = 'Display & Motion';

/// Test-only: the Display & Motion mockup's area. Its rows are copies of the
/// mockup's examples, not real settings.
final mockupDisplayArea = SettingsArea(
  title: mockupDisplayTitle,
  glyph: AppGlyph.moon,
  summary: (_) => 'Standard motion',
  sections: [
    SettingsSection(
      rows: [
        (_) => SettingsSwitchRow(
          title: mockupReduceMotionTitle,
          helpText: 'Matches your phone until you change it',
          value: false,
          onChanged: (_) {},
        ),
      ],
    ),
    SettingsSection(
      title: 'During the movie',
      rows: [
        (_) => SettingsSwitchRow(
          title: 'Keep screen on',
          helpText: 'Uses more battery and adds light in a dark theater',
          value: false,
          onChanged: (_) {},
        ),
      ],
    ),
  ],
);

/// Test-only: the Settings menu mockup's three areas, with its summaries.
final mockupSettingsMenu = SettingsMenu([
  sampleArea(
    'Warnings',
    glyph: AppGlyph.vibrate,
    summary: '3 s before · All scares',
  ),
  sampleArea('Spoilers', glyph: AppGlyph.gear, summary: 'Spoiler-free'),
  mockupDisplayArea,
]);
