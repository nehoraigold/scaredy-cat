import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Whether the text [finder] finds is laid out on one line, with none of it
/// cut off.
bool isWholeOnOneLine(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  const unbounded = double.infinity;
  return paragraph.size.height == paragraph.getMinIntrinsicHeight(unbounded) &&
      paragraph.size.width >= paragraph.getMaxIntrinsicWidth(unbounded);
}
