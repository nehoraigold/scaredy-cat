import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/cards/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'component_harness.dart';
import 'jump_scare_tile_motion_harness.dart';

const _major = 'Major';

Future<double> _settledHeight(WidgetTester tester) async {
  await tapTile(tester, _major);
  await tester.pumpAndSettle();
  return revealHeight(tester, _major);
}

void main() {
  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-5a, AC-6a: with $name a scare expands and collapses in '
        'one frame', (tester) async {
      final semantics = tester.ensureSemantics();
      useReduceMotionSetting(tester, setting);
      await pumpTiles(tester, [doorSlam]);

      await tapTile(tester, _major);
      expect(revealOpacity(tester, _major), 1);
      expect(chevronGlyph(tester).glyph, AppGlyph.collapse);
      expect(chevronAngle(tester), 0);
      expect(find.bySemanticsLabel(doorSlam.description), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);

      await tapTile(tester, _major);
      expect(find.text(doorSlam.description), findsNothing);
      expect(chevronGlyph(tester).glyph, AppGlyph.expand);
      semantics.dispose();
    });
  }

  testWidgets('AC-5e: turning reduce motion on makes the next toggle a cut', (
    tester,
  ) async {
    await pumpTiles(tester, [doorSlam]);
    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    await tester.pump();

    await tapTile(tester, _major);

    expect(revealOpacity(tester, _major), 1);
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-6a: the expanded flag flips on the tap frame and the '
      'description is read once it has height', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpTiles(tester, [doorSlam]);
    final row = find.byType(CardRowInk);

    await tapTile(tester, _major);
    expect(
      tester.getSemantics(row),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: true),
    );

    await tester.pump(halfMove);
    expect(revealHeight(tester, _major), greaterThan(0));
    expect(find.bySemanticsLabel(doorSlam.description), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('AC-6b: mid-animation the row stays a 48 dp target, and a '
      'collapsing description takes no taps and is not read', (tester) async {
    await pumpTiles(tester, [doorSlam]);
    await _settledHeight(tester);

    await tapTile(tester, _major);
    await tester.pump(halfMove);

    expect(tester.getSize(find.byType(CardRowInk)).height, greaterThan(48));
    final reveal = revealIn(_major);
    final ignore = tester.widget<IgnorePointer>(
      find.descendant(of: reveal, matching: find.byType(IgnorePointer)).first,
    );
    final exclude = tester.widget<ExcludeSemantics>(
      find.descendant(of: reveal, matching: find.byType(ExcludeSemantics)),
    );
    expect(ignore.ignoring, isTrue);
    expect(exclude.excluding, isTrue);
  });

  testWidgets('AC-8a: an empty description expands without throwing and '
      'reveals no more than one line', (tester) async {
    const silent = JumpScare(
      time: Duration(seconds: 120),
      description: '',
      type: JumpScareType.major,
    );
    await pumpTiles(tester, [doorSlam]);
    final oneLine = await _settledHeight(tester);
    await pumpTiles(tester, [silent]);

    await tapTile(tester, _major);
    for (var t = 0; t < 3; t++) {
      await tester.pump(AppMotion.move ~/ 3);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(revealHeight(tester, _major), lessThanOrEqualTo(oneLine));
  });

  testWidgets('AC-8b: a long description at 2x text never overflows while '
      'expanding', (tester) async {
    final long = JumpScare(
      time: const Duration(seconds: 90),
      description: 'Something moves behind the curtain ' * 8,
      type: JumpScareType.major,
    );
    // The Movie screen scrolls its scare list, as this does.
    await pumpComponent(
      tester,
      SingleChildScrollView(child: JumpScareTile(long, showsTime: true)),
      textScale: 2,
    );

    await tapTile(tester, _major);
    for (var t = 0; t < 10; t++) {
      await tester.pump(AppMotion.move ~/ 10);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-8c: removing a tile mid-animation disposes its controller '
      'cleanly', (tester) async {
    await pumpTiles(tester, [doorSlam]);
    await tapTile(tester, _major);
    await tester.pump(halfMove);

    await pumpComponent(tester, const SizedBox.shrink());
    await tester.pump(AppMotion.move);

    expect(find.byType(JumpScareTile), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
