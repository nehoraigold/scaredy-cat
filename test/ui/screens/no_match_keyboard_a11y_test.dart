import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen/no_movies_view.dart';

import 'no_match_keyboard_harness.dart';
import 'sort_filter_harness.dart';

/// Every label a screen reader meets on screen, in order.
List<String> _readLabels(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.label,
];

void _expectSameMessage(WidgetTester tester, int messageId) {
  final message = tester.getSemantics(noMatchTitle);
  expect(message.id, messageId);
  expect(
    message,
    isSemantics(
      label: '${MoviesScreen.emptyTitle}\n$noMatchIn2010s',
      isLiveRegion: true,
    ),
  );
}

void main() {
  testWidgets('#481 AC-14: the switch changes nothing a screen reader hears', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpNoMatch(tester);
    final messageId = tester.getSemantics(noMatchTitle).id;
    final labels = _readLabels(tester);
    expect(labels, contains(NoMoviesView.searchAllYears));

    for (final height in <double>[0, 300, 0]) {
      await moveKeyboard(tester, height);

      _expectSameMessage(tester, messageId);
      expect(
        tester.getSemantics(searchAllYearsButton),
        isSemantics(label: NoMoviesView.searchAllYears, isButton: true),
      );
      // The cat comes and goes, so the same labels mean it's never read.
      expect(_readLabels(tester), labels);
    }
    handle.dispose();
  });
}
