import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/settings/crash_reports_row.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/usage_data_row.dart';

import '../../fakes/settings_platforms.dart';
import '../timer_harness.dart';
import 'crash_reports_harness.dart';
import 'usage_data_harness.dart';

const _title = 'Usage data';
const _helpText = 'Timer and settings actions. No personal or movie details';

void main() {
  for (final (name, platform) in [
    ('phone', SettingsPlatforms.androidWithBackend),
    ('web', SettingsPlatforms.webWithBackend),
  ]) {
    testWidgets('#536 AC-17: on a fresh install on $name, Usage data is below '
        'Crash reports, off, and nothing the viewer does is recorded', (
      tester,
    ) async {
      final usage = UsageDataApp.left(isOn: null);
      usage.app.settingsMenu = SettingsMenu.of(settingsAreaBuilders, platform);
      await usage.watch(tester);
      await tapPlaybackControl(tester);
      await usage.leaveForGeneral(tester);

      expect(find.text(_title), findsOneWidget);
      expect(find.text(_helpText), findsOneWidget);
      expect(usageDataValue(tester), isFalse);
      expect(
        tester.getTopLeft(find.byType(UsageDataRow)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byType(CrashReportsRow)).dy,
        ),
      );
      await tapCrashReports(tester);

      expect(usage.sender.requests, isEmpty);
      expect(await usage.savedEvents(), isEmpty);
    });
  }

  testWidgets('#536 AC-19: turning it on survives a restart, and is neither an '
      'event nor a request', (tester) async {
    final usage = UsageDataApp.left(isOn: false);
    await usage.openGeneral(tester);
    await tapUsageData(tester);
    expect(usageDataValue(tester), isTrue);

    await usage.app.unmount(tester);
    await usage.openGeneral(tester);

    expect(usageDataValue(tester), isTrue);
    expect(usage.sender.requests, isEmpty);
    expect(await usage.savedEvents(), isEmpty);
  });

  testWidgets('#536 AC-29: the row is one node with its title, help and '
      'state', (tester) async {
    final semantics = tester.ensureSemantics();
    await UsageDataApp.left(isOn: false).openGeneral(tester);

    for (final isOn in [false, true]) {
      expect(
        tester.getSemantics(find.byType(UsageDataRow)),
        isSemantics(
          label: '$_title\n$_helpText',
          hasToggledState: true,
          isToggled: isOn,
          hasTapAction: true,
        ),
      );
      await tapUsageData(tester);
    }
    semantics.dispose();
  });

  testWidgets('#536 AC-29: at 2x text on a small phone the row wraps, scrolls '
      'into view and flips', (tester) async {
    await UsageDataApp.left(isOn: false).openGeneral(tester);
    final heightAt1x = tester.getSize(find.text(_helpText)).height;
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    await tester.ensureVisible(usageDataSwitch);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.text(_helpText)).height,
      greaterThan(2 * heightAt1x),
      reason: 'more lines, not only larger ones',
    );
    await tester.tap(usageDataSwitch);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(usageDataValue(tester), isTrue);
  });
}
