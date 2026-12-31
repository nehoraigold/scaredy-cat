import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../scare_row_probe.dart';
import '../screens/movie_page_harness.dart';
import '../screens/scare_list_harness.dart';

const _wrappedHeight = 96.0;
const _gap = 8.0;

const _type = 'Major';
const _time = '0:00:30';
const _descriptions = {
  _type: 'Ghost in mirror',
  'Minor': 'Door slams',
  'Unknown': 'Something moves',
};

final _description = find.text(_descriptions[_type]!);

Future<ScareRowProbe> _showWrappedRow(WidgetTester tester) async {
  await openMixedList(tester, width: 320, textScale: 2);
  return showScareRow(tester, _type);
}

Future<void> _tapBelowTop(
  WidgetTester tester,
  ScareRowProbe row,
  double offset,
) async {
  await tester.tapAt(row.tileRect.topCenter + Offset(0, offset));
  await tester.pumpAndSettle();
}

void _expectWholeInTile(WidgetTester tester, ScareRowProbe row, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(row.text(text));
  expect(paragraph.didExceedMaxLines, isFalse, reason: text);
  final rect = row.rectOf(text);
  expect(row.tileRect.expandToInclude(rect), row.tileRect, reason: text);
}

// Lives here for this folder's real fonts, so rows wrap as on a phone.
void main() {
  testWidgets('#509 AC-6: at 2x text on 320 dp nothing is cut off, collapsed '
      'or expanded', (tester) async {
    await openMixedList(tester, width: 320, textScale: 2);

    for (final [type, time] in mixedRowsWithTimes) {
      final row = await showScareRow(tester, type);
      expectNothingCutOff(tester, row, time);

      await tester.tap(row.typeText);
      await tester.pumpAndSettle();
      expectNothingCutOff(tester, row, time);
      _expectWholeInTile(tester, row, _descriptions[type]!);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('#509 E-1: an open wrapped row keeps the space around its '
      'text', (tester) async {
    final row = await _showWrappedRow(tester);

    await tester.tap(row.typeText);
    await tester.pumpAndSettle();

    final descriptionTop = tester.getRect(_description).top;
    final timeBottom = row.rectOf(_time).bottom;
    expect(descriptionTop - timeBottom, greaterThanOrEqualTo(_gap));
    expect(row.rowRect.height, _wrappedHeight);
    expect(row.topGap, _gap);
  });

  testWidgets('#509 E-2: the space around the text of a wrapped row takes '
      'taps', (tester) async {
    final row = await _showWrappedRow(tester);

    await _tapBelowTop(tester, row, _gap / 2);
    expect(_description, findsOneWidget);

    await _tapBelowTop(tester, row, _wrappedHeight - _gap / 2);
    expect(_description, findsNothing);
  });

  testWidgets('#509 E-3: three quick taps leave a wrapped row open', (
    tester,
  ) async {
    final row = await _showWrappedRow(tester);

    for (var tap = 0; tap < 3; tap++) {
      await tester.tap(row.typeText);
      await tester.pump(AppMotion.move ~/ 2);
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_description, findsOneWidget);
    expect(row.topGap, _gap);
  });
}
