import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_end_clearance.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/scare_at.dart';
import '../fake_system_insets.dart';
import 'scare_reveal_harness.dart';

void main() {
  testWidgets('#328 AC-1: opening the last scare at the end shows all of it', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    await openLongMovie(tester);
    await scrollToEnd(tester);

    await tapRow(tester, tileFromEnd(0));
    await tester.pumpAndSettle();

    expectShown(tester, tileFromEnd(0));
  });

  testWidgets('#328 AC-2: opening a fully shown scare does not scroll', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    await openLongMovie(tester);
    final tile = tileFromEnd(4);
    await placeTileBottom(tester, tile, aboveLimit: 200);
    final before = offsetOf(tester);

    await tapRow(tester, tile);
    await tester.pumpAndSettle();

    expectShown(tester, tile);
    expect(offsetOf(tester), before);
  });

  testWidgets('#328 AC-3: closing the opened last scare never scrolls down', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    await openLongMovie(tester);
    await scrollToEnd(tester);
    await tapRow(tester, tileFromEnd(0));
    await tester.pumpAndSettle();
    var previous = offsetOf(tester);

    await tapRow(tester, tileFromEnd(0));
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
      expect(offsetOf(tester), lessThanOrEqualTo(previous));
      previous = offsetOf(tester);
    }
    await tester.pumpAndSettle();
    expect(offsetOf(tester), lessThanOrEqualTo(previous));
  });

  testWidgets('#328 E-1: a partly hidden scare scrolls the least amount', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    await openLongMovie(tester);
    final tile = tileFromEnd(3);
    await placeTileBottom(tester, tile);

    await tapRow(tester, tile);
    await tester.pumpAndSettle();

    expect(tester.getRect(tile).bottom, moreOrLessEquals(revealLimit(tester)));
    final position = moviePosition(tester);
    expect(position.pixels, lessThan(position.maxScrollExtent));
  });

  testWidgets('#328 E-6: a list too short to scroll stays at the top', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    await openLongMovie(
      tester,
      movie: movieWithScaresAt('Short Film', [seconds(60)]),
    );

    await tapRow(tester, tileFromEnd(0));
    await tester.pumpAndSettle();

    expect(offsetOf(tester), 0);
  });

  testWidgets('#328 E-7: the last scare opens clear of a bottom inset', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    fakeSystemInsets(tester, homeIndicator: 34);
    await openLongMovie(tester);
    await scrollToEnd(tester);

    await tapRow(tester, tileFromEnd(0));
    await tester.pumpAndSettle();

    expect(revealLimit(tester), 640 - AppSpacing.screenEdge - 34);
    expectShown(tester, tileFromEnd(0));
  });

  testWidgets('#328 E-10: the list ends with the bar clearance', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    fakeSystemInsets(tester, homeIndicator: 34);
    await openLongMovie(tester);

    final list = find.descendant(
      of: find.byType(MovieIdleLayout),
      matching: find.byType(SingleChildScrollView),
    );
    final padding = tester.widget<SingleChildScrollView>(list).padding!;
    final bottom = padding.resolve(TextDirection.ltr).bottom;
    expect(bottom, scrollEndClearance(tester.element(list)));
    expect(bottom, AppSpacing.screenEdge + 34);
  });

  testWidgets('#328 E-8: two scares opened in turn are each shown', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    await openLongMovie(tester);
    await scrollToEnd(tester);

    await tapRow(tester, tileFromEnd(1));
    await tester.pumpAndSettle();
    expectShown(tester, tileFromEnd(1));

    await tapRow(tester, tileFromEnd(0));
    await tester.pumpAndSettle();
    expectShown(tester, tileFromEnd(0));
  });
}
