import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/crash_reports_row.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../../fakes/fake_error_source.dart';
import '../../fakes/fake_native_crash_source.dart';
import '../../fakes/fake_ports.dart';
import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/recording_report_sender.dart';
import '../../fakes/report_builder.dart';
import '../../fakes/settings_platforms.dart';
import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';

/// The menu the app ships in a build with a backend, as built on Android.
final backendMenu = SettingsMenu.of(
  settingsAreaBuilders,
  SettingsPlatforms.androidWithBackend,
);

final crashReportsSwitch = find.descendant(
  of: find.byType(CrashReportsRow),
  matching: find.byType(SettingsSwitch),
);

bool crashReportsValue(WidgetTester tester) =>
    tester.widget<SettingsSwitch>(crashReportsSwitch).value;

Future<void> tapCrashReports(WidgetTester tester) async {
  await tester.tap(find.text(CrashReportsRow.title));
  await tester.pumpAndSettle();
}

/// The app in a build with a backend, over [store], with the errors it meets
/// and the reports it sends under the test's control.
class CrashReportsSettings {
  CrashReportsSettings(this.store, {List<Movie> movies = const []}) {
    app = AppHarness(movies, preferenceStore: store)
      ..settingsMenu = backendMenu
      ..diagnostics = FakePorts.diagnostics(
        createErrorSource: () => source = FakeErrorSource(),
        createCrashSource: () => crashes = FakeNativeCrashSource(),
        store: PreferenceReportStore(store),
        usageStore: PreferenceReportStore(
          store,
          key: PreferenceReportStore.usageKey,
        ),
        sender: sender,
      );
  }

  /// With Crash reports saved as [stored], null for never chosen.
  CrashReportsSettings.stored(bool? stored)
    : this(InMemoryPreferenceStore({CrashReportsPreference.key: ?stored}));

  final InMemoryPreferenceStore store;
  final sender = RecordingReportSender();
  late final AppHarness app;

  /// The current mount's.
  late FakeErrorSource source;
  late FakeNativeCrashSource crashes;

  Future<void> openGeneral(WidgetTester tester) async {
    await app.pump(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, GeneralArea.title);
  }

  Future<void> raise(WidgetTester tester, String name) async {
    source.raise(buildReport(name: name));
    await tester.pumpAndSettle();
  }

  bool get hasSavedQueue => store.containsKey(PreferenceReportStore.key);
}
