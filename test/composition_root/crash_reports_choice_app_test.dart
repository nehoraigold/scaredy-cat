import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/data/diagnostics/diagnostic_report_codec.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';

import '../fakes/held_read_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/read_recording_preference_store.dart';
import '../fakes/report_builder.dart';
import '../ui/app_harness.dart';
import '../ui/screens/settings_screen_harness.dart';
import '../ui/settings/crash_reports_harness.dart';
import '../ui/settings/display_motion_harness.dart';

/// What an earlier run left: one report not sent, and the switch as [isOn].
Map<String, Object> _left({bool? isOn}) => {
  PreferenceReportStore.key: const DiagnosticReportCodec().encode([
    buildReport(name: 'Earlier'),
  ]),
  CrashReportsPreference.key: ?isOn,
};

void main() {
  for (final (stored, sent) in [
    (null, ['Earlier', 'Early']),
    (true, ['Earlier', 'Early']),
    (false, <String>[]),
  ]) {
    testWidgets('#543 AC-18: nothing is sent until the saved choice is read; '
        'with $stored saved, $sent are then sent', (tester) async {
      final store = HeldReadPreferenceStore(
        CrashReportsPreference.key,
        _left(isOn: stored),
      );
      final settings = CrashReportsSettings(store);
      await settings.app.pump(tester);
      await settings.raise(tester, 'Early');
      expect(settings.sender.requests, isEmpty);

      store.release();
      await tester.pumpAndSettle();

      expect(settings.sender.sentNames.expand((names) => names), sent);
      expect(settings.hasSavedQueue, isFalse);
    });
  }

  testWidgets('#543 AC-20: after a failed read the switch shows off and '
      'nothing is sent, until it is turned on and saved', (tester) async {
    final store = InMemoryPreferenceStore(_left())
      ..failingReads.add(CrashReportsPreference.key);
    final settings = CrashReportsSettings(store);
    await settings.openGeneral(tester);
    await settings.raise(tester, 'WhileOff');
    expect(crashReportsValue(tester), isFalse);
    expect(settings.sender.requests, isEmpty);
    expect(settings.hasSavedQueue, isFalse);

    await tapCrashReports(tester);
    await settings.raise(tester, 'WhileOn');

    expect(crashReportsValue(tester), isTrue);
    store.failingReads.clear();
    expect(await store.readBool(CrashReportsPreference.key), isTrue);
    expect(settings.sender.sentNames, [
      ['WhileOn'],
    ]);
  });

  testWidgets('#543 AC-23: turning it off deletes unsent reports, and neither '
      'turning it on nor a restart sends them', (tester) async {
    final settings = CrashReportsSettings.stored(null);
    settings.sender.accepts = false;
    await settings.openGeneral(tester);
    await settings.raise(tester, 'Unsent');
    expect(settings.hasSavedQueue, isTrue);

    await tapCrashReports(tester);
    expect(settings.hasSavedQueue, isFalse);

    settings.sender
      ..accepts = true
      ..requests.clear();
    await tapCrashReports(tester);
    await settings.app.remount(tester);
    await tester.pumpAndSettle();

    expect(settings.sender.requests, isEmpty);
  });

  testWidgets('#543 AC-42: a build with no backend never reads the '
      'choice', (tester) async {
    final store = ReadRecordingPreferenceStore();
    final app = AppHarness(const [], preferenceStore: store)
      ..settingsMenu = shippedMenu;

    await app.pump(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, GeneralArea.title);

    expect(store.readKeys, contains(SpoilerFreePreference.key));
    expect(store.readKeys, isNot(contains(CrashReportsPreference.key)));
  });

  testWidgets('a remounted app listens to a new error source', (tester) async {
    final settings = CrashReportsSettings.stored(null);
    await settings.app.pump(tester);
    final source = settings.source;

    await settings.app.remount(tester);

    expect(source.isDisposed, isTrue);
    expect(settings.source.isDisposed, isFalse);
  });
}
