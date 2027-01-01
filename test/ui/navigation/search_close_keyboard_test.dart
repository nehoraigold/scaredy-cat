import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';
import 'search_from_any_tab_harness.dart';

final _closers = <String, Future<void> Function(WidgetTester)>{
  'the close button': (tester) =>
      tester.tap(find.bySemanticsLabel(MovieSearchButton.closeLabel)),
  'system Back': (tester) => tester.binding.handlePopRoute(),
};

Future<void> _openSearchWithKeyboard(WidgetTester tester) async {
  await AppHarness(SampleMovies.two).pump(tester);
  await openSearch(tester);
  expect(searchFieldFocused(tester), isTrue);
  expect(tester.testTextInput.isVisible, isTrue);
}

void main() {
  for (final MapEntry(key: name, value: close) in _closers.entries) {
    testWidgets('closing search with $name releases focus and hides the '
        'keyboard as the bar starts to close', (tester) async {
      await _openSearchWithKeyboard(tester);

      await close(tester);
      await tester.pump();

      expect(
        find.byType(MovieSearchField),
        findsOneWidget,
        reason: 'the field is still leaving',
      );
      expect(searchFieldFocused(tester), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  }

  testWidgets('reopening search while it closes focuses one new field and '
      'opens the keyboard', (tester) async {
    await _openSearchWithKeyboard(tester);
    await tester.tap(find.bySemanticsLabel(MovieSearchButton.closeLabel));
    await tester.pump();
    await tester.pump(AppMotion.move ~/ 4);

    await tester.tap(searchButton);
    await tester.pump();

    expect(find.byType(MovieSearchField), findsOneWidget);
    expect(searchFieldFocused(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.pumpAndSettle();
    expect(find.byType(MovieSearchField), findsOneWidget);
    expect(searchFieldFocused(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('with reduce motion, closing search swaps instantly and hides '
      'the keyboard', (tester) async {
    disableAnimations(tester);
    await _openSearchWithKeyboard(tester);

    await tester.tap(find.bySemanticsLabel(MovieSearchButton.closeLabel));
    await tester.pump();

    expect(find.byType(MovieSearchField), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
