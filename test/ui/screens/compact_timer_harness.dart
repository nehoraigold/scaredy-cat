import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';

import '../app_harness.dart';
import '../drawn_text.dart';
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

/// The mockups' title.
const compactTitle = 'The Haunting';

/// On one line on every phone, and their words would still fit the header at
/// larger text, so only the title's cap keeps them from growing with it.
const shortTitles = ['Jaws', 'It', 'The Ring'];

/// Longer than 2 lines on every phone.
const longTitle = 'The Texas Chainsaw Massacre: The Beginning';

/// A 3:00 long movie whose scare at 0:30 has the longest bundled description.
Movie longestDescribed({String title = compactTitle}) => movieOfScares([
  (30, longestBundledDescription, JumpScareType.major),
], title: title);

/// Starts [movie]'s timer, moves it to [second] and shows it on a phone with
/// both bars, which leave 72 less than [height] inside the safe areas.
Future<AppHarness> showCompactTimer(
  WidgetTester tester, {
  required double textScale,
  double width = 360,
  double height = 640,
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
  await showOn(tester, Size(width, height), textScale: textScale);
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
List<Rect> descriptionLines() =>
    drawnLines(drawnTextIn(find.byType(NextScareDetails)));

/// The longest description shows as much as fits at [textScale]: all of it at
/// 1.3x, and at 2x its first line, clear of the fade, and the top of its
/// second, which with the fade shows there's more.
void expectDescriptionShows(WidgetTester tester, {required double textScale}) {
  if (textScale < 2) {
    expectDialFits(tester);
    expect(find.byType(NextScareDetails), findsOneWidget);
    return;
  }
  expectDialFades(tester);
  final [first, second, ...] = descriptionLines();
  expect(first.top, greaterThanOrEqualTo(ringRect(tester).bottom));
  expect(first.bottom, lessThanOrEqualTo(fadeRectIn(tester, dialArea).top));
  expect(second.top, lessThan(tester.getRect(dialArea).bottom));
}

/// Nothing under the ring suggests there's more to see.
void expectNothingMore(WidgetTester tester) {
  expectDialFits(tester);
  expect(find.byType(NextScareDetails), findsNothing);
}
