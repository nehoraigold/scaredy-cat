import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/build_info/build_mode.dart';
import 'package:scaredy_cat/domain/movies/movie_data_source.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_section_view.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/settings/developer_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../../fakes/settings_platforms.dart';
import '../find_back_button.dart';
import '../find_glyph.dart';
import '../large_text_phone.dart';
import 'developer_harness.dart';

List<String> _titles(SettingsMenu menu) => [
  for (final area in menu.areas) area.title,
];

const _backend = MovieDataSource.backend('api.example.com');

void main() {
  test('AC-12: a default platform builds no Developer area', () {
    for (final platform in [
      SettingsPlatforms.iOS,
      SettingsPlatforms.android,
      SettingsPlatforms.web,
      SettingsPlatforms.macOS,
    ]) {
      expect(platform.buildMode, BuildMode.release);
      expect(platform.dataSource, const MovieDataSource.bundled());
      expect(
        _titles(SettingsMenu.of(settingsAreaBuilders, platform)),
        isNot(contains(DeveloperArea.title)),
      );
    }
  });

  test('AC-13: a release build with a backend still has no Developer area', () {
    final menu = shippedMenuFor(
      buildMode: BuildMode.release,
      dataSource: _backend,
    );

    expect(_titles(menu), isNot(contains(DeveloperArea.title)));
  });

  test('AC-16: a dev build adds Developer after Display & Motion', () {
    expect(_titles(shippedMenuFor()), [
      'General',
      'Warnings',
      'Display & Motion',
      DeveloperArea.title,
    ]);
  });

  testWidgets('AC-17: the row opens Developer, and Back returns', (
    tester,
  ) async {
    await pumpDeveloperArea(tester);

    final header = tester.widget<ScreenHeader>(find.byType(ScreenHeader).last);
    expect(header.title, DeveloperArea.title);
    await tester.tap(screenBackButton.last);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsAreaScreen), findsNothing);
    expect(find.text(DeveloperArea.summary), findsOneWidget);
  });

  testWidgets('AC-18: the menu row reads as one button, glyph silent', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpDevSettings(tester);

    final row = find.widgetWithText(SettingsAreaRow, DeveloperArea.title);
    expect(tester.widget<SettingsAreaRow>(row).glyph, AppGlyph.wrench);
    expect(findGlyph(AppGlyph.wrench), findsOneWidget);
    final node = tester.getSemantics(row);
    expect(node.label, 'Developer, Dev build');
    expect(node, isSemantics(isButton: true, hasTapAction: true));
    semantics.dispose();
  });

  testWidgets('AC-19: one "This build" section of three rows, in order', (
    tester,
  ) async {
    await pumpDeveloperArea(tester);

    expect(find.byType(SettingsSectionView), findsOneWidget);
    expect(
      tester.widget<SectionHeading>(find.byType(SectionHeading)).text,
      DeveloperArea.thisBuildTitle,
    );
    expect(infoRows(tester), [
      ('Version', '0.0.1 (1)'),
      ('Build mode', 'Dev'),
      ('Data source', 'Bundled'),
    ]);
  });

  testWidgets('AC-20: a backend shows its host alone', (tester) async {
    await pumpDeveloperArea(tester, dataSource: _backend);

    expect(infoRows(tester).last, ('Data source', 'api.example.com'));
    expect(find.textContaining('https'), findsNothing);
    expect(find.textContaining('/'), findsNothing);
  });

  testWidgets('AC-21: an unknown version shows Unknown', (tester) async {
    await pumpDeveloperArea(tester, buildInfo: BuildInfo.unknown);

    expect(infoRows(tester).first, ('Version', 'Unknown'));
  });

  testWidgets('AC-25: a long host at 2x wraps with no overflow', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    const host = 'a-very-long-backend-host-name.region-one.example.com';
    await pumpDeveloperArea(
      tester,
      dataSource: const MovieDataSource.backend(host),
    );

    expect(tester.takeException(), isNull);
    expect(find.text(host), findsOneWidget);
  });
}
