import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../scare_row_probe.dart';
import 'movie_page_harness.dart';

/// A surface wide enough for every row to fit on one line in the test font.
void _useWideView(WidgetTester tester) {
  tester.view.physicalSize = const Size(600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Matcher _isRow({required bool isExpanded}) => isSemantics(
  isButton: true,
  hasExpandedState: true,
  isExpanded: isExpanded,
  hasTapAction: true,
);

void main() {
  testWidgets('#498 AC-1: off, each row reads glyph, type, time, chevron on '
      'one line, in movie order', (tester) async {
    _useWideView(tester);
    await openMoviePage(tester, mixedMovie, spoilerFree: false);

    expect(rowTexts(tester), mixedRowsWithTimes);
    var previousBottom = 0.0;
    for (final [type, time] in mixedRowsWithTimes) {
      final row = ScareRowProbe(tester, type);
      final timeRect = row.rectOf(time);
      expect(row.glyphRect.right, lessThan(row.typeRect.left));
      expect(timeRect.left - row.typeRect.right, 14);
      expect(timeRect.center.dy, row.typeRect.center.dy);
      expect(timeRect.right, lessThan(row.chevronRect.left));
      expect(row.tileRect.top, greaterThan(previousBottom));
      previousBottom = row.tileRect.bottom;
    }
  });

  testWidgets('#498 AC-4: on, each row\'s only text is its type', (
    tester,
  ) async {
    await openMoviePage(tester, mixedMovie, spoilerFree: true);
    await tapListHeader(tester);

    expect(rowTexts(tester), mixedRowsWithoutTimes);
    expect(find.textContaining(digits), findsNothing);
  });

  testWidgets('#498 AC-5: off, each row is one button heard as its type, then '
      'its time, and a semantics tap expands it', (tester) async {
    final semantics = tester.ensureSemantics();
    _useWideView(tester);
    await openMoviePage(tester, mixedMovie, spoilerFree: false);

    for (final [type, time] in mixedRowsWithTimes) {
      expect(find.semantics.byLabel('$time, $type'), findsNothing);
      final row = find.semantics.byLabel('$type, $time');
      expect(row, findsOne);
      expect(row.evaluate().single, _isRow(isExpanded: false));

      tester.semantics.tap(row);
      await tester.pumpAndSettle();
      expect(row.evaluate().single, _isRow(isExpanded: true));
    }
    semantics.dispose();
  });

  testWidgets('#498 AC-6: on, each row is heard as its type only, even with '
      'one expanded', (tester) async {
    final semantics = tester.ensureSemantics();
    await openMoviePage(tester, mixedMovie, spoilerFree: true);
    await tapListHeader(tester);
    await tester.tap(find.text('Major'));
    await tester.pumpAndSettle();

    expect(find.semantics.byLabel('Ghost in mirror'), findsOne);
    for (final [type] in mixedRowsWithoutTimes) {
      expect(find.semantics.byLabel(type), findsOne);
    }
    expectNoDigitsHeard();
    semantics.dispose();
  });

  testWidgets('#498 E-1: scares at zero, at the same time and over an hour '
      'show and read as type, then time', (tester) async {
    final semantics = tester.ensureSemantics();
    final movie = buildMovie(
      jumpScares: [
        scareOfTypeAt(Duration.zero, JumpScareType.minor),
        scareOfTypeAt(seconds(45), JumpScareType.major),
        scareOfTypeAt(seconds(45), JumpScareType.minor),
        scareOfTypeAt(seconds(3607), JumpScareType.unknown),
      ],
    );
    await openMoviePage(tester, movie, spoilerFree: false);

    expectRowsShownAndRead(tester, const [
      ['Minor', '0:00:00'],
      ['Major', '0:00:45'],
      ['Minor', '0:00:45'],
      ['Unknown', '1:00:07'],
    ]);
    semantics.dispose();
  });
}
