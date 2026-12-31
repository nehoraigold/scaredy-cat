import 'package:flutter_test/flutter_test.dart';

import '../scare_row_probe.dart';
import '../screens/movie_page_harness.dart';
import '../screens/scare_list_harness.dart';

const _rowGap = 14.0;

bool _fitsBesideType(ScareRowProbe row, String time) =>
    row.typeRect.right + _rowGap + row.rectOf(time).width <=
    row.chevronRect.left - _rowGap;

void _expectBesideType(ScareRowProbe row, String time) {
  expect(row.rectOf(time).left, row.typeRect.right + _rowGap);
  expect(row.rectOf(time).center.dy, row.typeRect.center.dy);
}

void _expectUnderType(ScareRowProbe row, String time) {
  expect(row.rectOf(time).left, row.typeRect.left);
  expect(row.rectOf(time).top, greaterThanOrEqualTo(row.typeRect.bottom));
}

// Lives here for this folder's real fonts: the placeholder font is so wide
// that rows wrap on a phone even at 1x.
void main() {
  for (final width in [360.0, 320.0]) {
    testWidgets('#498 AC-8: at 2x text on ${width.toInt()} dp no type or time '
        'is cut off, and one that does not fit is under its type', (
      tester,
    ) async {
      await openMixedList(tester, width: width, textScale: 2);

      for (final [type, time] in mixedRowsWithTimes) {
        final row = await showScareRow(tester, type);
        expectNothingCutOff(tester, row, time);
        _fitsBesideType(row, time)
            ? _expectBesideType(row, time)
            : _expectUnderType(row, time);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('#498 AC-8: at 1x text on 320 dp every row is on one line', (
    tester,
  ) async {
    await openMixedList(tester, width: 320, textScale: 1);

    for (final [type, time] in mixedRowsWithTimes) {
      final row = ScareRowProbe(tester, type);
      expectNothingCutOff(tester, row, time);
      _expectBesideType(row, time);
    }
    expect(tester.takeException(), isNull);
  });
}
