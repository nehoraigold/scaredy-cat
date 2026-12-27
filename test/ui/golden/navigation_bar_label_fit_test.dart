import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/navigation/app_destinations.dart';
import 'package:scaredy_cat/ui/navigation/glass_tab_bar.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../large_text_phone.dart';

// Lives here for this folder's real fonts: the placeholder test font draws
// every glyph as a full square, which is far wider than any real label.
void main() {
  testWidgets('AC-22: at 2x on a phone, nav labels fit with no overflow', (
    tester,
  ) async {
    useLargeTextOnPhone(tester);
    await AppHarness(SampleMovies.two).pump(tester);

    expect(tester.takeException(), isNull);
    final bar = tester.getRect(find.byType(GlassTabBar));
    for (final destination in appDestinations) {
      final label = tester.getRect(
        find.descendant(
          of: find.byType(GlassTabBar),
          matching: find.text(destination.label),
        ),
      );
      expect(bar.contains(label.topLeft), isTrue, reason: destination.label);
      expect(
        bar.contains(label.bottomRight),
        isTrue,
        reason: destination.label,
      );
    }
  });
}
