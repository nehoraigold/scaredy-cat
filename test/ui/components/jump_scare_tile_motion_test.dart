import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'jump_scare_tile_motion_harness.dart';

const _major = 'Major';
const _minor = 'Minor';

Future<double> _fullHeight(WidgetTester tester) async {
  await tapTile(tester, _major);
  await tester.pumpAndSettle();
  final full = revealHeight(tester, _major);
  await tapTile(tester, _major);
  await tester.pumpAndSettle();
  return full;
}

void main() {
  testWidgets('AC-1a: expanding grows and fades the description in over '
      'move', (tester) async {
    await pumpTiles(tester, [doorSlam]);
    final full = await _fullHeight(tester);

    await tapTile(tester, _major);
    await tester.pump(halfMove);
    expect(find.text(doorSlam.description), findsOneWidget);
    expect(revealHeight(tester, _major), inExclusiveRange(0, full));
    expect(revealOpacity(tester, _major), inExclusiveRange(0, 1));

    await tester.pump(halfMove);
    expect(revealHeight(tester, _major), full);
    expect(revealOpacity(tester, _major), 1);
  });

  testWidgets('AC-1b: collapsing shrinks the description and then removes '
      'it', (tester) async {
    await pumpTiles(tester, [doorSlam]);
    final full = await _fullHeight(tester);
    await tapTile(tester, _major);
    await tester.pumpAndSettle();

    await tapTile(tester, _major);
    await tester.pump(halfMove);
    expect(revealHeight(tester, _major), inExclusiveRange(0, full));

    // An animation is done only once its time has passed its duration.
    await tester.pump(halfMove + const Duration(milliseconds: 1));
    await tester.pump();
    expect(find.text(doorSlam.description), findsNothing);
  });

  testWidgets('AC-1c: the chevron turns a half turn between the two upright '
      'glyphs', (tester) async {
    await pumpTiles(tester, [doorSlam]);
    expect(chevronGlyph(tester).glyph, AppGlyph.expand);
    expect(chevronAngle(tester), 0);

    await tapTile(tester, _major);
    await tester.pump(halfMove);
    final midway = AppMotion.standard.transform(0.5) * pi;
    expect(chevronAngle(tester), closeTo(midway, 1e-6));
    expect(chevronGlyph(tester).glyph, AppGlyph.expand);

    await tester.pumpAndSettle();
    expect(chevronGlyph(tester).glyph, AppGlyph.collapse);
    expect(chevronAngle(tester), 0);

    await tapTile(tester, _major);
    await tester.pump(halfMove);
    expect(chevronAngle(tester), inExclusiveRange(0, pi));
    await tester.pumpAndSettle();
    expect(chevronGlyph(tester).glyph, AppGlyph.expand);
    expect(chevronAngle(tester), 0);
  });

  testWidgets('AC-1d: a tap mid-expand turns it around without a jump', (
    tester,
  ) async {
    await pumpTiles(tester, [doorSlam]);
    await tapTile(tester, _major);
    await tester.pump(halfMove);
    var previous = revealHeight(tester, _major);

    await tapTile(tester, _major);
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final height = revealHeight(tester, _major);
      expect(height, lessThanOrEqualTo(previous));
      previous = height;
    }
    await tester.pumpAndSettle();
    expect(find.text(doorSlam.description), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final taps in [4, 5]) {
    testWidgets('AC-1e: $taps rapid taps end '
        '${taps.isOdd ? 'expanded' : 'collapsed'}', (tester) async {
      await pumpTiles(tester, [doorSlam]);

      for (var tap = 0; tap < taps; tap++) {
        await tapTile(tester, _major);
        await tester.pump(const Duration(milliseconds: 30));
      }
      await tester.pumpAndSettle();

      final shown = find.text(doorSlam.description).evaluate().isNotEmpty;
      expect(shown, taps.isOdd);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('AC-1f: a collapsed tile has no description in the tree', (
    tester,
  ) async {
    await pumpTiles(tester, [doorSlam]);

    expect(find.text(doorSlam.description), findsNothing);
    expect(revealHeight(tester, _major), 0);
  });

  testWidgets('AC-8d: each tile keeps its own expansion', (tester) async {
    await pumpTiles(tester, [doorSlam, mirror]);

    await tapTile(tester, _minor);
    await tester.pumpAndSettle();

    expect(find.text(mirror.description), findsOneWidget);
    expect(find.text(doorSlam.description), findsNothing);
  });
}
