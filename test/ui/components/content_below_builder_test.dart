import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/content_below_builder.dart';

/// Pumps a list of [contentHeight] in a 200 high box, under an overlay that
/// spells out how much is below.
Future<void> _pump(WidgetTester tester, {required double contentHeight}) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            height: 200,
            child: ContentBelowBuilder(
              overlay: (contentBelow) => Text('$contentBelow'),
              child: SingleChildScrollView(
                child: SizedBox(height: contentHeight),
              ),
            ),
          ),
        ),
      ),
    );

ScrollPosition _position(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable)).position;

void main() {
  testWidgets('#460: the overlay follows how much content is below, as it '
      'scrolls and as its size changes', (tester) async {
    await _pump(tester, contentHeight: 500);
    await tester.pump();
    expect(find.text('300.0'), findsOneWidget);

    _position(tester).jumpTo(120);
    await tester.pump();
    expect(find.text('180.0'), findsOneWidget);

    _position(tester).jumpTo(300);
    await tester.pump();
    expect(find.text('0.0'), findsOneWidget);

    await _pump(tester, contentHeight: 600);
    await tester.pump();
    expect(find.text('100.0'), findsOneWidget);
  });

  testWidgets('#460: content that fits has nothing below', (tester) async {
    await _pump(tester, contentHeight: 200);
    await tester.pump();

    expect(find.text('0.0'), findsOneWidget);
  });
}
