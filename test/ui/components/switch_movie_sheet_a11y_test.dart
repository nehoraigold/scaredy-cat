import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'switch_movie_sheet_harness.dart';

final _heading = find.text(SwitchMovieSheet.heading);

void main() {
  testWidgets('AC-18: the heading is a header and the scrim says Dismiss', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final host = SwitchMovieSheetHost();
    await host.pump(tester);
    await host.open(tester);

    expect(
      tester.getSemantics(_heading),
      isSemantics(label: SwitchMovieSheet.heading, isHeader: true),
    );
    expect(find.bySemanticsLabel(SheetShell.dismissLabel), findsOne);
    handle.dispose();
  });

  testWidgets('AC-18: focus returns to the button that opened the sheet', (
    tester,
  ) async {
    final host = SwitchMovieSheetHost();
    await host.pump(tester);
    final opener = Focus.of(tester.element(find.text(openSheetLabel)));
    opener.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(SwitchMovieSheet), findsOneWidget);
    expect(opener.hasFocus, isFalse);
    await tester.tap(keepButton);
    await tester.pumpAndSettle();

    expect(opener.hasFocus, isTrue);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-19: with $name the sheet comes and goes at once', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      final host = SwitchMovieSheetHost();
      await host.pump(tester);

      await tester.tap(find.text(openSheetLabel));
      await tester.pump();
      final firstFrame = tester.getRect(_heading);
      await tester.pumpAndSettle();
      expect(firstFrame, tester.getRect(_heading));

      await tester.tap(keepButton);
      await tester.pump();
      expect(find.byType(SwitchMovieSheet), findsNothing);
    });
  }
}
