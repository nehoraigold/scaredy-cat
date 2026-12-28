import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';

import '../screens/movies_screen_harness.dart';

/// Enough movies that the Movies list scrolls, half of them matching "night",
/// so a query still leaves a list that scrolls.
final scrollableMovies = [
  for (var i = 1; i <= 20; i++) ...[
    Movie(id: 'test-night-$i', title: 'Night $i', jumpScares: const []),
    Movie(id: 'test-day-$i', title: 'Day $i', jumpScares: const []),
  ],
];

/// Taps the bottom-navigation tab labeled [label] and waits for it to settle.
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Leaves Movies for Settings and comes back.
Future<void> roundTripThroughSettings(WidgetTester tester) async {
  await tapTab(tester, 'Settings');
  await tapTab(tester, 'Movies');
}

/// How far the Movies list is scrolled, in logical pixels.
double moviesScrollOffset(WidgetTester tester) =>
    tester.state<ScrollableState>(moviesScrollable).position.pixels;

/// Drags the Movies list up by [distance] and waits for it to settle.
Future<void> scrollMovies(WidgetTester tester, double distance) async {
  await tester.drag(moviesScrollable, Offset(0, -distance));
  await tester.pumpAndSettle();
}

/// The selected index of the bottom navigation bar.
int selectedTab(WidgetTester tester) =>
    tester.widget<GlassTabBar>(find.byType(GlassTabBar)).selectedIndex;
