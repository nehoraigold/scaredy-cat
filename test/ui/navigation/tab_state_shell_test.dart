import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';

import '../material_app_harness.dart';
import 'tab_state_harness.dart';

/// A stub tab with its own text field, so the test can see whether the tab's
/// state survives, and that records whether its tickers are enabled.
AppDestination _stubTab(String label, Map<String, bool> tickerModes) =>
    AppDestination(
      label: label,
      glyph: AppGlyph.about,
      builder: (_) => Builder(
        builder: (context) {
          tickerModes[label] = TickerMode.valuesOf(context).enabled;
          return Column(
            children: [
              Text('$label screen'),
              TextField(key: ValueKey('$label field')),
            ],
          );
        },
      ),
    );

AppDestination _spinnerTab(String label) => AppDestination(
  label: label,
  glyph: AppGlyph.about,
  builder: (_) => const Center(child: CircularProgressIndicator()),
);

void main() {
  testWidgets('AC-3: any list of destinations keeps each tab and its state', (
    tester,
  ) async {
    final modes = <String, bool>{};
    final tabs = [
      for (final l in ['One', 'Two', 'Three']) _stubTab(l, modes),
    ];
    await pumpInMaterialApp(tester, AppShell(destinations: tabs));
    await tester.enterText(find.byKey(const ValueKey('One field')), 'kept');

    for (final label in ['Two', 'Three']) {
      await tapTab(tester, label);
      expect(find.text('$label screen'), findsOneWidget);
      expect(find.text('One screen'), findsNothing);
    }
    await tapTab(tester, 'One');

    expect(find.text('One screen'), findsOneWidget);
    expect(find.text('kept'), findsOneWidget);
  });

  testWidgets('E-2: a hidden tab has its tickers off until selected again', (
    tester,
  ) async {
    final modes = <String, bool>{};
    final tabs = [_stubTab('One', modes), _stubTab('Two', modes)];
    await pumpInMaterialApp(tester, AppShell(destinations: tabs));
    expect(modes, {'One': true, 'Two': false});

    await tapTab(tester, 'Two');
    expect(modes, {'One': false, 'Two': true});

    await tapTab(tester, 'One');
    expect(modes, {'One': true, 'Two': false});
  });

  testWidgets('E-2: a hidden spinner does not keep animating', (tester) async {
    final tabs = [_stubTab('One', <String, bool>{}), _spinnerTab('Spinner')];
    await pumpInMaterialApp(tester, AppShell(destinations: tabs));

    await tester.tap(find.text('Spinner'));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);

    await tapTab(tester, 'One');
    expect(tester.hasRunningAnimations, isFalse);
  });
}
