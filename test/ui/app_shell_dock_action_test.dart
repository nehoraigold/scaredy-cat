import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/home_tab.dart';

import 'material_app_harness.dart';

AppDestination _fake(String label) => AppDestination(
  label: label,
  glyph: AppGlyph.about,
  builder: (_) => Text('$label screen'),
);

final _tabs = [_fake('Home'), _fake('Other')];

const _actionKey = Key('dock action');

/// The [HomeTab] the shell handed its dock action on the last build.
late HomeTab _home;

Widget _recordingAction(HomeTab home) {
  _home = home;
  return const SizedBox.square(key: _actionKey, dimension: 48);
}

int _selectedIndex(WidgetTester tester) =>
    tester.widget<GlassTabBar>(find.byType(GlassTabBar)).selectedIndex;

void main() {
  testWidgets('AC-17: with no dock action the tab bar shows alone', (
    tester,
  ) async {
    await pumpInMaterialApp(tester, AppShell(destinations: _tabs));

    expect(find.byType(GlassTabBar), findsOneWidget);
    expect(find.byKey(_actionKey), findsNothing);
  });

  testWidgets('AC-1: the dock action shows beside the tab bar on every tab', (
    tester,
  ) async {
    await pumpInMaterialApp(
      tester,
      AppShell(destinations: _tabs, dockAction: _recordingAction),
    );

    for (final tab in _tabs) {
      await tester.tap(find.text(tab.label));
      await tester.pump();
      final bar = tester.getRect(find.byType(GlassTabBar));
      expect(
        tester.getRect(find.byKey(_actionKey)).left,
        greaterThan(bar.right),
      );
    }
  });

  testWidgets('AC-12: the home tab carries the first label and whether it '
      'is selected', (tester) async {
    await pumpInMaterialApp(
      tester,
      AppShell(destinations: _tabs, dockAction: _recordingAction),
    );
    expect(_home.label, 'Home');
    expect(_home.isSelected, isTrue);

    await tester.tap(find.text('Other'));
    await tester.pump();

    expect(_home.label, 'Home');
    expect(_home.isSelected, isFalse);
  });

  testWidgets('AC-22: selecting home from another tab shows home; again '
      'changes nothing', (tester) async {
    await pumpInMaterialApp(
      tester,
      AppShell(destinations: _tabs, dockAction: _recordingAction),
    );
    await tester.tap(find.text('Other'));
    await tester.pump();

    _home.select();
    await tester.pump();
    expect(_selectedIndex(tester), 0);
    expect(find.text('Home screen'), findsOneWidget);

    _home.select();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(_selectedIndex(tester), 0);
    expect(_home.isSelected, isTrue);
  });
}
