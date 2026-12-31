import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Rounding in text layout, far below a visible difference.
const _tolerance = 0.01;

/// Where one [MovieRow] and its two texts are on screen.
class MovieRowSpace {
  MovieRowSpace.of(WidgetTester tester, Finder row)
    : this._(tester, row, _textsIn(row));

  MovieRowSpace._(WidgetTester tester, Finder row, Finder texts)
    : height = tester.getSize(row).height,
      above = tester.getRect(texts.first).top - tester.getRect(row).top,
      below = tester.getRect(row).bottom - tester.getRect(texts.last).bottom,
      titleLines = _lineCount(tester, texts.first),
      _textHeight =
          tester.getSize(texts.first).height +
          AppSpacing.rowTextGap +
          tester.getSize(texts.last).height;

  final double height;

  /// From the row's top edge to its title.
  final double above;

  /// From the detail line to the row's bottom edge.
  final double below;
  final int titleLines;
  final double _textHeight;

  /// Checks that the row is its text plus exactly 14 dp above and below.
  void expectTextPlusPadding() {
    expect(above, moreOrLessEquals(14, epsilon: _tolerance));
    expect(below, moreOrLessEquals(14, epsilon: _tolerance));
    expect(height, moreOrLessEquals(_textHeight + 28, epsilon: _tolerance));
  }

  static Finder _textsIn(Finder row) => find.descendant(
    of: row,
    matching: find.byType(Text, skipOffstage: false),
    skipOffstage: false,
  );

  static int _lineCount(WidgetTester tester, Finder text) {
    final style = tester.widget<Text>(text).style!;
    final scaler = MediaQuery.textScalerOf(tester.element(text));
    final lineHeight = scaler.scale(style.fontSize!) * style.height!;
    return (tester.getSize(text).height / lineHeight).round();
  }
}

/// The space in every built [MovieRow], top to bottom, including rows below
/// the screen's edge. Checks that there are [count].
List<MovieRowSpace> movieRowSpaces(WidgetTester tester, {required int count}) {
  final rows = find.byType(MovieRow, skipOffstage: false);
  expect(rows, findsNWidgets(count));
  return [for (var i = 0; i < count; i++) MovieRowSpace.of(tester, rows.at(i))];
}
