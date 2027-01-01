import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/components/screen_parts/tab_title.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import 'settings_mockup_menu.dart';
import 'settings_screen_harness.dart';

const _top = 13.0 + 8.0;

final _title = find.descendant(
  of: find.byType(SettingsScreen),
  matching: find.text(SettingsScreen.heading),
);

final _aboutCard = find.descendant(
  of: find.byType(AboutMenuCard),
  matching: find.byType(DividedCard),
);

Finder _inArea(Finder finder) =>
    find.descendant(of: find.byType(SettingsAreaScreen), matching: finder);

void main() {
  testWidgets('#71 AC-2: the title is a 40/w700 header, 8 below the top '
      'padding and 4 in from the 20 dp side', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSettings(tester, mockupSettingsMenu);
    final colors = Theme.of(tester.element(_title)).colorScheme;

    final style = tester.widget<Text>(_title).style!;
    expect(style, AppTypography.tabTitle.copyWith(color: colors.onSurface));
    expect(find.byType(TabTitle), findsOneWidget);
    expect(tester.getSemantics(_title), isSemantics(isHeader: true));
    expect(tester.getTopLeft(_title), const Offset(20 + 4, _top));
    semantics.dispose();
  });

  testWidgets('AC-1: the menu card is 26 below the title and 20 in from '
      'each side, with no heading', (tester) async {
    await pumpSettings(tester, mockupSettingsMenu);

    final card = tester.getRect(find.byType(DividedCard).first);
    expect(card.top - tester.getBottomLeft(_title).dy, 26);
    expect(card.left, 20);
    expect(tester.getSize(find.byType(SettingsScreen)).width - card.right, 20);
    expect(find.byType(SectionHeading), findsNothing);
  });

  testWidgets('AC-1: the first row is 78 high and the next 77 plus the line', (
    tester,
  ) async {
    await pumpSettings(tester, mockupSettingsMenu);

    expect(tester.getSize(find.byType(DividedCard).first).height, 78 + 2 * 78);
  });

  testWidgets('#248 AC-2: the About card is the last, 26 below the areas card, '
      '20 in from each side, with two rows, each 78 high counting the line', (
    tester,
  ) async {
    await pumpSettings(tester, mockupSettingsMenu);

    final areas = tester.getRect(find.byType(DividedCard).first);
    final about = tester.getRect(_aboutCard);
    expect(about.top - areas.bottom, 26);
    expect(about.left, 20);
    expect(tester.getSize(find.byType(SettingsScreen)).width - about.right, 20);
    expect(about.height, 2 * 78);
    expect(tester.getRect(find.byType(DividedCard).last), about);
  });

  testWidgets('#71 AC-9, #248 AC-1: with no areas the title is followed by '
      'the About card, 26 below it', (tester) async {
    await pumpSettings(tester, SettingsMenu.empty);

    expect(tester.getTopLeft(_title), const Offset(20 + 4, _top));
    final about = tester.getRect(_aboutCard);
    expect(about.top - tester.getBottomLeft(_title).dy, 26);
    expect(about.left, 20);
    expect(find.byType(DividedCard), findsOneWidget);
  });

  testWidgets('AC-7: the area header is 13 below the top, the untitled card '
      '26 below it, then the heading 26 below that card', (tester) async {
    await pumpSettings(tester, mockupSettingsMenu);
    await openArea(tester, mockupDisplayTitle);

    final header = tester.getRect(_inArea(find.byType(ScreenHeader)));
    final cards = tester
        .widgetList(_inArea(find.byType(DividedCard)))
        .map((card) => tester.getRect(find.byWidget(card)))
        .toList();
    final heading = tester.getRect(find.byType(SectionHeading));
    expect(header.top, 13);
    expect(header.left, 20);
    expect(cards.first.top - header.bottom, 26);
    expect(cards.first.left, 20);
    expect(heading.top - cards.first.bottom, 26);
    expect(heading.left, 20 + 4);
    expect(cards.last.top - heading.bottom, 12);
  });

  testWidgets('AC-11: the save error card sits 26 below the header and 26 '
      'above the first card', (tester) async {
    await pumpSettings(tester, mockupSettingsMenu);
    await openArea(tester, mockupDisplayTitle);
    await failSave(saveStatusOf(tester));
    await tester.pumpAndSettle();

    final header = tester.getRect(_inArea(find.byType(ScreenHeader)));
    final card = tester.getRect(find.byType(StatusCard));
    expect(card.top - header.bottom, 26);
    expect(card.left, 20);
    expect(
      tester.getTopLeft(_inArea(find.byType(DividedCard)).first).dy -
          card.bottom,
      26,
    );
  });
}
