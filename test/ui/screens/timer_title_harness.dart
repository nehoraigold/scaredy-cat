import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../drawn_text.dart';
import '../navigation/shared_header_harness.dart' show headerTitle;

/// Longer than 2 lines on every phone, in both the test and the real font.
const veryLongTitle =
    'The Texas Chainsaw Massacre: The Beginning of the End of Everything';

/// On 2 lines on every phone, even in the wide test font.
const twoLineTitle = 'Jaws Two';

/// Where the title is, and then each of its lines.
List<Rect> titlePlaces(WidgetTester tester) => [
  tester.getRect(headerTitle),
  ...drawnLines(drawnTitle()),
];

/// The title fills its 2 lines and ends in an ellipsis.
void expectTitleCutOff({String? reason}) {
  expect(lineCount(drawnTitle()), 2, reason: reason);
  expect(drawnTitle().didExceedMaxLines, isTrue, reason: reason);
}

/// The title shows to its last letter on at most 2 lines, and no word is
/// split between them.
void expectTitleWhole({String? reason}) {
  final title = drawnTitle();
  expect(title.didExceedMaxLines, isFalse, reason: reason);
  expect(lineCount(title), lessThanOrEqualTo(2), reason: reason);
  for (final word in RegExp(r'\S+').allMatches(title.text.toPlainText())) {
    expect(_linesOf(title, word), 1, reason: '${word[0]} $reason');
  }
}

/// How many lines [word] is drawn on.
int linesOfTitleWord(String word) => _linesOf(
  drawnTitle(),
  word.allMatches(drawnTitle().text.toPlainText()).single,
);

int _linesOf(RenderParagraph text, Match part) => {
  for (final box in text.getBoxesForSelection(
    TextSelection(baseOffset: part.start, extentOffset: part.end),
  ))
    box.top,
}.length;
