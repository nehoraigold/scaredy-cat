import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(360, 160);

const _scare = JumpScare(
  time: Duration(minutes: 12, seconds: 34),
  description: 'A face appears in the window',
  type: JumpScareType.major,
);

const _minorScare = JumpScare(
  time: Duration(minutes: 12, seconds: 34),
  description: 'A door slams shut',
  type: JumpScareType.minor,
);

const _tile = GoldenFrame(JumpScareTile(_scare, showsTime: true));
const _minorTile = GoldenFrame(JumpScareTile(_minorScare, showsTime: true));

void main() {
  testGolden(
    'AC-9, #108 AC-33: the jump scare tile of a major scare, collapsed',
    goldenFile: 'goldens/jump_scare_tile_collapsed.png',
    surface: _surfaceSize,
    pumpState: (tester) => tester.pumpWidget(_tile),
  );

  testGolden(
    '#108 AC-33: the jump scare tile of a minor scare',
    goldenFile: 'goldens/jump_scare_tile_minor.png',
    surface: _surfaceSize,
    pumpState: (tester) => tester.pumpWidget(_minorTile),
  );

  testGolden(
    'AC-10: the jump scare tile, expanded after a tap',
    goldenFile: 'goldens/jump_scare_tile_expanded.png',
    surface: _surfaceSize,
    pumpState: (tester) async {
      await tester.pumpWidget(_tile);
      await tester.tap(find.byType(JumpScareTile));
      await tester.pumpAndSettle();
    },
  );
}
