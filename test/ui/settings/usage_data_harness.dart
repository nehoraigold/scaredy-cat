import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_report.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/usage_data_row.dart';

import '../../fakes/earlier_run.dart';
import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/long_movies.dart';
import '../../fakes/report_builder.dart';
import '../screens/settings_screen_harness.dart';
import '../watch_movie.dart';
import 'crash_reports_harness.dart';

final usageDataSwitch = find.descendant(
  of: find.byType(UsageDataRow),
  matching: find.byType(SettingsSwitch),
);

bool usageDataValue(WidgetTester tester) =>
    tester.widget<SettingsSwitch>(usageDataSwitch).value;

Future<void> tapUsageData(WidgetTester tester) async {
  await tester.ensureVisible(usageDataSwitch);
  await tester.tap(find.text(UsageDataRow.title));
  await tester.pumpAndSettle();
}

bool isUsage(DiagnosticReport report) =>
    report.kind == DiagnosticKind.timer ||
    report.kind == DiagnosticKind.setting;

/// The app in a build with a backend that lists [longMovie].
class UsageDataApp extends CrashReportsSettings {
  UsageDataApp(super.store) : super(movies: [longMovie]);

  /// With Usage data saved as [isOn], null for never chosen, and an event not
  /// sent for each of [unsent].
  UsageDataApp.left({bool? isOn = true, List<String> unsent = const []})
    : this(InMemoryPreferenceStore(usageLeftByEarlierRun(unsent, isOn: isOn)));

  /// The names of the events in every request, oldest first.
  List<String> get sentEvents => [
    for (final request in sender.requests) ...namesOf(request.where(isUsage)),
  ];

  /// The names of the errors and crashes in every request, oldest first.
  List<String> get sentFailures => [
    for (final request in sender.requests)
      ...namesOf(request.where((report) => !isUsage(report))),
  ];

  /// The names of the events saved on the phone.
  Future<List<String>> savedEvents() async => namesOf(
    await PreferenceReportStore(
      store,
      key: PreferenceReportStore.usageKey,
    ).read(),
  );

  /// Launches the app and opens [longMovie]'s page.
  Future<void> openMovie(WidgetTester tester) async {
    await app.pump(tester);
    await app.openMovie(tester, longMovie.title);
  }

  /// [openMovie], then starts it.
  Future<void> watch(WidgetTester tester) async {
    await openMovie(tester);
    await watchMovie(tester);
  }

  /// From the timer, leaves the movie playing and opens General.
  Future<void> leaveForGeneral(WidgetTester tester) async {
    await app.systemBack(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, GeneralArea.title);
  }
}
