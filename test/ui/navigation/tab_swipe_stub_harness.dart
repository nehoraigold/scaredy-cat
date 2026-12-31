import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';

import '../material_app_harness.dart';

const stubSwitchTitle = 'Stub switch';
const stubChoices = ['One', 'Two', 'Three'];
const moviesButton = 'Movies action';

/// An [AppShell] over two stub tabs: Movies with one button that counts its
/// taps, and Settings with a switch row and a choice selector.
class TabSwipeStubHarness {
  int moviesTaps = 0;
  bool switchOn = false;
  int choice = 0;

  Future<void> pump(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
  }) => pumpInMaterialApp(
    tester,
    Directionality(
      textDirection: direction,
      child: AppShell(destinations: [_movies(), _settings()]),
    ),
  );

  AppDestination _movies() => AppDestination(
    label: 'Movies',
    glyph: AppGlyph.movies,
    builder: (_) => Center(
      child: TextButton(
        onPressed: () => moviesTaps++,
        child: const Text(moviesButton),
      ),
    ),
  );

  AppDestination _settings() => AppDestination(
    label: 'Settings',
    glyph: AppGlyph.settings,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SettingsSwitchRow(
            title: stubSwitchTitle,
            value: switchOn,
            onChanged: (value) => setState(() => switchOn = value),
          ),
          ChoiceSelector(
            semanticLabel: 'Stub choice',
            labels: stubChoices,
            selectedIndex: choice,
            onSelected: (index) => setState(() => choice = index),
          ),
        ],
      ),
    ),
  );
}

final stubSwitch = find.byType(SettingsSwitchRow);
