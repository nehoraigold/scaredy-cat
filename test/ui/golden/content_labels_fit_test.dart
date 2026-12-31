import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tag.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tags.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import '../screens/content_labels_harness.dart';
import 'golden_frame.dart';

void _useBoldText(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(boldText: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// How much the text in [tag] is scaled down: 1 means not at all.
double _scaleOf(WidgetTester tester, Finder tag) {
  final text = find.descendant(of: tag, matching: find.byType(Text));
  final paragraph = tester.renderObject<RenderBox>(text);
  return tester.getRect(text).width / paragraph.size.width;
}

void _expectBoldAtFullSize(WidgetTester tester) {
  final tags = find.descendant(
    of: labelTags,
    matching: find.byType(ContentLabelTag),
  );
  expect(tags, findsWidgets);
  for (final tag in tester.widgetList(tags).toList()) {
    final scale = _scaleOf(tester, find.byWidget(tag));
    expect(scale, moreOrLessEquals(1, epsilon: 0.001), reason: '$tag');
  }
  final style = tester
      .renderObject<RenderParagraph>(find.text(manyNames.first).last)
      .text
      .style;
  expect(style?.fontWeight, FontWeight.bold);
}

// Lives here for this folder's real fonts: the placeholder font is as wide
// in bold as in regular, so it would hide a wrong measurement.
void main() {
  for (final textScale in [1.0, 2.0]) {
    testWidgets('#394 AC-24: with bold text at ${textScale}x no name that '
        'fits a row is scaled down', (tester) async {
      _useBoldText(tester);
      await openLabelsPage(tester, manyNames, textScale: textScale);

      expect(shownTagRows(tester), hasLength(lessThanOrEqualTo(2)));
      _expectBoldAtFullSize(tester);
      expect(tester.takeException(), isNull);
    });

    // The tests' Roboto is as wide in bold as in the tag's own weight, so
    // only a font whose weights differ in width shows a wrong measurement.
    testWidgets('#394 AC-24: with bold text at ${textScale}x no name is scaled '
        'down in a font that is wider in bold', (tester) async {
      _useBoldText(tester);
      await tester.pumpWidget(
        GoldenFrame(
          DefaultTextStyle.merge(
            style: const TextStyle(fontFamily: AppTypography.displayFamily),
            child: ContentLabelTags(manyNames, onShowAll: () {}),
          ),
          textScale: textScale,
        ),
      );

      _expectBoldAtFullSize(tester);
    });
  }
}
