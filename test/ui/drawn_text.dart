import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'navigation/shared_header_harness.dart' show headerTitle;

/// The one text inside [widget], as it's drawn.
RenderParagraph drawnTextIn(Finder widget) =>
    find
            .descendant(of: widget, matching: find.byType(RichText))
            .evaluate()
            .single
            .renderObject!
        as RenderParagraph;

/// The visible screen's title, as it's drawn.
RenderParagraph drawnTitle() => drawnTextIn(headerTitle);

/// Where [text]'s lines are drawn on the screen, from the first to the last.
List<Rect> drawnLines(RenderParagraph text) {
  final boxes = text.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.text.toPlainText().length),
  );
  return [
    for (final box in boxes)
      box.toRect().shift(text.localToGlobal(Offset.zero)),
  ];
}

int lineCount(RenderParagraph text) =>
    {for (final line in drawnLines(text)) line.top}.length;

/// How many times its style's size [text] is drawn at.
double drawnScale(RenderParagraph text) {
  final fontSize = text.text.style!.fontSize!;
  return text.textScaler.scale(fontSize) / fontSize;
}
