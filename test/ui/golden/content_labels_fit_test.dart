import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/content_label_tag.dart';

import '../screens/content_labels_harness.dart';

const _boldText = FakeAccessibilityFeatures(boldText: true);

/// How much the text in [tag] is scaled down: 1 means not at all.
double _scaleOf(WidgetTester tester, Finder tag) {
  final text = find.descendant(of: tag, matching: find.byType(Text));
  final paragraph = tester.renderObject<RenderBox>(text);
  return tester.getRect(text).width / paragraph.size.width;
}

// Lives here for this folder's real fonts: the placeholder font is as wide
// in bold as in regular, so it would hide a wrong measurement.
void main() {
  for (final textScale in [1.0, 2.0]) {
    testWidgets('#394 AC-24: with bold text at ${textScale}x no name that '
        'fits a row is scaled down', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = _boldText;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openLabelsPage(tester, manyNames, textScale: textScale);

      expect(shownTagRows(tester), hasLength(lessThanOrEqualTo(2)));
      final tags = find.descendant(
        of: labelTags,
        matching: find.byType(ContentLabelTag),
      );
      for (final tag in tester.widgetList(tags).toList()) {
        final scale = _scaleOf(tester, find.byWidget(tag));
        expect(scale, moreOrLessEquals(1, epsilon: 0.001), reason: '$tag');
      }
      final style = tester
          .renderObject<RenderParagraph>(find.text(manyNames.first).last)
          .text
          .style;
      expect(style?.fontWeight, FontWeight.bold);
      expect(tester.takeException(), isNull);
    });
  }
}
