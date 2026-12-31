import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_summary_card.dart';

import '../../fakes/movie_builder.dart';
import 'movie_page_harness.dart';

const premise = 'A crew answers a distress call.';

/// [count] short lines, so tests know exactly how many a text has.
String linesOfText(int count) =>
    [for (var line = 1; line <= count; line++) 'L$line'].join('\n');

/// Well over the lines that show at once.
final longText = linesOfText(20);

/// A movie with [description] and enough scares that its page scrolls.
Movie describedMovie({
  String? description = premise,
  String? cut,
  List<JumpScare>? jumpScares,
}) => buildMovie(
  title: 'Long Film',
  jumpScares: jumpScares ?? movieWithScareCount(24).jumpScares,
  description: description,
  cut: cut,
);

final summaryCard = find.byType(MovieSummaryCard);

final summaryHeader = find.descendant(
  of: summaryCard,
  matching: find.text(MovieSummaryCard.heading),
);

/// The scroll box around the open card's text.
final summaryBox = find.descendant(
  of: summaryCard,
  matching: find.byType(SingleChildScrollView),
);

final summaryText = find.descendant(
  of: summaryBox,
  matching: find.byType(Text),
);

/// Taps the "Summary" row and settles.
Future<void> tapSummary(WidgetTester tester) async {
  await tester.tap(summaryHeader);
  await tester.pumpAndSettle();
}

/// Brings the "Summary" row to the top of the screen, for text sizes at which
/// it starts further down, then taps it.
Future<void> scrollToAndTapSummary(WidgetTester tester) async {
  await tester.ensureVisible(summaryHeader);
  await tester.pumpAndSettle();
  await tapSummary(tester);
}

ScrollPosition summaryPosition(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: summaryBox, matching: find.byType(Scrollable)),
    )
    .position;

/// Swipes by [dy], starting on the open card's text, and settles.
Future<void> swipeSummary(WidgetTester tester, double dy) async {
  final top = tester.getRect(summaryBox).topCenter;
  await tester.dragFrom(top + const Offset(0, 12), Offset(0, dy));
  await tester.pumpAndSettle();
}

double topOf(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder).dy;

double bottomOf(WidgetTester tester, Finder finder) =>
    tester.getBottomLeft(finder).dy;
