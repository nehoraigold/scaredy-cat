import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';

import 'movie_fade_harness.dart';

export 'movie_fade_harness.dart'
    show longMovie, movieScrollable, openLongMovie, scrollToEnd, usePhone;

const revealPhone = Size(360, 640);

final scareTiles = find.byType(JumpScareTile);

/// The tile [fromEnd] places before the last one (0 is the last).
Finder tileFromEnd(int fromEnd) =>
    scareTiles.at(scareTiles.evaluate().length - 1 - fromEnd);

ScrollPosition moviePosition(WidgetTester tester) =>
    tester.state<ScrollableState>(movieScrollable).position;

double offsetOf(WidgetTester tester) => moviePosition(tester).pixels;

/// Taps [tile]'s row, near its top so a long description never takes the
/// tap, and pumps one frame.
Future<void> tapRow(WidgetTester tester, Finder tile) async {
  await tester.tapAt(tester.getRect(tile).topCenter + const Offset(0, 8));
  await tester.pump();
}

/// The lowest a shown tile may end: the bar clearance above the screen's
/// bottom.
double revealLimit(WidgetTester tester) {
  final clearance = scrollEndClearance(tester.element(scareTiles.first));
  return tester.view.physicalSize.height - clearance;
}

/// Checks that all of [tile] is on screen and clear of the bar.
void expectShown(WidgetTester tester, Finder tile) {
  final rect = tester.getRect(tile);
  expect(rect.bottom, lessThanOrEqualTo(revealLimit(tester) + 0.01));
  expect(rect.top, greaterThanOrEqualTo(0));
}

/// Scrolls without animation so [tile]'s bottom sits [aboveLimit] above
/// [revealLimit].
Future<void> placeTileBottom(
  WidgetTester tester,
  Finder tile, {
  double aboveLimit = 0,
}) async {
  final shift = tester.getRect(tile).bottom - revealLimit(tester) + aboveLimit;
  moviePosition(tester).jumpTo(offsetOf(tester) + shift);
  await tester.pump();
}
