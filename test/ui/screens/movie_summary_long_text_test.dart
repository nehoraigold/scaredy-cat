import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'movie_fade_harness.dart' show fadeRect;
import 'movie_page_harness.dart';
import 'movie_summary_harness.dart';
import 'scare_reveal_harness.dart';

const _scales = [0.85, 1.0, 1.15, 1.5, 2.0, 3.1];

const _phones = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

Future<void> _open(
  WidgetTester tester,
  String description, {
  double textScale = 1,
  Size size = revealPhone,
  int scareCount = 24,
}) async {
  usePhone(tester, size, textScale: textScale);
  await openMoviePage(
    tester,
    describedMovie(
      description: description,
      jumpScares: movieWithScareCount(scareCount).jumpScares,
    ),
    spoilerFree: false,
  );
  await scrollToAndTapSummary(tester);
}

/// The open card's height with [lines] lines of text.
Future<double> _openHeight(
  WidgetTester tester,
  int lines, {
  required double textScale,
}) async {
  await _open(tester, linesOfText(lines), textScale: textScale);
  final height = tester.getSize(summaryCard).height;
  await tester.pumpWidget(const SizedBox());
  return height;
}

void main() {
  for (final scale in _scales) {
    testWidgets(
      '#365 AC-15: at ${scale}x text, 5 lines all show and swipes '
      'on them scroll the page',
      variant: _phones,
      (tester) async {
        await _open(tester, linesOfText(5), textScale: scale);
        expect(tester.getSize(summaryBox), tester.getSize(summaryText));
        expect(summaryPosition(tester).maxScrollExtent, 0);

        final before = offsetOf(tester);
        await swipeSummary(tester, -100);

        expect(offsetOf(tester), greaterThan(before));
      },
    );

    testWidgets('#365 AC-16: at ${scale}x text, 6 lines are as tall as 5 and '
        'scroll to the last', (tester) async {
      final fiveLines = await _openHeight(tester, 5, textScale: scale);

      await _open(tester, linesOfText(6), textScale: scale);
      expect(tester.getSize(summaryCard).height, fiveLines);
      expect(summaryPosition(tester).maxScrollExtent, greaterThan(0));

      await swipeSummary(tester, -300);
      expect(bottomOf(tester, summaryText), bottomOf(tester, summaryBox));
    });
  }

  testWidgets('#365 AC-17: one line takes only its own height', (tester) async {
    await _open(tester, linesOfText(1));

    expect(tester.getSize(summaryBox), tester.getSize(summaryText));
    final oneLine = tester.getSize(summaryBox).height;
    await tester.pumpWidget(const SizedBox());
    await _open(tester, linesOfText(5));
    expect(tester.getSize(summaryBox).height, oneLine * 5);
  });

  testWidgets(
    '#365 AC-18: swipes on long text move only the text, past its '
    'top and end too',
    variant: _phones,
    (tester) async {
      await _open(tester, longText);
      final page = offsetOf(tester);
      final position = summaryPosition(tester);

      await swipeSummary(tester, -60);
      expect(position.pixels, greaterThan(0));
      expect(offsetOf(tester), page);

      for (final (dy, end) in [
        (-2000.0, position.maxScrollExtent),
        (-200.0, position.maxScrollExtent),
        (2000.0, 0.0),
        (200.0, 0.0),
      ]) {
        await swipeSummary(tester, dy);
        expect(position.pixels, end);
        expect(offsetOf(tester), page);
      }
    },
  );

  testWidgets('#365 AC-19: the text and the page keep separate positions', (
    tester,
  ) async {
    await _open(tester, longText);
    await swipeSummary(tester, -60);
    final scrolled = summaryPosition(tester).pixels;
    expect(scrolled, greaterThan(0));

    final page = offsetOf(tester);
    await tester.drag(summaryHeader, const Offset(0, 80));
    await tester.pumpAndSettle();

    expect(offsetOf(tester), isNot(page));
    expect(summaryPosition(tester).pixels, scrolled);
  });

  testWidgets("#365 AC-19: scrolling the text leaves the page's fade alone", (
    tester,
  ) async {
    await _open(tester, longText, scareCount: 3);
    final fade = fadeRect(tester);
    // At its full height, the fade couldn't show the text's own extent.
    expect(fade.height, lessThan(AppSizes.bottomFadeHeight));

    await swipeSummary(tester, -60);

    expect(summaryPosition(tester).pixels, greaterThan(0));
    expect(fadeRect(tester), fade);
  });

  testWidgets('#365 AC-20: reopening starts at the top', (tester) async {
    await _open(tester, longText);
    await swipeSummary(tester, -60);
    expect(summaryPosition(tester).pixels, greaterThan(0));

    await tapSummary(tester);
    await tapSummary(tester);

    expect(summaryPosition(tester).pixels, 0);
  });

  testWidgets(
    '#365 AC-21: on desktop the page has a scrollbar and the text none',
    variant: TargetPlatformVariant.desktop(),
    (tester) async {
      await _open(tester, longText);

      final scrollbar = find.bySubtype<RawScrollbar>();
      expect(scrollbar, findsWidgets);
      expect(
        find.descendant(of: summaryCard, matching: scrollbar),
        findsNothing,
      );
    },
  );

  for (final (name, text) in [
    ('5,000 characters', 'word ' * 1000),
    ('an unbroken 200-character word', 'w' * 200),
  ]) {
    testWidgets('#365 AC-22: $name fit in 5 lines at 2x text on 320 dp', (
      tester,
    ) async {
      const narrow = Size(320, 640);
      final fiveLines = await _openHeight(tester, 5, textScale: 2);

      await _open(tester, text.trim(), textScale: 2, size: narrow);

      expect(tester.takeException(), isNull);
      expect(tester.getSize(summaryCard).height, fiveLines);
      expect(summaryPosition(tester).maxScrollExtent, greaterThan(0));
    });
  }
}
