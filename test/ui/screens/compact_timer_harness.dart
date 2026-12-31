import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';

import '../app_harness.dart';
import '../golden/golden_scare_description.dart';
import 'bottom_fade_harness.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'timer_fade_harness.dart';

/// The widths and large text sizes the timer has to fit on a short screen.
const compactViews = [
  (width: 360.0, textScale: 1.3),
  (width: 320.0, textScale: 1.3),
  (width: 360.0, textScale: 2.0),
  (width: 320.0, textScale: 2.0),
];

/// The mockups' title. At 2x its long word shrinks it, and so the header; a
/// title of short words like "Jaws" leaves the description 20 less.
const compactTitle = 'The Haunting';

/// A 3:00 long movie whose scare at 0:30 has the longest bundled description.
Movie longestDescribed({String title = compactTitle}) => movieOfScares([
  (30, longestBundledDescription, JumpScareType.major),
], title: title);

/// Starts [movie]'s timer, moves it to [second] and shows it on a phone 640
/// high with both bars, so 568 is left inside the safe areas.
Future<AppHarness> showCompactTimer(
  WidgetTester tester, {
  required double textScale,
  double width = 360,
  Movie? movie,
  int second = 10,
  bool spoilerFree = false,
  bool majorOnly = false,
}) async {
  final app = await startTimerAt(
    tester,
    second,
    movie: movie ?? longestDescribed(),
    spoilerFree: spoilerFree,
    majorOnly: majorOnly,
  );
  fakeSystemBars(tester);
  await showOn(tester, Size(width, 640), textScale: textScale);
  app.tapFeedback.reset();
  return app;
}

/// Shows the running timer on [size] at [textScale] from now on.
Future<void> showOn(
  WidgetTester tester,
  Size size, {
  required double textScale,
}) async {
  useSurface(tester, size, textScale: textScale);
  await tester.pumpAndSettle();
}

Rect ringRect(WidgetTester tester) => tester.getRect(find.byType(TimerRing));

/// The space between the header and the ring.
double gapAboveRing(WidgetTester tester) =>
    ringRect(tester).top - tester.getRect(dialArea).top;

/// Where the description's lines are drawn, from the first to the last.
List<Rect> _descriptionLines(WidgetTester tester) {
  final text = tester.renderObject<RenderParagraph>(
    find.descendant(
      of: find.byType(NextScareDetails),
      matching: find.byType(RichText),
    ),
  );
  final boxes = text.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.text.toPlainText().length),
  );
  return [
    for (final box in boxes)
      box.toRect().shift(text.localToGlobal(Offset.zero)),
  ];
}

Rect firstDescriptionLine(WidgetTester tester) =>
    _descriptionLines(tester).first;

Rect lastDescriptionLine(WidgetTester tester) => _descriptionLines(tester).last;

/// The description shows as much as fits at [textScale]: all of it at 1.3x,
/// and at 2x its first line, clear of the fade that shows there's more.
void expectDescriptionShows(WidgetTester tester, {required double textScale}) {
  if (textScale < 2) {
    expectDialFits(tester);
    expect(find.byType(NextScareDetails), findsOneWidget);
    return;
  }
  expectDialFades(tester);
  final area = tester.getRect(dialArea);
  final line = firstDescriptionLine(tester);
  expect(line.top, greaterThanOrEqualTo(ringRect(tester).bottom));
  expect(line.bottom, lessThanOrEqualTo(area.bottom));
  expect(line.center.dy, lessThan(fadeRectIn(tester, dialArea).top));
}

/// Nothing under the ring suggests there's more to see.
void expectNothingMore(WidgetTester tester) {
  expectDialFits(tester);
  expect(find.byType(NextScareDetails), findsNothing);
}
