import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/components/sheets/confirm_sheet.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';

import 'component_harness.dart';

const _title = 'Movie A';

Future<List<bool>> _pumpOpen(WidgetTester tester) async {
  final answers = <bool>[];
  await pumpComponent(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => unawaited(
          EndMovieSheet.show(context, title: _title).then(answers.add),
        ),
        child: const Text('Open'),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return answers;
}

void main() {
  testWidgets('AC-1: the sheet shows only its copy and the title', (
    tester,
  ) async {
    await _pumpOpen(tester);

    final texts = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(EndMovieSheet),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data);
    expect(texts, [
      EndMovieSheet.heading,
      EndMovieSheet.body(_title),
      EndMovieSheet.keepLabel,
      EndMovieSheet.endLabel,
    ]);
  });

  testWidgets('show answers true for End movie and false for keep', (
    tester,
  ) async {
    final answers = await _pumpOpen(tester);
    await tester.tap(find.text(EndMovieSheet.endLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(EndMovieSheet.keepLabel));
    await tester.pumpAndSettle();

    expect(answers, [true, false]);
  });

  testWidgets('AC-39: it shares the ConfirmSheet shell with SwitchMovieSheet', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpOpen(tester);

    expect(find.byType(ConfirmSheet), findsOneWidget);
    expect(find.bySemanticsLabel(SheetShell.dismissLabel), findsOne);
    expect(
      tester.getSemantics(find.text(EndMovieSheet.heading)),
      isSemantics(label: EndMovieSheet.heading, isHeader: true),
    );
    expect(
      find.widgetWithText(PrimaryActionButton, EndMovieSheet.keepLabel),
      findsOne,
    );
    expect(
      find.widgetWithText(SecondaryActionButton, EndMovieSheet.endLabel),
      findsOne,
    );
    expect(
      const SwitchMovieSheet(playingTitle: _title)
          .build(tester.element(find.byType(EndMovieSheet))),
      isA<ConfirmSheet>(),
    );
    handle.dispose();
  });
}
