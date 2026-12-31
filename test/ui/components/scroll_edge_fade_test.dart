import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_edge_fade.dart';

const _viewHeight = 100;
const _boundary = ValueKey('boundary');

/// Pumps a solid block [contentHeight] high in a 100 high faded view.
Future<void> _pump(WidgetTester tester, {required double contentHeight}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: _boundary,
          child: SizedBox(
            width: 10,
            height: _viewHeight.toDouble(),
            child: ScrollEdgeFade(
              extent: 20,
              child: SingleChildScrollView(
                child: SizedBox(
                  height: contentHeight,
                  child: const ColoredBox(color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _scrollTo(WidgetTester tester, double offset) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable))
      .position
      .jumpTo(offset);
  await tester.pump();
}

/// How opaque each pixel row of the view is, 0 to 255, top to bottom.
Future<List<int>> _opacities(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final bytes = await tester.runAsync<ByteData?>(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data;
  });
  const rowBytes = 10 * 4;
  return [
    for (var row = 0; row < _viewHeight; row++)
      bytes!.getUint8(row * rowBytes + 3),
  ];
}

void _expectFadesDownTo(List<int> edgeInwards, {required int height}) {
  expect(edgeInwards.first, lessThan(255 ~/ height + 10));
  expect(edgeInwards[height ~/ 2], inInclusiveRange(100, 160));
  expect(edgeInwards.skip(height).take(20), everyElement(255));
}

void main() {
  testWidgets('#365: at the top only the bottom edge fades', (tester) async {
    await _pump(tester, contentHeight: 300);
    final rows = await _opacities(tester);

    expect(rows.take(50), everyElement(255));
    _expectFadesDownTo(rows.reversed.toList(), height: 20);
  });

  testWidgets('#365: in the middle both edges fade', (tester) async {
    await _pump(tester, contentHeight: 300);
    await _scrollTo(tester, 100);
    final rows = await _opacities(tester);

    _expectFadesDownTo(rows, height: 20);
    _expectFadesDownTo(rows.reversed.toList(), height: 20);
  });

  testWidgets('#365: at the end only the top edge fades', (tester) async {
    await _pump(tester, contentHeight: 300);
    await _scrollTo(tester, 200);
    final rows = await _opacities(tester);

    _expectFadesDownTo(rows, height: 20);
    expect(rows.skip(50), everyElement(255));
  });

  testWidgets('#365: a fade is only as high as what is hidden', (tester) async {
    await _pump(tester, contentHeight: 300);
    await _scrollTo(tester, 10);

    _expectFadesDownTo(await _opacities(tester), height: 10);
  });

  testWidgets('#365: content that fits has no fade', (tester) async {
    await _pump(tester, contentHeight: 100);

    expect(await _opacities(tester), everyElement(255));
  });

  testWidgets('#365: a fade that comes and goes keeps the scroll position', (
    tester,
  ) async {
    await _pump(tester, contentHeight: 300);
    await _scrollTo(tester, 200);
    await _pump(tester, contentHeight: 310);

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, 200);
  });
}
