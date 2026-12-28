import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass_tab.dart';
import 'package:scaredy_cat/ui/components/sliding_tab_pill.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

final halfFade = AppMotion.fade ~/ 2;

/// Each tab's label and the screen it shows, in bar order.
const tabScreens = {
  'Movies': MoviesScreen,
  'Settings': SettingsScreen,
  'About': AboutScreen,
};

Finder inBar(Finder finder) =>
    find.descendant(of: find.byType(GlassTabBar), matching: finder);

/// [tab]'s screen, found even while it is offstage.
Finder screenOf(String tab) =>
    find.byType(tabScreens[tab]!, skipOffstage: false);

/// Whether [tab]'s screen is laid out and painted, even while fading.
bool isShown(String tab) => find.byType(tabScreens[tab]!).evaluate().isNotEmpty;

double contentOpacity(WidgetTester tester, String tab) => tester
    .widget<Opacity>(
      find.ancestor(of: screenOf(tab), matching: find.byType(Opacity)).first,
    )
    .opacity;

double contentTop(WidgetTester tester, String tab) =>
    tester.getTopLeft(screenOf(tab)).dy;

Rect pillRect(WidgetTester tester) => tester.getRect(
  find.descendant(
    of: find.byType(SlidingTabPill),
    matching: find.byType(DecoratedBox),
  ),
);

Rect cellRect(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: inBar(find.text(label)), matching: find.byType(GlassTab)),
);

/// Taps [label] in the tab bar and pumps the one frame that starts the
/// switch.
Future<void> startSwitchTo(WidgetTester tester, String label) async {
  await tester.tap(inBar(find.text(label)));
  await tester.pump();
}

/// Pumps the frame after [duration] has passed, so an animation that lasts
/// exactly [duration] reports itself finished.
Future<void> pumpPast(WidgetTester tester, Duration duration) async {
  await tester.pump(duration);
  await tester.pump();
}

bool isBetween(double value, double a, double b) =>
    value > (a < b ? a : b) && value < (a < b ? b : a);
