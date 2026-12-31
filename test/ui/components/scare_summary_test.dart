import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_tally.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';

import 'component_harness.dart';

JumpScareTally _tally({int major = 0, int minor = 0, int unknown = 0}) =>
    JumpScareTally([
      for (final (type, count) in [
        (JumpScareType.major, major),
        (JumpScareType.minor, minor),
        (JumpScareType.unknown, unknown),
      ])
        for (var index = 0; index < count; index++)
          JumpScare(time: Duration.zero, description: '', type: type),
    ]);

/// The count and label of one stat tile, which sit in the same column.
void _expectStat(String count, String label) {
  final column = find.ancestor(
    of: find.text(label),
    matching: find.byType(Column),
  );
  expect(
    find.descendant(of: column.first, matching: find.text(count)),
    findsOneWidget,
    reason: '$count $label',
  );
}

void main() {
  testWidgets('#104 AC-7: shows the total, major and minor counts', (
    tester,
  ) async {
    await pumpComponent(tester, ScareSummary(_tally(major: 2, minor: 3)));

    _expectStat('5', ScareSummary.totalLabel);
    _expectStat('2', 'Major');
    _expectStat('3', 'Minor');
  });

  testWidgets('#104 AC-8: unknown scares are in the total only', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      ScareSummary(_tally(major: 1, minor: 1, unknown: 2)),
    );

    _expectStat('4', ScareSummary.totalLabel);
    _expectStat('1', 'Major');
    _expectStat('1', 'Minor');
  });

  testWidgets('#104 AC-9: a zero count still shows 0 and its label', (
    tester,
  ) async {
    await pumpComponent(tester, ScareSummary(_tally(major: 2)));

    _expectStat('0', 'Minor');
  });

  testWidgets('#104 AC-22: at 2x text the three tiles have equal height', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      ScareSummary(_tally(major: 120, minor: 345)),
      textScale: 2,
    );

    final tiles = find.descendant(
      of: find.byType(ScareSummary),
      matching: find.byType(MergeSemantics),
    );
    expect(tiles, findsNWidgets(3));
    final heights = tiles
        .evaluate()
        .map((element) => element.size!.height)
        .toSet();
    expect(tester.takeException(), isNull);
    expect(heights, hasLength(1));
  });
}
