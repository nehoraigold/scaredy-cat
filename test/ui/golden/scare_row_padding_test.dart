import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/components/cards/card_hairline.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../scare_row_probe.dart';
import '../screens/movie_page_harness.dart';
import '../screens/scare_list_harness.dart';
import 'golden_frame.dart';
import 'golden_surface.dart';

const _oneLineHeight = 61.0;
const _wrappedHeight = 96.0;
const _gap = 8.0;

void _expectOneLine(ScareRowProbe row) {
  expect(row.rowRect.height, _oneLineHeight, reason: row.type);
  expect(row.typeRect.center.dy, row.rowRect.center.dy, reason: row.type);
  expect(row.topGap, greaterThanOrEqualTo(_gap), reason: row.type);
}

void _expectTimeBesideType(ScareRowProbe row, String time) {
  expect(row.rectOf(time).left, greaterThan(row.typeRect.right));
  expect(row.rectOf(time).center.dy, row.rowRect.center.dy);
}

void _expectWrapped(ScareRowProbe row, String time) {
  expect(row.rectOf(time).top, greaterThanOrEqualTo(row.typeRect.bottom));
  expect(row.rowRect.height, _wrappedHeight, reason: row.type);
  expect(row.topGap, _gap, reason: row.type);
  expect(row.bottomGapUnder(time), _gap, reason: row.type);
}

Finder _inList(Type type) => find.descendant(
  of: find.byType(ScareListCard),
  matching: find.byType(type),
);

// Lives here for this folder's real fonts, so rows wrap as on a phone.
void main() {
  for (final width in [320.0, 360.0]) {
    testWidgets('#509 AC-1: at 2x text on ${width.toInt()} dp every row '
        'wraps, with space above and below its text', (tester) async {
      await openMixedList(tester, width: width, textScale: 2);

      for (final [type, time] in mixedRowsWithTimes) {
        _expectWrapped(ScareRowProbe(tester, type), time);
      }
    });
  }

  testWidgets('#509 AC-2: wrapped text stays clear of the hairlines and the '
      'bottom of the card', (tester) async {
    await openMixedList(tester, width: 320, textScale: 2);

    final hairlines = _inList(CardHairline);
    expect(hairlines, findsNWidgets(mixedRowsWithTimes.length));
    for (final (index, [type, time]) in mixedRowsWithTimes.indexed) {
      final row = ScareRowProbe(tester, type);
      final isLast = index == mixedRowsWithTimes.length - 1;
      final top = tester.getRect(hairlines.at(index)).bottom;
      final bottom = isLast
          ? tester.getRect(_inList(AppCard)).bottom
          : tester.getRect(hairlines.at(index + 1)).top;
      expect(row.typeRect.top - top, greaterThanOrEqualTo(_gap));
      expect(bottom - row.rectOf(time).bottom, greaterThanOrEqualTo(_gap));
    }
  });

  testWidgets('#509 AC-3: at 2x text with spoiler-free on, the rows keep '
      'their height', (tester) async {
    await openMixedList(tester, width: 320, textScale: 2, spoilerFree: true);

    expect(rowTexts(tester), mixedRowsWithoutTimes);
    for (final [type] in mixedRowsWithoutTimes) {
      _expectOneLine(ScareRowProbe(tester, type));
    }
  });

  testWidgets('#509 AC-4: at 2x text in a 360 dp wide list only the row that '
      'wraps grows', (tester) async {
    const listWidth = 360.0;
    await openMixedList(
      tester,
      width: listWidth + 2 * AppSpacing.screenEdge,
      textScale: 2,
    );
    expect(tester.getSize(find.byType(ScareListCard)).width, listWidth);

    final [major, minor, [unknown, unknownTime]] = mixedRowsWithTimes;
    for (final [type, time] in [major, minor]) {
      final row = ScareRowProbe(tester, type);
      _expectOneLine(row);
      _expectTimeBesideType(row, time);
    }
    _expectWrapped(ScareRowProbe(tester, unknown), unknownTime);
  });

  for (final width in [320.0, 360.0]) {
    for (final spoilerFree in [false, true]) {
      final mode = spoilerFree ? 'on' : 'off';
      final rows = spoilerFree ? mixedRowsWithoutTimes : mixedRowsWithTimes;

      testWidgets('#509 AC-5: at 1x text on ${width.toInt()} dp with '
          'spoiler-free $mode, every row keeps its height', (tester) async {
        await openMixedList(
          tester,
          width: width,
          textScale: 1,
          spoilerFree: spoilerFree,
        );

        expect(rowTexts(tester), rows);
        for (final [type, ...times] in rows) {
          final row = ScareRowProbe(tester, type);
          _expectOneLine(row);
          for (final time in times) {
            _expectTimeBesideType(row, time);
          }
        }
      });

      testWidgets('#509 E-4: at 3x text on ${width.toInt()} dp with '
          'spoiler-free $mode, every row grows to keep its space', (
        tester,
      ) async {
        useGoldenSurface(tester, surface: Size(width, 640));
        await tester.pumpWidget(
          GoldenFrame(mixedListCard(showsTimes: !spoilerFree), textScale: 3),
        );

        expect(rowTexts(tester), rows);
        for (final texts in rows) {
          final row = ScareRowProbe(tester, texts.first);
          expect(row.rowRect.height, greaterThan(_oneLineHeight));
          expect(row.topGap, greaterThanOrEqualTo(_gap));
          expect(row.bottomGapUnder(texts.last), greaterThanOrEqualTo(_gap));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
