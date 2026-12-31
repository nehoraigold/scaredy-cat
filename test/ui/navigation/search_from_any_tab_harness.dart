import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/tab_page_stack.dart';

import '../screens/movies_screen_harness.dart';

/// Every tab's label, Movies first.
final allTabs = [for (final tab in appDestinations) tab.label];

/// The tabs other than Movies.
final otherTabs = allTabs.skip(1).toList();

final searchButton = find.byType(MovieSearchButton);

MovieSearch searchOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<MovieSearch>();

/// The index of the tab whose screen shows, whatever the bar says.
int shownTab(WidgetTester tester) {
  final shown = tester.widget<TabPageStack>(find.byType(TabPageStack)).shown;
  expect(shown, shown.roundToDouble(), reason: 'one whole tab shows');
  return shown.round();
}

/// Tab bars in the tree, even fading out, that show Movies selected.
Iterable<GlassTabBar> moviesTabBars(WidgetTester tester) => tester
    .widgetList<GlassTabBar>(find.byType(GlassTabBar))
    .where((bar) => bar.selectedIndex == 0);

bool searchFieldFocused(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: movieSearchInput,
        matching: find.byType(EditableText),
      ),
    )
    .focusNode
    .hasFocus;

/// Turns on reduce motion for this test.
void disableAnimations(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
