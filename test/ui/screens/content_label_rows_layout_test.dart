import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_rows.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../navigation/now_playing_harness.dart' show playbackOf;
import '../pressed_fill_probe.dart';
import 'content_labels_harness.dart';
import 'movie_timer_harness.dart';

const _more = ContentLabelRows.more;
const _wideName = 'graphic scenes that go on for a very long time';
const _lineHeight = 18.0;

final _pageScrollable = find.byType(Scrollable).last;

/// Two full rows at most, ending with "…", that show the first names.
void _expectCutToTwoRows(WidgetTester tester) {
  final rows = shownTagRows(tester);
  expect(rows, hasLength(2));
  expect(rows.last.last, _more);
  final shown = [...rows.first, ...rows.last]..removeLast();
  expect(shown, manyNames.take(shown.length));
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('#394 AC-21: names that fit all show, and a tap opens nothing', (
    tester,
  ) async {
    await openLabelsPage(tester, fewNames);

    final rows = shownTagRows(tester);
    expect(rows, hasLength(lessThanOrEqualTo(2)));
    expect(rows.expand((row) => row), fewNames);

    await tester.tap(tagOf(fewNames.first));
    await tester.pumpAndSettle();
    expect(labelSheet, findsNothing);
  });

  testWidgets('#394 AC-22: names that do not fit end with "…" on row 2', (
    tester,
  ) async {
    await openLabelsPage(tester, manyNames);

    _expectCutToTwoRows(tester);
    expect(
      tester.getSize(labelTags).height,
      greaterThanOrEqualTo(kMinInteractiveDimension),
    );
  });

  testWidgets('#394 AC-23: a name wider than the row stays on one line, '
      'scaled down', (tester) async {
    await openLabelsPage(tester, [_wideName]);

    final tag = tester.getRect(tagOf(_wideName));
    final text = find.descendant(
      of: tagOf(_wideName),
      matching: find.text(_wideName),
    );
    expect(tag.right, lessThanOrEqualTo(phone.width));
    expect(tag.width, tester.getSize(labelTags).width);
    // getRect applies the FittedBox's scale, and getSize doesn't.
    expect(tester.getRect(text).width, lessThan(tester.getSize(text).width));
    final paragraph = tester.renderObject<RenderParagraph>(text);
    expect(paragraph.size.height, _lineHeight);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final width in [360.0, 320.0]) {
    testWidgets('#394 AC-25: at 2x text on a $width wide phone there are two '
        'rows, and Watch Movie is reachable', (tester) async {
      await openLabelsPage(
        tester,
        manyNames,
        surface: Size(width, 640),
        textScale: 2,
      );
      _expectCutToTwoRows(tester);

      final watch = find.text(MovieScreen.watchLabel);
      await tester.scrollUntilVisible(watch, 100, scrollable: _pageScrollable);
      await tester.pumpAndSettle();
      await tester.tap(watch);
      await tester.pumpAndSettle();
      expect(playbackOf(tester).isPlaying, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('#394 AC-27: holding any tag presses "…" only, until release', (
    tester,
  ) async {
    await openLabelsPage(tester, manyNames);
    final first = tagOf(manyNames.first);

    final press = await tester.startGesture(tester.getCenter(first));
    await tester.pump(kPressTimeout);
    await tester.pump(const Duration(seconds: 1));
    expect(
      paintedFillColor(tester, pressedFillIn(tagOf(_more))),
      AppLook.standard.surface.rowPressed,
    );
    expect(paintedFillColor(tester, pressedFillIn(first)).a, 0);
    await press.cancel();
    await tester.pumpAndSettle();
    expect(paintedFillColor(tester, pressedFillIn(tagOf(_more))).a, 0);
    expect(labelSheet, findsNothing);

    await expectPressFades(
      tester,
      target: first,
      fill: pressedFillIn(tagOf(_more)),
      full: AppLook.standard.surface.rowPressed,
      nested: true,
    );
  });
}
