import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/cards/expand_chevron.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/motion/reveal_transition.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';

const doorSlam = JumpScare(
  time: Duration(seconds: 65),
  description: 'Door slams',
  type: JumpScareType.major,
);
const mirror = JumpScare(
  time: Duration(seconds: 90),
  description: 'Face in the mirror',
  type: JumpScareType.minor,
);

/// Half of [AppMotion.move]: the middle of an expand or collapse.
final halfMove = AppMotion.move ~/ 2;

Future<void> pumpTiles(
  WidgetTester tester,
  List<JumpScare> scares, {
  double textScale = 1.0,
}) => pumpComponent(
  tester,
  Column(
    children: [
      for (final scare in scares) JumpScareTile(scare, showsTime: true),
    ],
  ),
  textScale: textScale,
);

/// Taps the row of the tile showing [label] (its type) and pumps one frame.
Future<void> tapTile(WidgetTester tester, String label) async {
  await tester.tap(find.text(label), warnIfMissed: false);
  await tester.pump();
}

Finder revealIn(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(JumpScareTile)),
  matching: find.byType(RevealTransition),
);

double revealHeight(WidgetTester tester, String label) =>
    tester.getSize(revealIn(label)).height;

/// The description's opacity, or null while nothing is revealed.
double? revealOpacity(WidgetTester tester, String label) {
  final opacity = find.descendant(
    of: revealIn(label),
    matching: find.byType(Opacity),
  );
  if (opacity.evaluate().isEmpty) return null;
  return tester.widget<Opacity>(opacity).opacity;
}

/// The chevron's turn in radians, 0 when it isn't turned.
double chevronAngle(WidgetTester tester) {
  final turned = find.descendant(
    of: find.byType(ExpandChevron),
    matching: find.byType(Transform),
  );
  if (turned.evaluate().isEmpty) return 0;
  final matrix = tester.widget<Transform>(turned).transform;
  return atan2(matrix.entry(1, 0), matrix.entry(0, 0));
}

GlyphIcon chevronGlyph(WidgetTester tester) => tester.widget<GlyphIcon>(
  find.descendant(
    of: find.byType(ExpandChevron),
    matching: find.byType(GlyphIcon),
  ),
);
