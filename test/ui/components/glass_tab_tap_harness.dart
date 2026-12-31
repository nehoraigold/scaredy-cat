import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glass/glass_tab.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';

/// A two-tab [GlassTabBar] that selects what it is told and records every
/// selection, in order.
class GlassTabTapHarness {
  final selections = <int>[];

  Future<void> pump(WidgetTester tester, {bool reduceMotion = false}) =>
      tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduceMotion),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: StatefulBuilder(builder: _bar),
            ),
          ),
        ),
      );

  Widget _bar(BuildContext context, StateSetter setState) {
    final selected = selections.isEmpty ? 0 : selections.last;
    return GlassTabBar(
      destinations: [_destination('Movies'), _destination('Settings')],
      selectedIndex: selected,
      position: AlwaysStoppedAnimation(selected.toDouble()),
      onSelected: (index) => setState(() => selections.add(index)),
    );
  }

  static AppDestination _destination(String label) => AppDestination(
    label: label,
    glyph: AppGlyph.movies,
    builder: (_) => const SizedBox(),
  );

  /// The tab labeled [label].
  static Finder tab(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(GlassTab));

  /// The one InkWell under [tab].
  static InkWell inkIn(WidgetTester tester, Finder tab) =>
      tester.widget(find.descendant(of: tab, matching: find.byType(InkWell)));
}
