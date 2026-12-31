import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/playback/scare_mark.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';

import '../../fakes/scare_at.dart';
import '../components/drawn_ring.dart';
import 'timer_ring_harness.dart';

const majorMark = ScareMark(position: 0.25, type: JumpScareType.major);
const minorMark = ScareMark(position: 0.5, type: JumpScareType.minor);
const unknownMark = ScareMark(position: 0.75, type: JumpScareType.unknown);

/// 1:40 long, with a scare at each of [markedMovieMarks].
final markedMovie = movieWithTypedScares({
  25: JumpScareType.major,
  50: JumpScareType.minor,
  75: JumpScareType.unknown,
}, runtime: seconds(100));

const markedMovieMarks = [majorMark, minorMark, unknownMark];

/// The running timer's ring as it's drawn right now.
DrawnRing drawnRing(WidgetTester tester) => DrawnRing(ringPainter(tester));

final _ring = find.bySemanticsLabel(TimerRing.semanticsLabel);

/// Checks that the ring draws a line for each of [marks] and none else, and
/// that screen readers hear one ring that says [value].
void expectRing(
  WidgetTester tester, {
  required List<ScareMark> marks,
  required String value,
}) {
  expect(ringPainter(tester).marks, marks);
  expect(drawnRing(tester).lines, hasLength(marks.length));
  expect(_ring, findsOneWidget);
  expect(
    tester.getSemantics(_ring),
    isSemantics(value: value, isLiveRegion: false),
  );
}

/// Checks that nothing shows where a scare falls or how many are left. The
/// ring may still be on its way in.
void expectNothingAhead(WidgetTester tester) {
  final painters = tester
      .widgetList<CustomPaint>(find.byType(CustomPaint, skipOffstage: false))
      .map((paint) => paint.painter)
      .whereType<TimerRingPainter>();
  for (final painter in painters) {
    expect(DrawnRing(painter).lines, isEmpty);
  }
  expect(
    find.semantics.byPredicate(
      (node) => '${node.label}${node.value}${node.hint}'.contains('ahead'),
    ),
    findsNothing,
  );
}

SpoilerFreePreference spoilerFreeOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<SpoilerFreePreference>();
