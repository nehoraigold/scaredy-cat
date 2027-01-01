import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_dock_row.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/search_transition.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';

import '../material_app_harness.dart';
import 'search_from_any_tab_harness.dart';
import 'search_motion_harness.dart';

Widget _tabBar({double? contentWidth}) => GlassTabBar(
  destinations: appDestinations,
  selectedIndex: 0,
  position: const AlwaysStoppedAnimation(0),
  onSelected: (_) {},
  contentWidth: contentWidth,
);

/// Where each part of the row is at [progress], from the row's start edge.
Future<Map<String, (double, double)>> _placesFromStart(
  WidgetTester tester,
  double progress,
  TextDirection direction,
) async {
  await pumpInMaterialApp(
    tester,
    Directionality(
      textDirection: direction,
      child: SearchDockRow(
        transition: SearchTransition(progress, isOpen: progress > 0),
        opening: 0,
        home: HomeTab(label: 'Movies', isSelected: true, select: () {}),
        tabBar: _tabBar,
        onQueryChanged: (_) {},
      ),
    ),
  );
  final row = tester.getRect(find.byType(SearchDockRow));
  (double, double) fromStart(Rect part) => switch (direction) {
    TextDirection.ltr => (part.left - row.left, part.right - row.left),
    TextDirection.rtl => (row.right - part.right, row.right - part.left),
  };
  return {
    for (final (name, part) in [
      ('tab bar', tabBar),
      ('Movies', find.text('Movies')),
      ('field', searchField),
      ('hint', find.text(MovieSearchField.hint)),
      ('button', searchButton),
      ('magnifying glass', magnifyingGlass),
    ])
      if (part.evaluate().isNotEmpty) name: fromStart(tester.getRect(part)),
  };
}

void main() {
  for (final progress in [0.0, 0.5, 1.0]) {
    testWidgets('#546 E-9: at $progress, right-to-left mirrors every part', (
      tester,
    ) async {
      usePhone(tester);
      final ltr = await _placesFromStart(tester, progress, TextDirection.ltr);
      final rtl = await _placesFromStart(tester, progress, TextDirection.rtl);

      expect(rtl.keys, ltr.keys);
      for (final MapEntry(key: part, value: (start, end)) in ltr.entries) {
        expect(rtl[part]!.$1, closeTo(start, 1e-6), reason: part);
        expect(rtl[part]!.$2, closeTo(end, 1e-6), reason: part);
      }
    });
  }
}
