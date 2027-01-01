import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/settings_platforms.dart';
import '../app_harness.dart';
import '../large_text_phone.dart';
import 'settings_screen_harness.dart';

final _rows = find.descendant(
  of: find.byType(AboutMenuCard),
  matching: find.byType(SettingsAreaRow),
);

/// The About row: the card's last.
final _row = _rows.last;

const _platforms = {
  TargetPlatform.android: SettingsPlatforms.android,
  TargetPlatform.iOS: SettingsPlatforms.iOS,
  TargetPlatform.macOS: SettingsPlatforms.macOS,
};

/// Pumps the app with [info] and no Settings areas, on the Settings tab.
Future<AppHarness> _pumpSettings(WidgetTester tester, BuildInfo info) async {
  final app = AppHarness(const [])..buildInfo = info;
  await app.pump(tester);
  await tapBarTab(tester, 'Settings');
  return app;
}

void main() {
  for (final MapEntry(key: target, value: platform) in _platforms.entries) {
    for (final (name, menu) in [
      ('shipped', SettingsMenu.of(settingsAreaBuilders, platform)),
      ('empty', SettingsMenu.empty),
    ]) {
      testWidgets(
        '#547 AC-1: with the $name menu, How it works is right above About, in '
        'the same card',
        (tester) async {
          await pumpSettings(tester, menu);

          final rows = tester.widgetList<SettingsAreaRow>(_rows).toList();
          expect(rows.map((row) => row.title), ['How it works', 'About']);
          expect(rows.first.glyph, AppGlyph.help);
          expect(rows.first.summary, isNull);
          expect(
            find.descendant(
              of: find.byType(AboutMenuCard),
              matching: find.byType(DividedCard),
            ),
            findsOneWidget,
          );
          expect(
            tester.getTopLeft(_rows.last).dy,
            tester.getBottomLeft(_rows.first).dy + AppSizes.hairline,
          );
        },
        variant: TargetPlatformVariant.only(target),
      );
    }
  }

  testWidgets('#248 AC-1: with no areas, the last row is About with the '
      'version as its summary', (tester) async {
    await _pumpSettings(
      tester,
      const BuildInfo(versionName: '0.0.1', buildNumber: 1),
    );

    final row = tester.widget<SettingsAreaRow>(_row);
    expect(row.title, 'About');
    expect(row.summary, 'Version 0.0.1');
    expect(tester.widget(find.byType(SettingsAreaRow).last), row);
  });

  testWidgets('#248 AC-3: an unknown version says so, at the same row size', (
    tester,
  ) async {
    await _pumpSettings(tester, const BuildInfo(versionName: '0.0.1'));
    final known = tester.getSize(_row);

    await _pumpSettings(tester, BuildInfo.unknown);

    expect(tester.widget<SettingsAreaRow>(_row).summary, 'Version unknown');
    expect(tester.getSize(_row), known);
  });

  testWidgets('#248 E-3: a new BuildInfo while Settings shows updates the '
      'summary', (tester) async {
    final app = await _pumpSettings(tester, BuildInfo.unknown);

    app.buildInfo = const BuildInfo(versionName: '0.0.2');
    await app.pump(tester);

    expect(find.text('Version 0.0.2'), findsOneWidget);
    expect(find.text('Version unknown'), findsNothing);
  });

  testWidgets('#248 E-8: at the largest text the row wraps without overflow '
      'and reads as one button', (tester) async {
    final semantics = tester.ensureSemantics();
    useLargeTextOnPhone(tester);
    await pumpSettings(tester, SettingsMenu.empty);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(_row),
      isSemantics(label: 'About, Version unknown', isButton: true),
    );
    semantics.dispose();
  });
}
