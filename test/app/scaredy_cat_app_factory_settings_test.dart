import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/domain/build_info.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';

import '../fakes/movie_payloads.dart';
import '../ui/screens/about_screen_harness.dart';
import 'startup_harness.dart';

StartupHarness _app({
  TargetPlatform platform = TargetPlatform.android,
  bool isWeb = false,
}) => StartupHarness(
  platform: platform,
  isWeb: isWeb,
  bundledMovies: MoviePayloads.twoMovies,
);

ReduceMotionPreference _reduceMotion(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<ReduceMotionPreference>();

void main() {
  testWidgets('AC-4: the build stamp shows on About', (tester) async {
    final app = _app()
      ..version = '1.2.3'
      ..commit = 'abc1234'
      ..builtAt = '2026-01-02T03:04:05Z';

    await app.start(tester);
    await openAboutFromSettings(tester);

    final stamp = BuildInfo(
      versionName: '1.2.3',
      commit: 'abc1234',
      builtAt: DateTime.utc(2026, 1, 2, 3, 4, 5),
    );
    expect(aboutBuildInfo(stamp), findsOneWidget);
  });

  testWidgets('AC-4: with no stamp, About shows the unknown form', (
    tester,
  ) async {
    await _app().start(tester);
    await openAboutFromSettings(tester);

    expect(aboutBuildInfo(BuildInfo.unknown), findsOneWidget);
  });

  testWidgets('AC-10: an unparsable build time shows only its fallback', (
    tester,
  ) async {
    final app = _app()
      ..version = '1.2.3'
      ..builtAt = 'yesterday';

    await app.start(tester);
    await openAboutFromSettings(tester);

    expect(tester.takeException(), isNull);
    expect(
      aboutBuildInfo(const BuildInfo(versionName: '1.2.3')),
      findsOneWidget,
    );
  });

  final platforms = {
    'iOS': (platform: TargetPlatform.iOS, isWeb: false),
    'android': (platform: TargetPlatform.android, isWeb: false),
    'web': (platform: TargetPlatform.android, isWeb: true),
  };
  for (final MapEntry(key: name, value: target) in platforms.entries) {
    testWidgets('AC-5: Settings shows the areas $name supports', (
      tester,
    ) async {
      final expected = SettingsMenu.of(
        settingsAreaBuilders,
        SettingsPlatform(platform: target.platform, isWeb: target.isWeb),
      ).areas.map((area) => area.title);

      await _app(platform: target.platform, isWeb: target.isWeb).start(tester);
      await tester.tap(find.text(SettingsScreen.heading).first);
      await tester.pumpAndSettle();

      final menu = tester
          .element(find.byType(SettingsScreen))
          .read<SettingsMenu>();
      expect(menu.areas.map((area) => area.title), expected);
      for (final title in expected) {
        expect(find.text(title), findsOneWidget, reason: title);
      }
    });
  }

  testWidgets('AC-6: a changed setting is still applied after a restart', (
    tester,
  ) async {
    final app = _app();
    await app.start(tester);
    await _reduceMotion(tester).choose(value: true);

    await tester.pumpWidget(const SizedBox());
    await app.start(tester);

    expect(_reduceMotion(tester).choice, isTrue);
  });
}
