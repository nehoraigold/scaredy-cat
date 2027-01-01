import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/theme/app_sheet_layout.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import 'component_harness.dart';
import 'switch_movie_sheet_harness.dart';

const _smallPhone = Size(phoneWidth, 480);

void main() {
  testWidgets('show answers true for switch and false for keep', (
    tester,
  ) async {
    final host = SwitchMovieSheetHost();
    await host.pump(tester);

    await host.open(tester);
    await tester.tap(switchButton);
    await tester.pumpAndSettle();
    await host.open(tester);
    await tester.tap(keepButton);
    await tester.pumpAndSettle();

    expect(host.answers, [true, false]);
  });

  testWidgets('AC-16: the sheet shows only its copy and the playing title', (
    tester,
  ) async {
    final host = SwitchMovieSheetHost();
    await host.pump(tester);
    await host.open(tester);

    final texts = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SwitchMovieSheet),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data);
    expect(texts, [
      SwitchMovieSheet.heading,
      SwitchMovieSheet.body(playingTitle),
      SwitchMovieSheet.keepLabel,
      SwitchMovieSheet.switchLabel,
    ]);
  });

  testWidgets('AC-17: both buttons are full width, tall and low on screen', (
    tester,
  ) async {
    final host = SwitchMovieSheetHost();
    await host.pump(tester, surface: _smallPhone);
    await host.open(tester);

    for (final button in [keepButton, switchButton]) {
      final rect = tester.getRect(button);
      expect(
        rect.width,
        phoneWidth - 2 * (AppSheetLayout.sheetEdge + AppSheetLayout.sheetSide),
      );
      expect(rect.height, greaterThanOrEqualTo(kMinInteractiveDimension));
      expect(rect.top, greaterThan(_smallPhone.height / 2));
    }
    expect(
      find.ancestor(of: keepButton, matching: find.byType(PrimaryActionButton)),
      findsOneWidget,
    );
  });

  testWidgets('AC-17: at 2x text the content scrolls and the buttons stay '
      'last', (tester) async {
    final host = SwitchMovieSheetHost();
    await host.pump(tester, surface: _smallPhone, textScale: 2);
    await host.open(tester);

    expect(tester.takeException(), isNull);
    final scrollable = find.descendant(
      of: find.byType(SwitchMovieSheet),
      matching: find.byType(Scrollable),
    );
    expect(scrollable, findsOneWidget);
    await tester.scrollUntilVisible(switchButton, 100, scrollable: scrollable);
    final body = tester.getRect(find.text(SwitchMovieSheet.body(playingTitle)));
    final keep = tester.getRect(keepButton);
    expect(keep.top - body.bottom, greaterThanOrEqualTo(AppSpacing.md));
    expect(tester.getRect(switchButton).top, greaterThan(keep.bottom));
  });
}
