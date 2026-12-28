import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';
import 'package:scaredy_cat/ui/components/divided_card.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/components/status_card.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/components/tab_title.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import '../fake_system_insets.dart';
import 'settings_screen_harness.dart';

const _top = 13.0 + 8.0;
const _bottomInset = 30.0;

final _title = find.text(SettingsScreen.heading);

Future<SettingsSaveStatus> _failedStatus() async {
  final status = SettingsSaveStatus();
  addTearDown(status.dispose);
  await status.save(() async => throw const PreferenceWriteFailure());
  return status;
}

/// A home indicator of [_bottomInset] logical pixels: the view takes physical
/// ones.
void _fakeHomeIndicator(WidgetTester tester) => fakeSystemInsets(
  tester,
  homeIndicator: _bottomInset * tester.view.devicePixelRatio,
);

double _screenHeight(WidgetTester tester) =>
    tester.getSize(find.byType(SettingsScreen)).height;

void main() {
  testWidgets('AC-2: the title is a 40/w700 header, 8 below the top padding '
      'and 4 in from the 20 dp side', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSettingsScreen(tester, [sampleSection('Alerts')]);
    final colors = Theme.of(tester.element(_title)).colorScheme;

    final style = tester.widget<Text>(_title).style!;
    expect(style, AppTypography.tabTitle.copyWith(color: colors.onSurface));
    expect(
      [style.fontSize, style.fontWeight, style.letterSpacing],
      [40, FontWeight.w700, -1],
    );
    expect(find.byType(TabTitle), findsOneWidget);
    expect(tester.getSemantics(_title), isSemantics(isHeader: true));
    expect(tester.getTopLeft(_title), const Offset(20 + 4, _top));
    semantics.dispose();
  });

  testWidgets('AC-2: the heading has 26 above and 12 below, and the card '
      'is 20 in from each side', (tester) async {
    await pumpSettingsScreen(tester, [sampleSection('Alerts')]);

    final heading = tester.getRect(find.byType(SectionHeading));
    final card = tester.getRect(find.byType(DividedCard));
    expect(heading.top - tester.getBottomLeft(_title).dy, 26);
    expect(heading.left, 20 + 4);
    expect(card.top - heading.bottom, 12);
    expect(card.left, 20);
    expect(tester.getSize(find.byType(SettingsScreen)).width - card.right, 20);
  });

  testWidgets('AC-2, E-4: many rows scroll and the last ends 20 above the '
      'bottom inset', (tester) async {
    _fakeHomeIndicator(tester);
    await pumpSettingsScreen(tester, [
      for (var i = 1; i <= 4; i++) sampleSection('Section $i', rowCount: 3),
    ]);

    await tester.drag(find.byType(SettingsScreen), const Offset(0, -3000));
    await tester.pumpAndSettle();

    final lastCard = tester.getRect(find.byType(DividedCard).last);
    expect(_screenHeight(tester) - lastCard.bottom, 20 + _bottomInset);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-9: empty Settings keeps the title, then the copy at the top '
      'with 20 dp sides and no cat', (tester) async {
    _fakeHomeIndicator(tester);
    await pumpSettingsScreen(tester, const []);

    expect(tester.getTopLeft(_title), const Offset(20 + 4, _top));
    final view = tester.widget<StatusView>(find.byType(StatusView));
    expect(view.title, SettingsScreen.emptyTitle);
    expect(view.detail, SettingsScreen.emptyDetail);
    expect(view.leading, isNull);
    expect(view.alignment, Alignment.topCenter);
    expect(
      view.padding,
      const EdgeInsets.fromLTRB(20, 110, 20, 20 + _bottomInset),
    );
  });

  testWidgets('AC-10: the save error card sits 26 below the title and above '
      'the first heading', (tester) async {
    await pumpSettingsScreen(tester, [
      sampleSection('Alerts'),
    ], status: await _failedStatus());

    final card = tester.getRect(find.byType(StatusCard));
    expect(card.top - tester.getBottomLeft(_title).dy, 26);
    expect(card.left, 20);
    expect(tester.getTopLeft(find.byType(SectionHeading)).dy - card.bottom, 26);
  });

  testWidgets('AC-10: with no error the title and heading do not move', (
    tester,
  ) async {
    await pumpSettingsScreen(tester, [sampleSection('Alerts')]);

    expect(find.byType(StatusCard), findsNothing);
    expect(tester.getTopLeft(_title).dy, _top);
    expect(
      tester.getTopLeft(find.byType(SectionHeading)).dy -
          tester.getBottomLeft(_title).dy,
      26,
    );
  });

  testWidgets('E-7: with no sections and a save error, the card and the copy '
      'both show without overlap', (tester) async {
    await pumpSettingsScreen(tester, const [], status: await _failedStatus());

    final card = tester.getRect(find.byType(StatusCard));
    final copy = tester.getRect(find.text(SettingsScreen.emptyTitle));
    expect(card.overlaps(copy), isFalse);
    expect(copy.top, greaterThan(card.bottom));
    expect(tester.takeException(), isNull);
  });
}
