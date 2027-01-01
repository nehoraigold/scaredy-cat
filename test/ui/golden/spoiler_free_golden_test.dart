import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/scare_level.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_level_card.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../screens/movie_page_harness.dart';
import '../settings/general_harness.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

/// A phone 160 dp taller, so all three rows show under an open list.
const _tallPhone = Size(360, 800);

final _screen = find.byType(MovieScreen);

void main() {
  testGolden(
    '#422 AC-35: the Movie page with spoiler-free on, the list closed',
    goldenFile: 'goldens/movie_screen_spoiler_free.png',
    subject: _screen,
    pumpState: (tester) => openMoviePage(tester, mixedMovie, spoilerFree: true),
  );

  testGolden(
    '#422 AC-35: spoiler-free on, the list open and one row expanded',
    goldenFile: 'goldens/movie_screen_spoiler_free_open.png',
    surface: _tallPhone,
    subject: _screen,
    pumpState: (tester) async {
      await openMoviePage(tester, mixedMovie, spoilerFree: true);
      await tapListHeader(tester);
      await tester.tap(find.text('Major'));
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#422 AC-35: spoiler-free on at 2x text',
    goldenFile: 'goldens/movie_screen_spoiler_free_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openMoviePage(tester, mixedMovie, spoilerFree: true);
    },
  );

  testGolden(
    '#422 AC-36: the scare level card with each level',
    goldenFile: 'goldens/scare_level_card.png',
    surface: const Size(360, 340),
    pumpState: (tester) => tester.pumpWidget(
      GoldenFrame(
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.stackGap,
            children: [
              for (final level in ScareLevel.values) ScareLevelCard(level),
            ],
          ),
        ),
      ),
    ),
  );

  testGolden(
    '#422 AC-36: the Settings menu with spoiler-free on',
    goldenFile: 'goldens/settings_menu_spoiler_free.png',
    subject: find.byType(SettingsScreen),
    pumpState: (tester) => pumpGeneralMenu(tester, stored: true),
  );

  testGolden(
    '#523 AC-21: the Settings menu on a fresh install, as with it on',
    goldenFile: 'goldens/settings_menu_spoiler_free.png',
    subject: find.byType(SettingsScreen),
    pumpState: pumpGeneralMenu,
  );

  for (final (id, name, stored) in [
    ('#422 AC-36, #523 AC-22', 'off', false),
    ('#422 AC-36', 'on', true),
  ]) {
    testGolden(
      '$id: General with spoiler-free $name',
      goldenFile: 'goldens/general_spoiler_free_$name.png',
      pumpState: (tester) => pumpGeneral(tester, stored: stored),
    );
  }

  testGolden(
    '#523 AC-20: General on a fresh install, as with spoiler-free on',
    goldenFile: 'goldens/general_spoiler_free_on.png',
    pumpState: pumpGeneral,
  );
}
