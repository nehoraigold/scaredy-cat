import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/crash_reports_row.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/settings_platforms.dart';
import '../screens/settings_screen_harness.dart';
import 'crash_reports_harness.dart';
import 'general_harness.dart';

const _heading = 'Share diagnostics';
const _title = 'Crash reports';
const _helpText = 'Crashes and failed warnings. No personal or movie details';

List<String> _rowTitles(WidgetTester tester) => [
  for (final row in tester.widgetList<SettingsSwitchRow>(
    find.byType(SettingsSwitchRow),
  ))
    row.title,
];

void main() {
  for (final (name, platform) in [
    ('phone', SettingsPlatforms.androidWithBackend),
    ('web', SettingsPlatforms.webWithBackend),
  ]) {
    testWidgets('#543 AC-43: with a backend on $name, General ends with Share '
        'diagnostics and its one Crash reports switch, on', (tester) async {
      await pumpSettings(
        tester,
        SettingsMenu.of(settingsAreaBuilders, platform),
        preferenceStore: InMemoryPreferenceStore(),
      );
      expect(generalSummary(tester), 'Spoiler-free');
      await openArea(tester, 'General');

      expect(_rowTitles(tester), ['Spoiler-free', _title]);
      expect(
        tester.widget<SectionHeading>(find.byType(SectionHeading)).text,
        _heading,
      );
      expect(find.text(_helpText), findsOneWidget);
      expect(crashReportsValue(tester), isTrue);
      expect(find.text('Usage data'), findsNothing);
      expect(
        tester.getTopLeft(find.text(_heading)).dy,
        greaterThan(tester.getBottomLeft(find.text('Spoiler-free')).dy),
      );
    });
  }

  testWidgets('#543 AC-44: with no backend, General has only Spoiler-free, and '
      'the same summary', (tester) async {
    await pumpGeneralMenu(tester);
    expect(generalSummary(tester), 'Spoiler-free');
    await openArea(tester, 'General');

    expect(_rowTitles(tester), ['Spoiler-free']);
    expect(find.text(_heading), findsNothing);
  });

  testWidgets('#543 AC-45: turning it off survives a restart', (tester) async {
    final settings = CrashReportsSettings.stored(null);
    await settings.openGeneral(tester);
    await tapCrashReports(tester);
    expect(crashReportsValue(tester), isFalse);

    await settings.app.unmount(tester);
    await settings.openGeneral(tester);

    expect(crashReportsValue(tester), isFalse);
  });

  testWidgets('#543 AC-46: Share diagnostics is a header and the row is one '
      'node with its title, help and state', (tester) async {
    final semantics = tester.ensureSemantics();
    await CrashReportsSettings.stored(null).openGeneral(tester);

    expect(
      tester.getSemantics(find.text(_heading)),
      isSemantics(label: _heading, isHeader: true),
    );
    for (final isOn in [true, false]) {
      expect(
        tester.getSemantics(find.byType(CrashReportsRow)),
        isSemantics(
          label: '$_title\n$_helpText',
          hasToggledState: true,
          isToggled: isOn,
          hasTapAction: true,
        ),
      );
      await tapCrashReports(tester);
    }
    semantics.dispose();
  });

  testWidgets('#543 AC-46: at 2x text on a small phone the row wraps and '
      'scrolls into view', (tester) async {
    await CrashReportsSettings.stored(null).openGeneral(tester);
    final heightAt1x = tester.getSize(find.text(_helpText)).height;
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    await tester.ensureVisible(crashReportsSwitch);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.text(_helpText)).height,
      greaterThan(2 * heightAt1x),
      reason: 'more lines, not only larger ones',
    );
    await tester.tap(crashReportsSwitch);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(crashReportsValue(tester), isFalse);
  });

  for (final isOn in [true, false]) {
    testWidgets('#543 AC-27: a failed save puts it back ${isOn ? 'on' : 'off'} '
        'with the save error, and sending follows it', (tester) async {
      final settings = CrashReportsSettings.stored(isOn);
      await settings.openGeneral(tester);
      settings.store.failWrites = true;

      await tapCrashReports(tester);
      expect(crashReportsValue(tester), isOn);
      expect(find.text(SettingsSaveErrorCard.message.text), findsOneWidget);
      await settings.raise(tester, 'Later');

      expect(settings.sender.sentNames, [
        if (isOn) ['Later'],
      ]);
    });
  }
}
