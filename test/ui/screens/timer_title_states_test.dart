import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../app_harness.dart';
import '../drawn_text.dart';
import '../navigation/shared_header_harness.dart' show headerTitle;
import '../timer_harness.dart';
import 'compact_timer_harness.dart';
import 'dot_drag_harness.dart';
import 'end_movie_harness.dart';
import 'next_scare_harness.dart';
import 'timer_title_harness.dart';

/// The back button's label for screen readers.
const _backLabel = 'Back';

final _movie = movieOfScares([
  (30, doorSlams, JumpScareType.minor),
  (60, ghostInMirror, JumpScareType.major),
], title: veryLongTitle);

Future<AppHarness> _show(
  WidgetTester tester,
  Size size, {
  required double textScale,
}) => showCompactTimer(
  tester,
  width: size.width,
  height: size.height,
  textScale: textScale,
  movie: _movie,
  second: 0,
);

/// Brings the timer to each of its states, and calls [check] with its name.
Future<void> _inEveryState(
  WidgetTester tester,
  AppHarness app,
  void Function(String state) check,
) async {
  void checkAt(String label) {
    expect(find.text(label), findsOneWidget);
    check(label);
  }

  checkAt(PlaybackPhaseLabel.next);

  await tickToSecond(tester, app, 30);
  await tapPlaybackControl(tester);
  checkAt(PlaybackPhaseLabel.paused);
  await tapPlaybackControl(tester);

  final finger = await DotFinger.hold(tester);
  expect(isHeld(tester), isTrue);
  check('held');
  await finger.release();

  await openEndMenu(tester);
  checkAt(EndMovieMenuButton.endLabel);
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();

  for (final (second, label) in [
    (55, PlaybackPhaseLabel.imminent),
    (100, PlaybackPhaseLabel.noMore),
    (180, PlaybackPhaseLabel.finished),
  ]) {
    await tickToSecond(tester, app, second);
    checkAt(label);
  }
}

void main() {
  for (final size in const [Size(360, 640), Size(390, 844)]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('#510 AC-3: on $size at ${textScale}x a very long title has '
          '2 lines and ends in an ellipsis in every state', (tester) async {
        final app = await _show(tester, size, textScale: textScale);

        await _inEveryState(tester, app, (state) {
          expectTitleCutOff(reason: state);
          expect(tester.takeException(), isNull, reason: state);
        });
      });
    }
  }

  for (final (size, textScale) in const [
    (Size(320, 568), 3.0),
    (Size(800, 1280), 1.0),
  ]) {
    testWidgets('#510 AC-3: on $size at ${textScale}x a very long title takes '
        'at most 2 lines', (tester) async {
      await _show(tester, size, textScale: textScale);

      expect(lineCount(drawnTitle()), lessThanOrEqualTo(2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('#510 AC-8: screen readers get one header with the whole title, '
      'after "<" and before "…", in every state', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await _show(tester, const Size(360, 640), textScale: 1);

    await _inEveryState(tester, app, (state) {
      // While the dot is held, nothing else can be reached.
      if (state == 'held') return;
      final heard = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          '${node.label}${node.tooltip}',
      ];
      expect(heard.take(3), [
        _backLabel,
        veryLongTitle,
        switch (state) {
          EndMovieMenuButton.endLabel => EndMovieMenuButton.endLabel,
          PlaybackPhaseLabel.finished => isNot(EndMovieMenuButton.moreLabel),
          _ => EndMovieMenuButton.moreLabel,
        },
      ], reason: state);
      expect(heard.where((label) => label == veryLongTitle), hasLength(1));
      expect(
        tester.getSemantics(headerTitle),
        isSemantics(label: veryLongTitle, isHeader: true),
        reason: state,
      );
      expectTitleCutOff(reason: state);
    });
    semantics.dispose();
  });
}
