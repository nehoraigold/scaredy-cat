import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_tally.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';

import '../../fakes/scare_at.dart';
import 'component_harness.dart';

final _tally = JumpScareTally([
  for (var i = 0; i < 8; i++) scareAt(seconds(i)),
]);

Finder get _cells => find.descendant(
  of: find.byType(ScareSummary),
  matching: find.byType(MergeSemantics),
);

Future<void> _pump(WidgetTester tester, {double textScale = 1}) =>
    pumpComponent(
      tester,
      SizedBox(width: 350, child: ScareSummary(_tally)),
      textScale: textScale,
    );

void main() {
  testWidgets('AC-3: the three cells share the width equally, with each 1 dp '
      'line added between them', (tester) async {
    await _pump(tester);

    expect(find.byType(DividedCard), findsOneWidget);
    final widths = [
      for (var index = 0; index < 3; index++)
        tester.getSize(_cells.at(index)).width,
    ];
    expect(widths.toSet(), hasLength(1));
    expect(widths.first, (350 - 2) / 3);
    expect(
      tester.getTopLeft(_cells.at(1)).dx - tester.getTopRight(_cells.at(0)).dx,
      1,
    );
  });

  testWidgets('AC-27: each cell is one merged node with its number and '
      'label', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester);

    expect(find.bySemanticsLabel('8\nScares'), findsOneWidget);
    expect(find.bySemanticsLabel('0\nMajor'), findsOneWidget);
    expect(find.bySemanticsLabel('8\nMinor'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('AC-27: at 2x text the numbers scale down without overflow', (
    tester,
  ) async {
    await _pump(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(of: _cells.first, matching: find.byType(FittedBox)),
      findsNWidgets(2),
    );
    for (var index = 0; index < 3; index++) {
      expect(tester.getSize(_cells.at(index)).width, (350 - 2) / 3);
    }
  });
}
