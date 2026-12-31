import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/settings/developer_area.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';

import '../fakes/movie_payloads.dart';
import '../ui/find_glyph.dart';
import '../ui/screens/settings_screen_harness.dart';
import 'startup_harness.dart';

StartupHarness _app(String buildMode) =>
    StartupHarness(bundledMovies: MoviePayloads.twoMovies)
      ..buildMode = buildMode;

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text(SettingsScreen.heading).first);
  await tester.pumpAndSettle();
}

List<String> _menuTitles(WidgetTester tester) => [
  for (final area
      in tester.element(find.byType(SettingsScreen)).read<SettingsMenu>().areas)
    area.title,
];

void main() {
  testWidgets('AC-14: a release build shows no trace of Developer', (
    tester,
  ) async {
    await _app('').start(tester);
    await _openSettings(tester);

    expect(find.text(DeveloperArea.title), findsNothing);
    expect(find.text(DeveloperArea.summary), findsNothing);
    expect(findGlyph(AppGlyph.wrench), findsNothing);
    expect(_menuTitles(tester), ['General', 'Warnings', 'Display & Motion']);
    expect(find.byType(AboutMenuCard), findsOneWidget);
  });

  testWidgets('AC-16, AC-28: a dev build shows Developer between Display & '
      'Motion and About, with the bundled source', (tester) async {
    await _app('dev').start(tester);
    await _openSettings(tester);

    expect(_menuTitles(tester), [
      'General',
      'Warnings',
      'Display & Motion',
      DeveloperArea.title,
    ]);
    final display = tester.getRect(
      find.widgetWithText(SettingsAreaRow, 'Display & Motion'),
    );
    final developer = tester.getRect(
      find.widgetWithText(SettingsAreaRow, DeveloperArea.title),
    );
    final about = tester.getRect(find.byType(AboutMenuCard));
    expect(display.bottom, lessThanOrEqualTo(developer.top));
    expect(developer.bottom, lessThanOrEqualTo(about.top));
    expect(find.text(DeveloperArea.summary), findsOneWidget);

    await openArea(tester, DeveloperArea.title);
    expect(find.text('Dev'), findsOneWidget);
    expect(find.text('Bundled'), findsOneWidget);
  });

  testWidgets('AC-28: an invalid BUILD_MODE throws at startup', (tester) async {
    expect(() => _app('Dev').inputs, returnsNormally);
    await expectLater(
      () => _app('Dev').start(tester),
      throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'BUILD_MODE')),
    );
  });

  testWidgets('AC-29: dev and release builds behave the same', (tester) async {
    final choices = <bool?>[];
    for (final mode in ['', 'dev']) {
      final app = _app(mode);
      await app.start(tester);
      final preference = tester
          .element(find.byType(MaterialApp))
          .read<ReduceMotionPreference>();
      await preference.choose(value: true);
      await tester.pumpWidget(const SizedBox());
      await app.start(tester);
      choices.add(
        tester
            .element(find.byType(MaterialApp))
            .read<ReduceMotionPreference>()
            .choice,
      );
      await tester.pumpWidget(const SizedBox());
    }

    expect(choices, [true, true]);
  });
}
