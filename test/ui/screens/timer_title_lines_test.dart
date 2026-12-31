import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

import '../fake_system_insets.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';

/// Longer than 2 lines of the wide test font on every surface here.
const _longTitle = 'The Texas Chainsaw Massacre: The Beginning of the End';

/// How many lines the timer's title takes on [size] with a status bar of
/// [statusBar], at [textScale].
Future<int> _titleLines(
  WidgetTester tester,
  Size size, {
  double statusBar = 0,
  double textScale = 1,
}) async {
  await startTimerAt(
    tester,
    10,
    movie: movieOfScares([
      (30, doorSlams, JumpScareType.minor),
    ], title: _longTitle),
  );
  fakeSystemInsets(tester, top: statusBar);
  useSurface(tester, size, textScale: textScale);
  await tester.pumpAndSettle();
  final title = tester.renderObject<RenderParagraph>(find.text(_longTitle));
  final lines = title.getBoxesForSelection(
    const TextSelection(baseOffset: 0, extentOffset: _longTitle.length),
  );
  return lines.map((box) => box.top).toSet().length;
}

void main() {
  for (final (height, statusBar, lines) in [(600, 40.0, 2), (599, 41.0, 1)]) {
    testWidgets('#460 AC-15: with $height inside the safe areas a long title '
        'has $lines line(s)', (tester) async {
      expect(await _titleLines(tester, phone, statusBar: statusBar), lines);
    });
  }

  for (final (textScale, lines) in [(1.49, 2), (1.5, 1)]) {
    testWidgets('#460 AC-16: on a tall screen at ${textScale}x a long title '
        'has $lines line(s)', (tester) async {
      expect(
        await _titleLines(tester, const Size(390, 1000), textScale: textScale),
        lines,
      );
    });
  }
}
