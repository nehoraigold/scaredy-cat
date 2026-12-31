import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/warning_test_offer_card.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../navigation/tab_state_harness.dart';
import '../screens/about_screen_harness.dart';
import '../screens/movies_screen_harness.dart';
import '../screens/settings_mockup_menu.dart';
import '../screens/settings_screen_harness.dart';
import '../settings/display_motion_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

void main() {
  testGolden(
    '#200: Movies, beside the movies mockup (deleted in #204)',
    goldenFile: 'goldens/mockup/movies.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      final app = await pumpMockupPhone(tester);
      await playConjuringThenLeave(tester, app);
    },
  );

  testGolden(
    '#200: Search, beside the movies_search mockup (deleted in #204)',
    goldenFile: 'goldens/mockup/movies_search.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      await pumpMockupPhone(tester);
      await searchMovies(tester, 'the');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#218: No results, beside the movies_no_results mockup (deleted in #204)',
    goldenFile: 'goldens/mockup/movies_no_results.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      await pumpMockupPhone(tester);
      await searchMovies(tester, 'zzz');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#201 AC-1: Movie, beside the movie mockup (deleted in #204)',
    goldenFile: 'goldens/mockup/movie.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      final app = await pumpMockupPhone(tester);
      await playConjuringThenLeave(tester, app);
      await app.openMovie(tester, mockupHereditary.title);
    },
  );

  testGolden(
    '#201 AC-1: the Switch movie sheet, beside the switch_movie_sheet mockup '
    '(deleted in #204)',
    goldenFile: 'goldens/mockup/switch_movie_sheet.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      final app = await pumpMockupPhone(tester);
      await playConjuringThenLeave(tester, app);
      await app.openMovie(tester, mockupHereditary.title);
      await openSwitchSheet(tester);
    },
  );

  testGolden(
    '#247 AC-14, #248 AC-12: the Settings menu, beside the settings_menu '
    'mockup (deleted in #108)',
    goldenFile: 'goldens/mockup/settings_menu.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      // The app ships no areas yet, so copies of the mockup's stand in.
      final app = await pumpMockupPhone(
        tester,
        settingsMenu: mockupSettingsMenu,
        buildInfo: mockupBuildInfo,
      );
      await playConjuringThenLeave(tester, app);
      await tapTab(tester, SettingsScreen.heading);
    },
  );

  testGolden(
    '#247 AC-14: Display & Motion, beside the settings_display_motion mockup '
    '(deleted in #108)',
    goldenFile: 'goldens/mockup/settings_display_motion.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      final app = await pumpMockupPhone(
        tester,
        settingsMenu: mockupSettingsMenu,
        buildInfo: mockupBuildInfo,
      );
      await playConjuringThenLeave(tester, app);
      await tapTab(tester, SettingsScreen.heading);
      await openArea(tester, mockupDisplayTitle);
    },
  );

  testGolden(
    '#72 AC-37: Warnings, beside the settings_warnings mockup (deleted in '
    '#108)',
    goldenFile: 'goldens/mockup/settings_warnings.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      // The shipped area: Warn me (#72) and Warn me about (#249).
      final app = await pumpMockupPhone(tester, settingsMenu: shippedMenu);
      await playConjuringThenLeave(tester, app);
      await tapTab(tester, SettingsScreen.heading);
      await openArea(tester, WarningsArea.title);
    },
  );

  final readyStates = {
    'ready_first_time': BackgroundWarningAccess.notRequested,
    'ready_offer_test': BackgroundWarningAccess.allowed,
    'ready_later': BackgroundWarningAccess.allowed,
  };
  for (final MapEntry(key: name, value: access) in readyStates.entries) {
    testGolden(
      '#188 AC-13: Ready, beside the $name mockup (deleted in #188)',
      goldenFile: 'goldens/mockup/$name.png',
      surface: mockupPhone,
      pumpState: (tester) async {
        final app = await pumpMockupPhone(tester);
        app.backgroundWarningPermission.access = access;
        await app.openMovie(tester, mockupHereditary.title);
        await openReadyScreen(tester);
        if (name == 'ready_later') {
          await tester.tap(find.text(WarningTestOfferCard.notNowLabel));
        }
        await tester.pumpAndSettle();
      },
    );
  }
}
