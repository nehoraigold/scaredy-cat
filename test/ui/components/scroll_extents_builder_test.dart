import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/scrolling/scroll_extents_builder.dart';

/// Pumps [content] in a 200 high scroll view, under a text that spells out
/// what is hidden before and after it.
Future<void> _pump(WidgetTester tester, Widget content) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: ScrollExtentsBuilder(
      builder: (before, after, child) => Column(
        children: [
          Text('$before, $after'),
          SizedBox(height: 200, child: child),
        ],
      ),
      child: SingleChildScrollView(child: content),
    ),
  ),
);

ScrollPosition _position(WidgetTester tester, Finder scrollable) =>
    tester.state<ScrollableState>(scrollable).position;

void main() {
  testWidgets('#365: the builder follows what is hidden at both edges, as '
      'the view scrolls and as its content changes', (tester) async {
    await _pump(tester, const SizedBox(height: 500));
    await tester.pump();
    expect(find.text('0.0, 300.0'), findsOneWidget);

    _position(tester, find.byType(Scrollable)).jumpTo(120);
    await tester.pump();
    expect(find.text('120.0, 180.0'), findsOneWidget);

    await _pump(tester, const SizedBox(height: 600));
    await tester.pump();
    expect(find.text('120.0, 280.0'), findsOneWidget);
  });

  testWidgets('#365: content that fits has nothing hidden', (tester) async {
    await _pump(tester, const SizedBox(height: 200));
    await tester.pump();

    expect(find.text('0.0, 0.0'), findsOneWidget);
  });

  testWidgets('#365: a scroll view inside the content is ignored', (
    tester,
  ) async {
    await _pump(
      tester,
      const SizedBox(
        height: 100,
        child: SingleChildScrollView(child: SizedBox(height: 900)),
      ),
    );
    await tester.pump();

    _position(tester, find.byType(Scrollable).last).jumpTo(50);
    await tester.pump();

    expect(find.text('0.0, 0.0'), findsOneWidget);
  });
}
