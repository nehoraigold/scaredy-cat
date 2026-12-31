import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/build_info/build_mode.dart';
import 'package:scaredy_cat/domain/movies/movie_data_source.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/settings/settings_info_row.dart';
import 'package:scaredy_cat/ui/settings/developer_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';

import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';

const devBuildInfo = BuildInfo(versionName: '0.0.1', buildNumber: 1);

/// The shipped menu, as built on Android for [buildMode] and [dataSource].
SettingsMenu shippedMenuFor({
  BuildMode buildMode = BuildMode.dev,
  MovieDataSource dataSource = const MovieDataSource.bundled(),
}) => SettingsMenu.of(
  settingsAreaBuilders,
  SettingsPlatform(
    platform: TargetPlatform.android,
    isWeb: false,
    warningDestination: WarningDestination.phone,
    buildMode: buildMode,
    dataSource: dataSource,
  ),
);

/// Pumps the app with a dev build's menu and opens the Settings tab.
Future<AppHarness> pumpDevSettings(
  WidgetTester tester, {
  MovieDataSource dataSource = const MovieDataSource.bundled(),
  BuildInfo buildInfo = devBuildInfo,
}) async {
  final app = AppHarness(const [])
    ..settingsMenu = shippedMenuFor(dataSource: dataSource)
    ..buildInfo = buildInfo;
  await app.pump(tester);
  await tapBarTab(tester, 'Settings');
  return app;
}

/// [pumpDevSettings], then opens the Developer area.
Future<AppHarness> pumpDeveloperArea(
  WidgetTester tester, {
  MovieDataSource dataSource = const MovieDataSource.bundled(),
  BuildInfo buildInfo = devBuildInfo,
}) async {
  final app = await pumpDevSettings(
    tester,
    dataSource: dataSource,
    buildInfo: buildInfo,
  );
  // The last area, so it starts below the screen at large text.
  await tester.ensureVisible(find.text(DeveloperArea.title));
  await tester.pumpAndSettle();
  await openArea(tester, DeveloperArea.title);
  return app;
}

/// Each info row on screen, as (title, value), in order.
List<(String, String)> infoRows(WidgetTester tester) => [
  for (final row in tester.widgetList<SettingsInfoRow>(
    find.byType(SettingsInfoRow),
  ))
    (row.title, row.value),
];
