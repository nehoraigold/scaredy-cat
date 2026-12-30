import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'movie_page_harness.dart';

void _useNarrowLargeText(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void _expectNoDigitsHeard() {
  expect(find.semantics.byLabel(digits), findsNothing);
  expect(find.semantics.byValue(digits), findsNothing);
}

Matcher _isListHeading({required bool isExpanded}) => isSemantics(
  label: 'Jump scares',
  isButton: true,
  isHeader: true,
  hasExpandedState: true,
  isExpanded: isExpanded,
  hasTapAction: true,
);

/// Whether [text] is laid out on one line.
bool _isOneLine(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  return paragraph.size.height ==
      paragraph.getMinIntrinsicHeight(double.infinity);
}

void main() {
  testWidgets('#422 AC-31: on, no count or time is ever heard, and the level '
      'is one node', (tester) async {
    final semantics = tester.ensureSemantics();
    await openMoviePage(tester, mixedMovie, spoilerFree: true);

    expect(find.semantics.byLabel('Scare level: Tame'), findsOne);
    expect(find.semantics.byLabel('Tame'), findsNothing);
    expect(find.semantics.byLabel('Scare level'), findsNothing);
    _expectNoDigitsHeard();

    await tapListHeader(tester);
    for (final type in ['Major', 'Minor', 'Unknown']) {
      expect(find.semantics.byLabel(type), findsOne);
    }
    _expectNoDigitsHeard();

    await tester.tap(find.text('Minor'));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Door slams'), findsOne);
    _expectNoDigitsHeard();
    semantics.dispose();
  });

  testWidgets('#422 AC-31: "Jump scares" is one button and heading, and its '
      'semantics tap opens the list', (tester) async {
    final semantics = tester.ensureSemantics();
    await openMoviePage(tester, mixedMovie, spoilerFree: true);
    final heading = find.semantics.byLabel('Jump scares');
    expect(heading, findsOne);
    expect(heading.evaluate().single, _isListHeading(isExpanded: false));

    tester.semantics.tap(heading);
    await tester.pumpAndSettle();

    expect(scareRows, findsNWidgets(3));
    expect(heading.evaluate().single, _isListHeading(isExpanded: true));
    semantics.dispose();
  });

  testWidgets('#422 AC-31: off, the list is heard as already expanded, with '
      'its times', (tester) async {
    final semantics = tester.ensureSemantics();
    await openMoviePage(tester, mixedMovie, spoilerFree: false);

    expect(
      find.semantics.byLabel('Jump scares').evaluate().single,
      _isListHeading(isExpanded: true),
    );
    for (final [time, type] in mixedRowsWithTimes) {
      expect(find.semantics.byLabel('$time, $type'), findsOne);
    }
    semantics.dispose();
  });

  for (final (count, level) in [
    (1, 'Tame'),
    (6, 'Moderate'),
    (15, 'Relentless'),
  ]) {
    testWidgets('#422 AC-34: at 2x text on 320 dp, $level stays on one line '
        'and the open list fits', (tester) async {
      _useNarrowLargeText(tester);
      await openMoviePage(
        tester,
        movieWithScareCount(count),
        spoilerFree: true,
      );
      expect(_isOneLine(tester, level), isTrue);

      await tester.ensureVisible(listHeader);
      await tester.pumpAndSettle();
      await tapListHeader(tester);

      expect(scareRows, findsNWidgets(count));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('#422 AC-34: off, nothing overflows at 2x text on 320 dp', (
    tester,
  ) async {
    _useNarrowLargeText(tester);
    await openMoviePage(tester, mixedMovie, spoilerFree: false);

    expect(scareRows, findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });
}
