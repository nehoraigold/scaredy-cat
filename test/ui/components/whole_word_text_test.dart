import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/text/whole_word_text.dart';

import 'component_harness.dart';

const _style = TextStyle(fontSize: 32);

Future<void> _pumpInWidth(
  WidgetTester tester,
  String text, {
  required double width,
  double textScale = 1.0,
}) => pumpComponent(
  tester,
  SizedBox(
    width: width,
    child: WholeWordText(text, style: _style),
  ),
  textScale: textScale,
);

/// The top of the line that the character at [index] sits on.
double _lineTopOf(WidgetTester tester, String text, int index) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final box = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: index, extentOffset: index + 1),
  );
  return box.single.top;
}

TextScaler _scaler(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).textScaler!;

void main() {
  testWidgets('keeps the user scale when every word fits', (tester) async {
    await _pumpInWidth(tester, 'The Cat Sat', width: 300, textScale: 2);

    expect(_scaler(tester, 'The Cat Sat').scale(10), 20);
  });

  testWidgets('shrinks so the longest word stays on one line', (tester) async {
    const word = 'Hauntings';
    await _pumpInWidth(tester, word, width: 120, textScale: 2);

    expect(_scaler(tester, word).scale(10), lessThan(20));
    expect(
      _lineTopOf(tester, word, word.length - 1),
      _lineTopOf(tester, word, 0),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('wraps between words, never inside one', (tester) async {
    const title = 'The Haunting';
    await _pumpInWidth(tester, title, width: 150, textScale: 2);

    final firstLine = _lineTopOf(tester, title, 0);
    final wordStart = _lineTopOf(tester, title, 'The '.length);
    expect(wordStart, greaterThan(firstLine));
    expect(_lineTopOf(tester, title, title.length - 1), wordStart);
  });

  testWidgets('ends with an ellipsis past maxLines', (tester) async {
    await pumpComponent(
      tester,
      const SizedBox(
        width: 100,
        child: WholeWordText('The Haunting', style: _style, maxLines: 1),
      ),
    );

    final text = tester.widget<Text>(find.text('The Haunting'));
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.maxLines, 1);
  });
}
