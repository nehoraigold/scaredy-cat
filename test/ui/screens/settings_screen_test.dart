import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

import '../../fakes/settings_platforms.dart';
import '../find_glyph.dart';
import 'settings_mockup_menu.dart';
import 'settings_screen_harness.dart';

/// The rows of the last card, which every menu has.
const _aboutCardTitles = [AboutMenuCard.howItWorksTitle, AboutMenuCard.title];

List<SettingsAreaRow> _rows(WidgetTester tester) =>
    tester.widgetList<SettingsAreaRow>(find.byType(SettingsAreaRow)).toList();

Finder _inRow(String title, Finder finder) => find.descendant(
  of: find.widgetWithText(SettingsAreaRow, title),
  matching: finder,
);

void main() {
  testWidgets('AC-1: one row per area, in order, each with its glyph, title '
      'and chevron, in one card, then How it works and About in their own', (
    tester,
  ) async {
    await pumpSettings(tester, mockupSettingsMenu);

    expect(find.byType(DividedCard), findsNWidgets(2));
    expect(_rows(tester).map((row) => row.title), [
      'Warnings',
      'Spoilers',
      'Display & Motion',
      ..._aboutCardTitles,
    ]);
    expect(_rows(tester).map((row) => row.glyph), [
      AppGlyph.vibrate,
      AppGlyph.gear,
      AppGlyph.moon,
      AppGlyph.help,
      AppGlyph.about,
    ]);
    for (final title in ['Warnings', 'Spoilers', 'Display & Motion']) {
      expect(_inRow(title, findGlyph(AppGlyph.rowChevron)), findsOneWidget);
    }
    final tops = [
      for (final row in _rows(tester)) tester.getTopLeft(find.byWidget(row)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
  });

  testWidgets('AC-2: a summary is the row\'s second line, and a null or '
      'empty one shows none', (tester) async {
    await pumpSettings(
      tester,
      SettingsMenu([
        sampleArea('With', summary: '3 s before · All scares'),
        sampleArea('Without'),
        SettingsArea(
          title: 'Null result',
          glyph: AppGlyph.settings,
          sections: [sampleSection('S')],
          summary: (_) => null,
        ),
        sampleArea('Empty', summary: ''),
      ]),
    );

    expect(_inRow('With', find.text('3 s before · All scares')), findsOne);
    for (final title in ['Without', 'Null result', 'Empty']) {
      expect(_inRow(title, find.byType(Text)), findsOneWidget, reason: title);
    }
  });

  testWidgets('AC-3, E-10: a summary watching a holder shows its new value '
      'after Back, and after a tab switch', (tester) async {
    final value = ValueNotifier('Off');
    addTearDown(value.dispose);
    final area = SettingsArea(
      title: 'Live',
      glyph: AppGlyph.settings,
      sections: [
        SettingsSection(
          rows: [
            (_) => TextButton(
              onPressed: () => value.value = 'On',
              child: const Text('Turn on'),
            ),
          ],
        ),
      ],
      summary: (context) => context.watch<ValueNotifier<String>>().value,
    );
    final app = await pumpSettings(
      tester,
      SettingsMenu([area]),
      above: (app) => ChangeNotifierProvider.value(value: value, child: app),
    );
    expect(_inRow('Live', find.text('Off')), findsOneWidget);

    await openArea(tester, 'Live');
    await tester.tap(find.text('Turn on'));
    await app.systemBack(tester);
    expect(_inRow('Live', find.text('On')), findsOneWidget);

    value.value = 'Later';
    await tapBarTab(tester, 'Movies');
    await tapBarTab(tester, SettingsScreen.heading);
    expect(_inRow('Live', find.text('Later')), findsOneWidget);
  });

  testWidgets('#248 E-4: no areas shows the title, then only the About '
      'card, and no empty state', (tester) async {
    await pumpSettings(tester, SettingsMenu.empty);

    expect(find.byType(StatusView), findsNothing);
    expect(find.text('Nothing to adjust yet'), findsNothing);
    expect(find.byType(DividedCard), findsOneWidget);
    expect(_rows(tester).map((row) => row.title), _aboutCardTitles);
    expect(find.byType(StatusCard), findsNothing);
    expect(find.text(SettingsScreen.heading), findsWidgets);
  });

  testWidgets('AC-10: a menu whose every area is filtered out shows only '
      'About', (tester) async {
    final menu = SettingsMenu.of([
      (_) => sampleArea('Gone', sections: [sampleSection('S', rowCount: 0)]),
    ], SettingsPlatforms.iOS);
    await pumpSettings(tester, menu);

    expect(find.byType(StatusView), findsNothing);
    expect(_rows(tester).map((row) => row.title), _aboutCardTitles);
  });

  testWidgets('AC-11: the menu shows no save error card', (tester) async {
    await pumpSettings(tester, mockupSettingsMenu);
    await failSave(saveStatusOf(tester));
    await tester.pumpAndSettle();

    expect(find.byType(StatusCard), findsNothing);
  });

  testWidgets('E-1: two taps in one frame push one area screen, and one Back '
      'returns to the menu', (tester) async {
    final app = await pumpSettings(tester, mockupSettingsMenu);

    await tester.tap(find.widgetWithText(SettingsAreaRow, 'Warnings'));
    // The pushed route already covers the menu, which is the point.
    await tester.tap(
      find.widgetWithText(SettingsAreaRow, 'Spoilers'),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.byType(SettingsAreaScreen), findsOneWidget);

    await app.systemBack(tester);
    expect(find.byType(SettingsAreaScreen), findsNothing);
    // The menu's three areas, then How it works and About.
    expect(find.byType(SettingsAreaRow).hitTestable(), findsNWidgets(5));
  });

  testWidgets('E-12: the default app builds without a backend and shows the '
      'About card', (tester) async {
    await pumpSettings(tester, SettingsMenu.empty);

    expect(tester.takeException(), isNull);
    expect(find.byType(AboutMenuCard), findsOneWidget);
  });
}
