import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_dock.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';

final _closers = <String, Future<void> Function(WidgetTester)>{
  'the close button': (tester) =>
      tester.tap(find.bySemanticsLabel(MovieSearchDock.closeLabel)),
  'system Back': (tester) => tester.binding.handlePopRoute(),
};

/// Whether the newest search field, the one fading in if two are shown,
/// has focus.
bool _newestFieldHasFocus(WidgetTester tester) => tester
    .widget<EditableText>(
      find
          .descendant(of: movieSearchInput, matching: find.byType(EditableText))
          .last,
    )
    .focusNode
    .hasFocus;

Future<void> _openSearchWithKeyboard(WidgetTester tester) async {
  await AppHarness(SampleMovies.two).pump(tester);
  await openSearch(tester);
  expect(_newestFieldHasFocus(tester), isTrue);
  expect(tester.testTextInput.isVisible, isTrue);
}

void main() {
  for (final MapEntry(key: name, value: close) in _closers.entries) {
    testWidgets('closing search with $name releases focus and hides the '
        'keyboard as the fade starts', (tester) async {
      await _openSearchWithKeyboard(tester);

      await close(tester);
      await tester.pump();

      expect(
        find.byType(MovieSearchField),
        findsOneWidget,
        reason: 'the field is still fading out',
      );
      expect(_newestFieldHasFocus(tester), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  }

  testWidgets('reopening search during the fade focuses the new field and '
      'opens the keyboard', (tester) async {
    await _openSearchWithKeyboard(tester);
    await tester.tap(find.bySemanticsLabel(MovieSearchDock.closeLabel));
    await tester.pump();
    await tester.pump(AppMotion.fade ~/ 2);

    await tester.tap(find.byType(MovieSearchButton));
    await tester.pump();

    expect(
      find.byType(MovieSearchField),
      findsNWidgets(2),
      reason: 'the old field is still fading out',
    );
    expect(_newestFieldHasFocus(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.pumpAndSettle();
    expect(find.byType(MovieSearchField), findsOneWidget);
    expect(_newestFieldHasFocus(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('with reduce motion, closing search swaps instantly and hides '
      'the keyboard', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _openSearchWithKeyboard(tester);

    await tester.tap(find.bySemanticsLabel(MovieSearchDock.closeLabel));
    await tester.pump();

    expect(find.byType(MovieSearchField), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
