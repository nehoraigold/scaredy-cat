import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_dock.dart';
import 'package:scaredy_cat/ui/navigation/routes/about_route.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../screens/about_screen_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'tab_state_harness.dart';

final _back = find.descendant(
  of: find.byType(AboutScreen),
  matching: find.descendant(
    of: find.byType(ScreenHeader),
    matching: find.byType(GlassIconButton),
  ),
);

double _settingsOffset(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SettingsScreen, skipOffstage: false),
            matching: find.byType(Scrollable, skipOffstage: false),
          )
          .first,
    )
    .position
    .pixels;

void main() {
  testWidgets('#248 AC-4: the About row pushes About, with the #204 content '
      'under the shared header', (tester) async {
    await openAbout(tester, info: mockupBuildInfo);

    expect(
      ModalRoute.of(tester.element(find.byType(AboutScreen))),
      isA<AboutRoute>(),
    );
    expect(
      tester.widget<ScreenHeader>(inAbout(find.byType(ScreenHeader))).title,
      AboutScreen.heading,
    );
    expect(aboutBody, findsOneWidget);
    expect(aboutBuildInfo(mockupBuildInfo), findsOneWidget);
  });

  testWidgets('#248 E-5: About has no tab bar and no search dock', (
    tester,
  ) async {
    await openAbout(tester);

    expect(find.byType(GlassTabBar).hitTestable(), findsNothing);
    expect(find.byType(MovieSearchDock).hitTestable(), findsNothing);
  });

  testWidgets('#248 AC-5: the back button and system Back return to Settings, '
      'with its tab still selected', (tester) async {
    final app = await openAbout(tester);

    await tester.tap(_back);
    await tester.pumpAndSettle();
    expect(find.byType(AboutScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(selectedTab(tester), 1);

    await tester.tap(aboutMenuRow);
    await tester.pumpAndSettle();
    await app.systemBack(tester);
    expect(find.byType(AboutScreen), findsNothing);
    expect(selectedTab(tester), 1);
  });

  testWidgets('#248 AC-5: the Settings scroll position survives About', (
    tester,
  ) async {
    final app = await pumpSettings(
      tester,
      SettingsMenu([for (var i = 1; i <= 12; i++) sampleArea('Area $i')]),
    );
    await tester.scrollUntilVisible(aboutMenuRow, 200);
    await tester.pumpAndSettle();
    final offset = _settingsOffset(tester);
    expect(offset, greaterThan(0));

    await tester.tap(aboutMenuRow);
    await tester.pumpAndSettle();
    await app.systemBack(tester);

    expect(_settingsOffset(tester), offset);
  });

  testWidgets('#248 E-1: two taps in one frame push one About, and one Back '
      'returns to Settings', (tester) async {
    final app = await pumpSettings(tester, SettingsMenu.empty);

    await tester.tap(aboutMenuRow);
    // The pushed route already covers the menu, which is the point.
    await tester.tap(aboutMenuRow, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(AboutScreen), findsOneWidget);

    await app.systemBack(tester);
    expect(find.byType(AboutScreen, skipOffstage: false), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('#248 E-2: two quick taps on Back pop About only', (
    tester,
  ) async {
    await openAbout(tester);

    await tester.tap(_back);
    await tester.tap(_back, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(AboutScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(GlassTabBar), findsOneWidget);
  });

  testWidgets('#248 E-7: with reduce motion on, About opens and closes with '
      'no slide', (tester) async {
    useReduceMotion(tester);
    final app = await pumpSettings(tester, SettingsMenu.empty);

    await tester.tap(aboutMenuRow);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.getTopLeft(find.byType(AboutScreen)).dx, 0);
    await tester.pumpAndSettle();

    await app.systemBack(tester);
    expect(find.byType(AboutScreen), findsNothing);
  });
}
