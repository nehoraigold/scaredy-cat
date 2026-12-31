import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../large_text_phone.dart';

void _expectLabelsInsideBar(WidgetTester tester) {
  final bar = tester.getRect(find.byType(GlassTabBar));
  for (final destination in appDestinations) {
    final label = find.descendant(
      of: find.byType(GlassTabBar),
      matching: find.text(destination.label),
    );
    final paragraph = tester.renderObject<RenderParagraph>(label);
    // The label never wraps and paints past its box, so its box being
    // narrower than its text is the only sign it didn't fit on one line.
    expect(
      paragraph.getMaxIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(paragraph.size.width),
      reason: destination.label,
    );
    final rect = tester.getRect(label);
    expect(bar.contains(rect.topLeft), isTrue, reason: destination.label);
    expect(bar.contains(rect.bottomRight), isTrue, reason: destination.label);
  }
}

// Lives here for this folder's real fonts: the placeholder test font draws
// every glyph as a full square, which is far wider than any real label.
void main() {
  for (final destination in appDestinations) {
    testWidgets('AC-22, AC-14: at 2x on a phone, nav labels fit with no '
        'overflow beside the search button on ${destination.label}', (
      tester,
    ) async {
      useLargeTextOnPhone(tester);
      await AppHarness(SampleMovies.two).pump(tester);
      await tester.tap(find.text(destination.label));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      _expectLabelsInsideBar(tester);
    });
  }
}
