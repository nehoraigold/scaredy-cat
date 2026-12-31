import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_list_loading_view.dart';

/// The loading view's message line, words and dots together.
final loadingMessage = find.descendant(
  of: find.byType(MovieListLoadingView),
  matching: find.textContaining(MovieListLoadingView.message),
);

/// The dot spans after the words, in order.
List<TextSpan> loadingDots(WidgetTester tester) {
  final message = tester.widget<Text>(loadingMessage).textSpan! as TextSpan;
  return message.children!.cast<TextSpan>().toList();
}

/// How many dots are drawn: a hidden dot is still there, but see-through.
int visibleDots(WidgetTester tester) =>
    loadingDots(tester).where((dot) => (dot.style?.color?.a ?? 1) > 0).length;
